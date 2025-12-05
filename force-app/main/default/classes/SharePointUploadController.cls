public with sharing class SharePointUploadController {

    @future(callout=true)
    public static void uploadFilesToSharePoint(List<Id> contentVersionIds) {

        List<ContentVersion> files = [SELECT Id, Title, FileExtension, VersionData, ContentDocumentId
                                     FROM ContentVersion
                                     WHERE Id IN :contentVersionIds];

        if (files.isEmpty()) {
            System.debug('No files found for SharePoint upload.');
            return;
        }

        SharePoint_Settings__c settings = SharePoint_Settings__c.getOrgDefaults();
        if (settings == null) {
            System.debug('SharePoint settings not found.');
            return;
        }

        try {
            String accessToken = getToken(settings);
            if (accessToken == null) {
                System.debug('Failed to get OAuth token.');
                return;
            }

            for (ContentVersion file : files) {
                try {
                    if (file.VersionData == null) {
                        System.debug('File content not available for: ' + file.Title);
                        continue;
                    }
                    
                    String fileBody = EncodingUtil.base64Encode(file.VersionData);
                    System.debug('File content size: ' + file.VersionData.size());
                    
                    String folderPath = getFolderPath(file);
                    
                    uploadFile(file.Title + '.' + file.FileExtension, fileBody, accessToken, settings, folderPath);
                    
                    System.debug('File uploaded successfully to SharePoint: ' + file.Title);

                } catch (Exception e) {
                    System.debug('Failed to upload file ' + file.Title + ' to SharePoint: ' + e.getMessage());
                }
            }
        } catch (Exception e) {
            System.debug('An error occurred during SharePoint file upload process: ' + e.getMessage());
        }
    }

    private static String getToken(SharePoint_Settings__c settings) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(settings.Token_Endpoint__c);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        String body = 'client_id=' + settings.Client_ID__c + '&scope=' + settings.Scope__c + '&client_secret=' + settings.Client_Secret__c + '&grant_type=client_credentials';
        request.setBody(body);
        try {
            HttpResponse response = http.send(request);
            if (response.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                return (String) result.get('access_token');
            } else {
                System.debug('Token request failed: ' + response.getStatusCode() + ' - ' + response.getBody());
                return null;
            }
        } catch (Exception e) {
            System.debug('Token request exception: ' + e.getMessage());
            return null;
        }
    }

    private static void uploadFile(String fileName, String fileContent, String accessToken, SharePoint_Settings__c settings, String folderPath) {
        String encodedFolderPath = EncodingUtil.urlEncode(folderPath, 'UTF-8');
        String uniqueFileName = fileName.substringBefore('.') + '_' + Datetime.now().format('yyyyMMddHHmmss') + '.' + fileName.substringAfter('.');
        String encodedFileName = EncodingUtil.urlEncode(uniqueFileName, 'UTF-8');

        String endpoint = 'https://graph.microsoft.com/v1.0/drives/' + settings.Upload_Drive_ID__c + '/root:/' + encodedFolderPath + '/' + encodedFileName + ':/content';
        
        System.debug('Final SharePoint Upload Endpoint: ' + endpoint);

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(endpoint);
        request.setMethod('PUT');
        request.setHeader('Authorization', 'Bearer ' + accessToken);
        request.setHeader('Content-Type', 'application/octet-stream');
        request.setBodyAsBlob(EncodingUtil.base64Decode(fileContent));
        try {
            HttpResponse response = http.send(request);
            System.debug('SharePoint Upload Response: Status=' + response.getStatusCode() + ', Body=' + response.getBody());
            if (response.getStatusCode() != 200 && response.getStatusCode() != 201) {
                throw new CalloutException('Upload failed: ' + response.getStatusCode() + ' - ' + response.getBody());
            }
        } catch (Exception e) {
            System.debug('Upload failed with exception: ' + e.getMessage());
            throw e;
        }
    }
    
    private static String getFolderPath(ContentVersion file) {
        List<ContentDocumentLink> links = [SELECT LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId = :file.ContentDocumentId LIMIT 1];
        
        if (!links.isEmpty()) {
            Id parentRecordId = links[0].LinkedEntityId;
            String sObjectName = parentRecordId.getSobjectType().getDescribe().getName();
            system.debug('sObjectName: ' + sObjectName);
            
            if (sObjectName == 'Lot__c') {
                return 'Shared Documents/Outbound Orders';
            } else {
                return 'Shared Documents/Outbound Orders';
            }
        }
        
        return 'Shared Documents/Outbound Orders';
    }
}