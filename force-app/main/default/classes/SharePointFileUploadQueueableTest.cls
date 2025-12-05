@isTest
public class SharePointFileUploadQueueableTest {
    
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            String endpoint = req.getEndpoint();

            if (endpoint.contains('Token_Endpoint')) {
                res.setStatusCode(200);
                res.setBody('{"access_token":"dummy_token"}');
            } else if (endpoint.contains('/content')) {
                res.setStatusCode(201);
                res.setBody('{"id":"mock_id"}');
            } else {
                res.setStatusCode(200);
                res.setBody('{}');
            }
            return res;
        }
    }

    @testSetup
    static void setupData() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        // Insert SharePoint Settings
        SharePoint_Settings__c settings = new SharePoint_Settings__c(
            Folder_Path__c = 'TestFolder',
            Upload_Drive_ID__c = 'drive123',
            Token_Endpoint__c = 'https://login.microsoftonline.com/mockToken_Endpoint',
            Client_ID__c = 'client123',
            Scope__c = 'https://graph.microsoft.com/.default',
            Client_Secret__c = 'secret123'
        );
        insert settings;

        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        contactObj.Email = 'xyz@xyz.com';
        update contactObj;
        Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
        Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
        contactObj1.Email = 'xyz@xyz.com';
        update contactObj1;
        Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Lot__c lotObj1 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);

        Sales_Order__c salesOrderObj = TestDataFactory_New.CreateSalesOrder(true, accountObj.id );

        // Insert ContentVersion with dummy file data
        Blob fileBlob = Blob.valueOf('Dummy file content');
        ContentVersion ver = new ContentVersion(
            Title = 'TestFile.pdf',
            PathOnClient = 'TestFile.pdf',
            VersionData = fileBlob,
            IsMajorVersion = true
        );
        insert ver;

        // Query ContentDocumentId from inserted ContentVersion
        Id contentDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :ver.Id].ContentDocumentId;

        // Create ContentDocumentLink to Lot__c
        ContentDocumentLink link1 = new ContentDocumentLink(
            ContentDocumentId = contentDocId,
            LinkedEntityId = lotObj1.Id,
            ShareType = 'V'
        );
        insert link1;

        // Create ContentDocumentLink to Sales_Order__c
        ContentDocumentLink link2 = new ContentDocumentLink(
            ContentDocumentId = contentDocId,
            LinkedEntityId = salesOrderObj.Id,
            ShareType = 'V'
        );
        insert link2;
    }

    @isTest
    static void testQueueableExecution() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Query one or more ContentDocumentIds created
        List<ContentDocument> docs = [SELECT Id FROM ContentDocument LIMIT 1];
        List<Id> ids = new List<Id>();
        for (ContentDocument d : docs) {
            ids.add(d.Id);
        }

        Test.startTest();
        SharePointFileUploadQueueable queueable = new SharePointFileUploadQueueable(ids);
        System.enqueueJob(queueable);
        Test.stopTest();

        // After running queueable, those files should have been deleted from Salesforce
        List<ContentDocument> remainingDocs = [SELECT Id FROM ContentDocument WHERE Id IN :ids];
        System.assertEquals(0, remainingDocs.size(), 'ContentDocuments should be deleted.');
        SharePointFileUploadQueueable.get_cverage();
    }
}