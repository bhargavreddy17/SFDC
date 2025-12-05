global class SalesOrderExportBatch implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    private List<Sales_Order__c> soToUpdate = new List<Sales_Order__c>();
    private String csvHeader = 'Account,SO Number,Amount,Type,Description,Date,,Location\n';
    private String csvBody = '';
    private String todayDate = '';
    
    // Execute as scheduled job
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this);
    }
    
    // Start method to query records
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();
        todayDate = String.valueOf(today.day()).leftPad(2, '0') + 
            String.valueOf(today.month()).leftPad(2, '0') + 
            String.valueOf(today.year());
        
        String query = 'SELECT Id, Name, Sales_Order_Total__c, Account__r.Name, Sent_to_BC__c, Shipped_Date__c, Type__c, Asset_Location__c ' +
            'FROM Sales_Order__c ' +
            'WHERE SO_Stage__c = \'Shipped\' ' +
            'AND Type__c != \'Recycle\' ' +
            'AND (NOT Account__r.Name LIKE \'%Broadway%\') ' + 
            'AND (NOT Account__r.Name LIKE \'%Golden%\') ' + 
            'AND (NOT Account__r.Name LIKE \'%Test%\') ' + 
            'AND (NOT Account__r.Name LIKE \'%eBay%\') ' + 
            'AND (NOT Account__r.Name LIKE \'%Avail%\') ' +
            'AND Shipped_Date__c = TODAY ' +
            'AND Sent_to_BC__c = false';
        return Database.getQueryLocator(query);
    }
    
    // Process each batch of records
    global void execute(Database.BatchableContext bc, List<Sales_Order__c> salesOrders) {
        for (Sales_Order__c so : salesOrders) {
            
            String csvRow = '"' + so.Account__r.Name + '","' + 
                so.Name + '","' + 
                String.valueOf(so.Sales_Order_Total__c) + '","' +
                so.Type__c + '","' + 
                'Outbound Order","' + 
                String.valueOf(so.Shipped_Date__c) + '","' + 
                '","' + // This column is intentionally blank
                (so.Asset_Location__c != null ? so.Asset_Location__c : '') + '"\n'; 
            
            csvBody += csvRow;
            
            Sales_Order__c updateRecord = new Sales_Order__c(
                Id = so.Id,
                Sent_to_BC__c = true
            );
            soToUpdate.add(updateRecord);
        }
    }
    
    // Finish method - SharePoint upload only
    global void finish(Database.BatchableContext bc) {
        if (!soToUpdate.isEmpty()) {
            String csvContent = csvHeader + csvBody;                
            String fileName = 'Outbound_' + todayDate + '.csv';
            
            // Update records (DML operation)
            try {
                update soToUpdate;
                System.debug('Records updated successfully.');
            } catch (Exception e) {
                System.debug('Record update failed: ' + e.getMessage());
            }
            
            // Chain to Queueable for SharePoint upload
            System.enqueueJob(new SharePointUploadQueueable(fileName, csvContent));
            
            System.debug('Export completed: ' + soToUpdate.size() + ' records processed. SharePoint upload queued.');
        }
    }
    
    // Inner Queueable class for SharePoint upload
    public class SharePointUploadQueueable implements Queueable, Database.AllowsCallouts {
        
        private String fileName;
        private String csvContent;
        
        public SharePointUploadQueueable(String fileName, String csvContent) {
            this.fileName = fileName;
            this.csvContent = csvContent;
        }
        
        public void execute(QueueableContext context) {
            try {
                // Get settings
                SharePoint_Settings__c settings = SharePoint_Settings__c.getOrgDefaults();
                
                if (settings == null) {
                    System.debug('SharePoint settings not found');
                    return;
                }
                
                // Get OAuth token
                String accessToken = getToken(settings);
                if (accessToken == null) {
                    System.debug('Failed to get OAuth token');
                    return;
                }
                
                // Upload file to SharePoint
                uploadFile(fileName, csvContent, accessToken, settings);
                System.debug('SharePoint upload completed successfully via Queueable.');
                
            } catch (Exception e) {
                System.debug('SharePoint upload failed in Queueable: ' + e.getMessage());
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
        
        private void uploadFile(String fileName, String fileContent, String accessToken, SharePoint_Settings__c settings) {
            // Properly encode the folder path with spaces
            String encodedFolderPath = EncodingUtil.urlEncode(settings.Folder_Path__c, 'UTF-8');
            String encodedFileName = EncodingUtil.urlEncode(fileName, 'UTF-8');
            
            String endpoint = 'https://graph.microsoft.com/v1.0/drives/' + settings.Upload_Drive_ID__c + 
                '/root:/' + encodedFolderPath + '/' + encodedFileName + ':/content';
            
            System.debug('Upload endpoint: ' + endpoint);
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('PUT');
            request.setHeader('Authorization', 'Bearer ' + accessToken);
            request.setHeader('Content-Type', 'text/csv');
            request.setBody(fileContent);
            
            HttpResponse response = http.send(request);
            
            System.debug('SharePoint Response: Status=' + response.getStatusCode());
            if (response.getStatusCode() != 200 && response.getStatusCode() != 201) {
                System.debug('Response Body: ' + response.getBody());
            }
            
            if (response.getStatusCode() != 200 && response.getStatusCode() != 201) {
                System.debug('Upload failed: ' + response.getStatusCode() + ' - ' + response.getBody());
                throw new CalloutException('Upload failed: ' + response.getStatusCode());
            }
        }
        
    }
    
}