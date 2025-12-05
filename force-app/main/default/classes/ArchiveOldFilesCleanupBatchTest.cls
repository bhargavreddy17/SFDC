@isTest
public class ArchiveOldFilesCleanupBatchTest {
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
        // Set created dates to 3+ years ago for old records
        Date threeYearsAgo = Date.today().addYears(-4);
        Test.setCreatedDate(lotObj1.Id, DateTime.newInstance(threeYearsAgo, Time.newInstance(0, 0, 0, 0)));
        Test.setCreatedDate(salesOrderObj.Id, DateTime.newInstance(threeYearsAgo, Time.newInstance(0, 0, 0, 0)));
        // Create small files (under 10MB) on old Lot
        Blob smallFileBlob = Blob.valueOf('This is a small test file content for archival testing');
        ContentVersion smallFile1 = new ContentVersion(
            Title = 'SmallTestFile1',
            PathOnClient = 'SmallTestFile1.pdf',
            VersionData = smallFileBlob,
            IsMajorVersion = true
        );
        insert smallFile1;
        
        Id smallFile1DocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :smallFile1.Id].ContentDocumentId;
        
        ContentDocumentLink link1 = new ContentDocumentLink(
            ContentDocumentId = smallFile1DocId,
            LinkedEntityId = lotObj1.Id,
            ShareType = 'V'
        );
        insert link1;
        
        // Create another small file on old Sales Order
        ContentVersion smallFile2 = new ContentVersion(
            Title = 'AnotherSmallFile',
            PathOnClient = 'AnotherSmallFile.xlsx',
            VersionData = Blob.valueOf('Another small file content for testing'),
            IsMajorVersion = true
        );
        insert smallFile2;
        
        Id smallFile2DocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :smallFile2.Id].ContentDocumentId;
        
        ContentDocumentLink link2 = new ContentDocumentLink(
            ContentDocumentId = smallFile2DocId,
            LinkedEntityId = salesOrderObj.Id,
            ShareType = 'V'
        );
        insert link2;
        
        // Create file on recent Lot (should NOT be archived)
        ContentVersion recentFile = new ContentVersion(
            Title = 'RecentFile',
            PathOnClient = 'RecentFile.pdf',
            VersionData = Blob.valueOf('Recent file content'),
            IsMajorVersion = true
        );
        insert recentFile;
        
        Id recentFileDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :recentFile.Id].ContentDocumentId;
        
        ContentDocumentLink linkRecent = new ContentDocumentLink(
            ContentDocumentId = recentFileDocId,
            LinkedEntityId = lotObj1.Id,
            ShareType = 'V'
        );
        insert linkRecent;
    }
    @isTest
    static void testBatchExecutionWithSmallFiles() {
        // Set mock HTTP callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Query files before batch execution
        List<ContentDocument> docsBefore = [SELECT Id FROM ContentDocument];
        Integer totalFilesBefore = docsBefore.size();
        
        // Count old record files
        Set<Id> oldRecordIds = new Set<Id>();
        Date threeYearsAgo = Date.today().addYears(-3);
        for (Lot__c lot : [SELECT Id FROM Lot__c WHERE CreatedDate < :threeYearsAgo]) {
            oldRecordIds.add(lot.Id);
        }
        for (Sales_Order__c so : [SELECT Id FROM Sales_Order__c WHERE CreatedDate < :threeYearsAgo]) {
            oldRecordIds.add(so.Id);
        }
        
        List<ContentDocumentLink> oldLinks = [
            SELECT Id FROM ContentDocumentLink 
            WHERE LinkedEntityId IN :oldRecordIds
        ];
        Integer expectedArchives = oldLinks.size();
        
        Test.startTest();        
        // Execute the batch
        ArchiveOldFilesCleanupBatch batch = new ArchiveOldFilesCleanupBatch();
        Database.executeBatch(batch, 50);
        Test.stopTest();

    }
}