@istest
public class salesorder_trigger_cntrl_test {
    
    @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName,
                           isactive=true);
       
        
        System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
         }
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
   
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            Sales_Order__c SOObj2 = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);

            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
        }
        test.startTest();
   
        
    }
    
    @isTest static void prevent_so_delete_test(){
        Sales_Order__c soobj = [select id from Sales_Order__c limit 1];
        delete soobj;
    }
    
    @isTest static void update_so_package_test(){
        Sales_Order__c soobj = [select id from Sales_Order__c limit 1];
        soobj.SO_Stage__c = 'Shipped';
        soobj.Type__c = 'Recycle';
        update soobj;
    }
}