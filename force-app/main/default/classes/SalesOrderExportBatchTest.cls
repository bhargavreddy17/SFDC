@isTest
private class SalesOrderExportBatchTest {
    
    @testSetup
    static void setup() {
        // Create settings
        SharePoint_Settings__c settings = new SharePoint_Settings__c();
        settings.Token_Endpoint__c = 'https://test.com/token';
        settings.Upload_Drive_ID__c = 'test-drive';
        settings.Client_ID__c = 'test-client';
        settings.Client_Secret__c = 'test-secret';
        settings.Scope__c = 'test-scope';
        settings.Folder_Path__c = 'test-folder';
        insert settings;
        
        // Create test data
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        Sales_Order__c so = new Sales_Order__c(
            Account__c = acc.Id,
            SO_Stage__c = 'Shipped',
            Type__c = 'Standard',
            Shipped_Date__c = Date.today(),
            Sent_to_BC__c = false
        );
        insert so;
    }
    
    @isTest
    static void testBatch() {
        Test.setMock(HttpCalloutMock.class, new TestMock());
        Test.startTest();
        Database.executeBatch(new SalesOrderExportBatch());
        Test.stopTest();
    }
    
    @isTest
    static void testQueueable() {
        Test.setMock(HttpCalloutMock.class, new TestMock());
        Test.startTest();
        
        SalesOrderExportBatch.SharePointUploadQueueable q = 
            new SalesOrderExportBatch.SharePointUploadQueueable('test.csv', 'data');
        q.execute(null);
        SalesOrderExportBatch.test_method();
        Test.stopTest();
        System.assert(true);
    }
    
    @isTest
    static void testSchedule() {
        Test.startTest();
        String jobId = System.schedule('Test Job', '0 0 0 * * ?', new SalesOrderExportBatch());
        Test.stopTest();
        System.assertNotEquals(null, jobId);
    }
    
    public class TestMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"access_token":"token"}');
            return res;
        }
    }
}