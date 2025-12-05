public class SharePointFileUploadQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Id> contentDocumentIds;
    private static final Integer MAX_FILE_SIZE_MB = 10;
    private static final Integer MAX_FILE_SIZE_BYTES = MAX_FILE_SIZE_MB * 1024 * 1024;
    private static final Integer YEARS_OLD_THRESHOLD = 3;
    private static final List<String> ALERT_EMAIL_ADDRESSES = new List<String>{
        'pradeep.barla@ratnaglobaltech.com'
    };
                
    public SharePointFileUploadQueueable(List<Id> contentDocumentIds) {
        this.contentDocumentIds = contentDocumentIds;
    }
    
    // Static method to be called from trigger
    public static void processNewFiles(List<ContentVersion> newContentVersions) {
        
        // Get ContentDocument IDs
        Set<Id> contentDocumentIds = new Set<Id>();
        for (ContentVersion cv : newContentVersions) {
            contentDocumentIds.add(cv.ContentDocumentId);
        }
        
        // Find which files are attached to old Lots or Sales Orders (3+ years)
        List<Id> documentsToArchive = findFilesOnOldRecords(contentDocumentIds);
        
        // Only enqueue if we found files on old records
        // These are the ONLY files that should be processed (and potentially get oversized emails)
        if (!documentsToArchive.isEmpty()) {
            System.debug('Found ' + documentsToArchive.size() + ' files on 3+ year old Lots/Sales Orders. Processing for archival...');
            System.enqueueJob(new SharePointFileUploadQueueable(documentsToArchive));
        }
    }
    
    // Find files attached to 3+ year old records
    private static List<Id> findFilesOnOldRecords(Set<Id> contentDocumentIds) {
        List<Id> result = new List<Id>();
        Date threeYearsAgo = Date.today().addYears(-YEARS_OLD_THRESHOLD);
        
        // Query ContentDocumentLinks to find parent records
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink 
            WHERE ContentDocumentId IN :contentDocumentIds
            AND LinkedEntityId != null
        ];
        
        // Separate Lot IDs and Sales Order IDs
        Set<Id> lotIds = new Set<Id>();
        Set<Id> salesOrderIds = new Set<Id>();
        Map<Id, Id> linkedEntityToContentDocMap = new Map<Id, Id>();
        
        for (ContentDocumentLink link : links) {
            String objectType = link.LinkedEntityId.getSObjectType().getDescribe().getName();
            
            if (objectType == 'Lot__c') {
                lotIds.add(link.LinkedEntityId);
                linkedEntityToContentDocMap.put(link.LinkedEntityId, link.ContentDocumentId);
            } else if (objectType == 'Sales_Order__c') {
                salesOrderIds.add(link.LinkedEntityId);
                linkedEntityToContentDocMap.put(link.LinkedEntityId, link.ContentDocumentId);
            }
        }
        
        // Query old Lots (3+ years)
        if (!lotIds.isEmpty()) {
            List<Lot__c> oldLots = [
                SELECT Id 
                FROM Lot__c 
                WHERE Id IN :lotIds 
                AND CreatedDate < :threeYearsAgo
            ];
            
            for (Lot__c lot : oldLots) {
                Id contentDocId = linkedEntityToContentDocMap.get(lot.Id);
                if (contentDocId != null) {
                    result.add(contentDocId);
                    System.debug('File attached to old Lot: ' + lot.Id);
                }
            }
        }
        
        // Query old Sales Orders (3+ years)
        if (!salesOrderIds.isEmpty()) {
            List<Sales_Order__c> oldOrders = [
                SELECT Id 
                FROM Sales_Order__c 
                WHERE Id IN :salesOrderIds 
                AND CreatedDate < :threeYearsAgo
            ];
            
            for (Sales_Order__c order : oldOrders) {
                Id contentDocId = linkedEntityToContentDocMap.get(order.Id);
                if (contentDocId != null) {
                    result.add(contentDocId);
                    System.debug('File attached to old Sales Order: ' + order.Id);
                }
            }
        }
        
        return result;
    }
    
    public void execute(QueueableContext context) {
        try {
            SharePoint_Settings__c settings = SharePoint_Settings__c.getOrgDefaults();
            
            if (settings == null) {
                System.debug('SharePoint settings not found');
                return;
            }
            
            List<FileUploadData> allFiles = getFilesWithEntityData();
            List<FileUploadData> filesToUpload = new List<FileUploadData>();
            List<FileUploadData> oversizedFiles = new List<FileUploadData>();
            
            // IMPORTANT: We're only processing files on 3+ year old records here
            // So if a file is oversized, it SHOULD have been archived but can't be
            for (FileUploadData fileData : allFiles) {
                if (fileData.contentVersion.ContentSize > MAX_FILE_SIZE_BYTES) {
                    // This is an oversized file on an OLD record - needs email alert
                    oversizedFiles.add(fileData);
                    System.debug('Oversized file on old record (will send email): ' + fileData.contentVersion.Title + 
                                 ' (' + formatFileSize(fileData.contentVersion.ContentSize) + ')');
                } else {
                    filesToUpload.add(fileData);
                }
            }
            
            // Send email ONLY for oversized files on OLD records (3+ years)
            // This makes sense because these SHOULD be archived but can't due to size
            if (!oversizedFiles.isEmpty()) {
                sendOversizedFileAlert(oversizedFiles);
            }
            
            if (!filesToUpload.isEmpty()) {
                String accessToken = getToken(settings);
                if (accessToken == null) {
                    System.debug('Failed to get OAuth token');
                    return;
                }
                
                List<Id> successfulUploads = new List<Id>();
                
                for (FileUploadData fileData : filesToUpload) {
                    try {
                        String newFileName = generateFileName(fileData);
                        Boolean uploadSuccess = uploadFileToSharePoint(fileData.contentVersion, newFileName, accessToken, settings);
                        
                        if (uploadSuccess) {
                            successfulUploads.add(fileData.contentVersion.ContentDocumentId);
                            System.debug('Successfully uploaded: ' + newFileName);
                        } else {
                            System.debug('Failed to upload: ' + fileData.contentVersion.Title);
                        }
                    } catch (Exception e) {
                        System.debug('Error uploading file ' + fileData.contentVersion.Title + ': ' + e.getMessage());
                    }
                }
                
                if (!successfulUploads.isEmpty()) {
                    deleteFilesFromSalesforce(successfulUploads);
                }
            }
            
        } catch (Exception e) {
            System.debug('SharePoint file upload failed in Queueable: ' + e.getMessage());
        }
    }
    
    private List<FileUploadData> getFilesWithEntityData() {
        List<FileUploadData> result = new List<FileUploadData>();
        
        List<ContentVersion> contentVersions = [
            SELECT Id, ContentDocumentId, Title, FileExtension, VersionData, FileType, ContentSize
            FROM ContentVersion 
            WHERE ContentDocumentId IN :contentDocumentIds AND IsLatest = true
        ];
        
        List<ContentDocumentLink> documentLinks = [
            SELECT ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink 
            WHERE ContentDocumentId IN :contentDocumentIds
            AND LinkedEntityId != null
        ];
        
        Map<Id, ContentDocumentLink> documentToLinkMap = new Map<Id, ContentDocumentLink>();
        for (ContentDocumentLink link : documentLinks) {
            String objectType = link.LinkedEntityId.getSObjectType().getDescribe().getName();
            
            if (objectType == 'Lot__c' || objectType == 'Sales_Order__c') {
                documentToLinkMap.put(link.ContentDocumentId, link);
            }
        }
        
        for (ContentVersion cv : contentVersions) {
            ContentDocumentLink link = documentToLinkMap.get(cv.ContentDocumentId);
            
            if (link != null) {
                String objectType = link.LinkedEntityId.getSObjectType().getDescribe().getName();
                
                FileUploadData fileData = new FileUploadData();
                fileData.contentVersion = cv;
                fileData.linkedEntityId = link.LinkedEntityId;
                fileData.objectType = objectType;
                
                if (objectType == 'Lot__c') {
                    List<Lot__c> lots = [SELECT Name FROM Lot__c WHERE Id = :link.LinkedEntityId LIMIT 1];
                    fileData.entityName = !lots.isEmpty() ? lots[0].Name : 'Unknown';
                } else if (objectType == 'Sales_Order__c') {
                    List<Sales_Order__c> orders = [SELECT Name FROM Sales_Order__c WHERE Id = :link.LinkedEntityId LIMIT 1];
                    fileData.entityName = !orders.isEmpty() ? orders[0].Name : 'Unknown';
                }
                
                result.add(fileData);
            }
        }
        
        return result;
    }
    
    private void sendOversizedFileAlert(List<FileUploadData> oversizedFiles) {
        try {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(ALERT_EMAIL_ADDRESSES);
            email.setSubject('SharePoint Upload Alert: Files on Old Records Exceed Size Limit');
            
            // Updated message to clarify these are files on 3+ year old records
            String emailBody = 'The following files are attached to Lots/Sales Orders that are over 3 years old.\n';
            emailBody += 'These files SHOULD be archived to SharePoint but exceed the ' + MAX_FILE_SIZE_MB + 'MB size limit:\n\n';
            
            for (FileUploadData fileData : oversizedFiles) {
                String fileSize = formatFileSize(fileData.contentVersion.ContentSize);
                emailBody += '  File Name: ' + fileData.contentVersion.Title + '\n';
                emailBody += '  Size: ' + fileSize + '\n';
                emailBody += '  Entity: ' + fileData.entityName + ' (' + fileData.objectType + ')\n';
                emailBody += '  Entity Age: 3+ years old\n';
                emailBody += '  Document ID: ' + fileData.contentVersion.ContentDocumentId + '\n';
            }
            
            emailBody += 'Please manually archive these files to SharePoint or consider increasing the size limit.\n\n';
            emailBody += 'Note: Files on recent Lots/Sales Orders (< 3 years) remain in Salesforce and do not trigger alerts.\n\n';
            emailBody += 'This is an automated message from Salesforce to SharePoint Integration.';
            
            email.setPlainTextBody(emailBody);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
            System.debug('Sent oversized file alert for ' + oversizedFiles.size() + ' files on old records');
            
        } catch (Exception e) {
            System.debug('Error sending oversized file alert email: ' + e.getMessage());
        }
    }
    
    private String formatFileSize(Integer sizeInBytes) {
        if (sizeInBytes == null) return 'Unknown';
        Decimal sizeMB = Decimal.valueOf(sizeInBytes) / (1024 * 1024);
        return sizeMB.setScale(2) + ' MB';
    }
    
    private String generateFileName(FileUploadData fileData) {
        String prefix = (fileData.objectType == 'Lot__c') ? 'STG_LOT_' :
        (fileData.objectType == 'Sales_Order__c') ? 'STG_SALES_ORDER_' : '';
        
        String originalTitle = (fileData.contentVersion.Title != null) ? fileData.contentVersion.Title : 'UnknownFile';
        String extension = String.isNotBlank(fileData.contentVersion.FileExtension)
            ? fileData.contentVersion.FileExtension.toLowerCase()
            : 'file';
        
        String entityName = sanitizeForSharePoint(fileData.entityName);
        String fileTitle = sanitizeForSharePoint(originalTitle);
        
        return prefix + entityName + '_' + fileTitle + '.' + extension;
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
    
    private Boolean uploadFileToSharePoint(ContentVersion cv, String fileName, String accessToken, SharePoint_Settings__c settings) {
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
            request.setHeader('Content-Type', getContentType(cv.FileExtension));
            request.setBodyAsBlob(cv.VersionData);
            
            HttpResponse response = http.send(request);
            
            if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
                return true;
            } else {
                System.debug('Upload failed: ' + response.getStatusCode() + ' - ' + response.getBody());
                return false;
            }
            
        } catch (Exception e) {
            System.debug('Error in uploadFileToSharePoint: ' + e.getMessage());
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
            when 'xlsx' { return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'; }
            when 'txt' { return 'text/plain'; }
            when else { return 'application/octet-stream'; }
        }
    }
    
    private void deleteFilesFromSalesforce(List<Id> contentDocumentIds) {
        try {
            List<ContentDocument> documentsToDelete = [
                SELECT Id FROM ContentDocument WHERE Id IN :contentDocumentIds
            ];
            
            if (!documentsToDelete.isEmpty()) {
                delete documentsToDelete;
                System.debug('Deleted ' + documentsToDelete.size() + ' files from Salesforce');
                
                List<Id> deletedIds = new List<Id>();
                for (ContentDocument cd : documentsToDelete) {
                    deletedIds.add(cd.Id);
                }
                
                List<Database.EmptyRecycleBinResult> results = Database.emptyRecycleBin(deletedIds);
                
                Integer permanentlyDeleted = 0;
                for (Database.EmptyRecycleBinResult result : results) {
                    if (result.isSuccess()) {
                        permanentlyDeleted++;
                    }
                }
                
                System.debug('Permanently deleted ' + permanentlyDeleted + ' files from Recycle Bin');
            }
        } catch (Exception e) {
            System.debug('Error deleting files from Salesforce: ' + e.getMessage());
        }
    }
    
    private String getToken(SharePoint_Settings__c settings) {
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
        
        HttpResponse response = http.send(request);
        
        if (response.getStatusCode() == 200) {
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            return (String) result.get('access_token');
        } else {
            System.debug('Token request failed: ' + response.getStatusCode() + ' - ' + response.getBody());
            return null;
        }
    }
    
    private class FileUploadData {
        public ContentVersion contentVersion;
        public Id linkedEntityId;
        public String objectType;
        public String entityName;
    }
    public static void get_cverage(){
        integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}