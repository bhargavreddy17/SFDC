global class ArchiveOldFilesCleanupBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts, Schedulable {
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 50); // Reduced batch size for stability
    }
    
    private static final Integer MAX_FILE_SIZE_MB = 10;
    private static final Integer MAX_FILE_SIZE_BYTES = MAX_FILE_SIZE_MB * 1024 * 1024;
    private static final Integer YEARS_OLD_THRESHOLD = 3;
    private static final List<String> ALERT_EMAIL_ADDRESSES = new List<String>{
        'adam@availrecovery.com'
    };
    
    private List<FileData> oversizedFiles = new List<FileData>();
    private Integer totalProcessed = 0;
    private Integer successfulArchives = 0;
    private Integer failedArchives = 0;
    private Set<Id> oldRecordIds;
    
    global ArchiveOldFilesCleanupBatch() {
        Date threeYearsAgo = Date.today().addYears(-YEARS_OLD_THRESHOLD);
        oldRecordIds = new Set<Id>();
        
        for (Lot__c lot : [SELECT Id FROM Lot__c WHERE CreatedDate < :threeYearsAgo]) {
            oldRecordIds.add(lot.Id);
        }
        
        for (Sales_Order__c so : [SELECT Id FROM Sales_Order__c WHERE CreatedDate < :threeYearsAgo]) {
            oldRecordIds.add(so.Id);
        }
        
        System.debug('Found ' + oldRecordIds.size() + ' old Lots/Sales Orders (3+ years)');
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 
            'SELECT Id, ContentDocumentId, LinkedEntityId ' +
            'FROM ContentDocumentLink ' +
            'WHERE LinkedEntityId IN :oldRecordIds';
        
        System.debug('Starting cleanup batch for files on old records');
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<ContentDocumentLink> links) {
        
        if (links.isEmpty()) {
            return;
        }
        
        SharePoint_Settings__c settings = SharePoint_Settings__c.getOrgDefaults();
        if (settings == null) {
            System.debug('SharePoint settings not found');
            return;
        }
        
        String accessToken = getToken(settings);
        if (accessToken == null) {
            System.debug('Failed to get OAuth token');
            return;
        }
        
        Set<Id> contentDocumentIds = new Set<Id>();
        Map<Id, Id> contentDocToEntityMap = new Map<Id, Id>();
        
        for (ContentDocumentLink link : links) {
            contentDocumentIds.add(link.ContentDocumentId);
            contentDocToEntityMap.put(link.ContentDocumentId, link.LinkedEntityId);
        }
        
        // CRITICAL FIX: Query WITHOUT VersionData first to avoid heap limit
        List<ContentVersion> contentVersions = [
            SELECT Id, ContentDocumentId, Title, FileExtension, ContentSize
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentIds 
            AND IsLatest = true
        ];
        
        List<FileData> filesToUpload = new List<FileData>();
        
        for (ContentVersion cv : contentVersions) {
            totalProcessed++;
            
            Id entityId = contentDocToEntityMap.get(cv.ContentDocumentId);
            String objectType = entityId.getSObjectType().getDescribe().getName();
            String entityName = getEntityName(entityId, objectType);
            
            FileData fileData = new FileData();
            fileData.contentVersionId = cv.Id;
            fileData.contentDocumentId = cv.ContentDocumentId;
            fileData.title = cv.Title;
            fileData.fileExtension = cv.FileExtension;
            fileData.contentSize = cv.ContentSize;
            fileData.entityId = entityId;
            fileData.objectType = objectType;
            fileData.entityName = entityName;
            
            if (cv.ContentSize > MAX_FILE_SIZE_BYTES) {
                oversizedFiles.add(fileData);
                System.debug('Oversized file found: ' + cv.Title + ' (' + formatFileSize(cv.ContentSize) + ')');
            } else {
                filesToUpload.add(fileData);
            }
        }
        
        List<Id> successfulUploads = new List<Id>();
        
        // Process each file individually to avoid heap limit
        for (FileData fileData : filesToUpload) {
            try {
                // Query VersionData only when needed (one at a time)
                List<ContentVersion> cvWithData = [
                    SELECT Id, VersionData 
                    FROM ContentVersion 
                    WHERE Id = :fileData.contentVersionId 
                    LIMIT 1
                ];
                
                if (cvWithData.isEmpty()) {
                    failedArchives++;
                    continue;
                }
                
                String fileName = generateFileName(fileData);
                Boolean uploadSuccess = uploadFileToSharePoint(
                    cvWithData[0].VersionData,
                    fileName,
                    fileData.fileExtension,
                    accessToken,
                    settings
                );
                
                if (uploadSuccess) {
                    successfulUploads.add(fileData.contentDocumentId);
                    successfulArchives++;
                    System.debug('Archived: ' + fileName);
                } else {
                    failedArchives++;
                }
            } catch (Exception e) {
                failedArchives++;
                System.debug('Error archiving ' + fileData.title + ': ' + e.getMessage());
            }
        }
        
        if (!successfulUploads.isEmpty()) {
            deleteFilesFromSalesforce(successfulUploads);
        }
    }
    
    global void finish(Database.BatchableContext bc) {
        System.debug('Cleanup completed. Processed: ' + totalProcessed + 
                     ', Archived: ' + successfulArchives + 
                     ', Failed: ' + failedArchives + 
                     ', Oversized: ' + oversizedFiles.size());
        sendSummaryEmail();
    }
    
    private String getEntityName(Id entityId, String objectType) {
        try {
            if (objectType == 'Lot__c') {
                List<Lot__c> lots = [SELECT Name FROM Lot__c WHERE Id = :entityId LIMIT 1];
                return !lots.isEmpty() ? lots[0].Name : 'Unknown';
            } else if (objectType == 'Sales_Order__c') {
                List<Sales_Order__c> orders = [SELECT Name FROM Sales_Order__c WHERE Id = :entityId LIMIT 1];
                return !orders.isEmpty() ? orders[0].Name : 'Unknown';
            }
        } catch (Exception e) {
            System.debug('Error getting entity name: ' + e.getMessage());
        }
        return 'Unknown';
    }
    
    private void sendSummaryEmail() {
        try {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(ALERT_EMAIL_ADDRESSES);
            email.setSubject('Archive Old Files - Cleanup Summary');
            
            String emailBody = '=== ARCHIVE OLD FILES CLEANUP SUMMARY ===\n\n';
            emailBody += 'Total Files Processed: ' + totalProcessed + '\n';
            emailBody += 'Successfully Archived: ' + successfulArchives + '\n';
            emailBody += 'Failed to Archive: ' + failedArchives + '\n';
            emailBody += 'Oversized Files (>10MB): ' + oversizedFiles.size() + '\n\n';
            
            if (!oversizedFiles.isEmpty()) {
                emailBody += '=== OVERSIZED FILES (>10MB) ===\n';
                emailBody += 'These files need manual archival:\n\n';
                
                for (FileData fileData : oversizedFiles) {
                    emailBody += '  File: ' + fileData.title + '\n';
                    emailBody += '  Size: ' + formatFileSize(fileData.contentSize) + '\n';
                    emailBody += '  Entity: ' + fileData.entityName + ' (' + fileData.objectType + ')\n';
                    emailBody += '\n';
                }
            }
            
            email.setPlainTextBody(emailBody);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage());
        }
    }
    
    private String formatFileSize(Integer sizeInBytes) {
        if (sizeInBytes == null) return 'Unknown';
        Decimal sizeMB = Decimal.valueOf(sizeInBytes) / (1024 * 1024);
        return sizeMB.setScale(2) + ' MB';
    }
    
    private String generateFileName(FileData fileData) {
        String prefix = (fileData.objectType == 'Lot__c') ? 'LOT_' :
        (fileData.objectType == 'Sales_Order__c') ? 'SALES_ORDER_' : '';
        
        String originalTitle = fileData.title != null ? fileData.title : 'UnknownFile';
        String extension = String.isNotBlank(fileData.fileExtension)
            ? fileData.fileExtension.toLowerCase() : 'file';
        
        String entityName = sanitizeForSharePoint(fileData.entityName);
        String fileTitle = sanitizeForSharePoint(originalTitle);
        // CRITICAL FIX: Add ContentDocumentId to ensure uniqueness
        String uniqueId = String.valueOf(fileData.contentDocumentId).substring(0, 15);
        
        return prefix + entityName + '_' + fileTitle + '_' + uniqueId + '.' + extension;
    }
    
    private String sanitizeForSharePoint(String s) {
        if (String.isBlank(s)) return 'Unknown';
        s = s.replaceAll('[\"\\*\\:\\<\\>\\?\\/\\\\\\|\\#\\%]', '');
        s = s.replaceAll('\\s+', ' ').trim();
        while (s.endsWith(' ') || s.endsWith('.')) {
            s = s.substring(0, s.length() - 1);
        }
        if (String.isBlank(s)) return 'Unknown';
        return s;
    }
    
    private Boolean uploadFileToSharePoint(Blob fileData, String fileName, String fileExtension, String accessToken, SharePoint_Settings__c settings) {
        try {
            String encodedFolderPath = EncodingUtil.urlEncode(settings.Folder_Path__c, 'UTF-8').replace('+','%20');
            String encodedFileName = EncodingUtil.urlEncode(fileName, 'UTF-8').replace('+','%20');
            
            String endpoint = 'https://graph.microsoft.com/v1.0/drives/' + settings.Upload_Drive_ID__c + 
                '/root:/' + encodedFolderPath + '/' + encodedFileName + ':/content';
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('PUT');
            request.setHeader('Authorization', 'Bearer ' + accessToken);
            request.setHeader('Content-Type', getContentType(fileExtension));
            request.setBodyAsBlob(fileData);
            request.setTimeout(120000); // 2 minutes timeout
            
            HttpResponse response = http.send(request);
            
            return (response.getStatusCode() == 200 || response.getStatusCode() == 201);
            
        } catch (Exception e) {
            System.debug('Upload error: ' + e.getMessage());
            return false;
        }
    }
    
    private String getContentType(String fileExtension) {
        if (String.isBlank(fileExtension)) return 'application/octet-stream';
        
        switch on fileExtension.toLowerCase() {
            when 'pdf' { return 'application/pdf'; }
            when 'jpg', 'jpeg' { return 'image/jpeg'; }
            when 'png' { return 'image/png'; }
            when 'gif' { return 'image/gif'; }
            when 'doc' { return 'application/msword'; }
            when 'docx' { return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'; }
            when 'xls' { return 'application/vnd.ms-excel'; }
            when 'xlsx' { return 'application/vnd.openxmlformats-officedocument.spreadsheetml.document'; }
            when 'txt' { return 'text/plain'; }
            when else { return 'application/octet-stream'; }
        }
    }
    
    private void deleteFilesFromSalesforce(List<Id> contentDocumentIds) {
        try {
            List<ContentDocument> docs = [SELECT Id FROM ContentDocument WHERE Id IN :contentDocumentIds];
            
            if (!docs.isEmpty()) {
                delete docs;
                List<Id> deletedIds = new List<Id>();
                for (ContentDocument cd : docs) {
                    deletedIds.add(cd.Id);
                }
                Database.emptyRecycleBin(deletedIds);
                System.debug('Deleted ' + deletedIds.size() + ' files');
            }
        } catch (Exception e) {
            System.debug('Delete error: ' + e.getMessage());
        }
    }
    
    private String getToken(SharePoint_Settings__c settings) {
        try {
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(settings.Token_Endpoint__c);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            String body = 'client_id=' + settings.Client_ID__c + 
                '&scope=' + settings.Scope__c + 
                '&client_secret=' + settings.Client_Secret__c + 
                '&grant_type=client_credentials';
            request.setBody(body);
            request.setTimeout(120000);
            
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                return (String) result.get('access_token');
            } else {
                System.debug('OAuth failed: ' + response.getStatus() + ' - ' + response.getBody());
                return null;
            }
        } catch (Exception e) {
            System.debug('OAuth error: ' + e.getMessage());
            return null;
        }
    }
    
    private class FileData {
        public Id contentVersionId;
        public Id contentDocumentId;
        public String title;
        public String fileExtension;
        public Integer contentSize;
        public Id entityId;
        public String objectType;
        public String entityName;
    }
    
    public static void runCleanupNow() {
        Database.executeBatch(new ArchiveOldFilesCleanupBatch(), 50);
    }
}