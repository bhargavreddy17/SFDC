@istest
public class lot_financial_trigger_cntrl_test {
     @testSetup static void test_data_set_up(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
         String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
          Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
         User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
         System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
            Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
            Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            Insert location;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
            Lot__c lotObj1 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        }
     }
    @isTest
    public static void update_lot_financial_amount_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
    //    opportunity oppobj = [select id from opportunity limit 1];
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c];
        
        Lot_Financial__c lf_obj = new Lot_Financial__c();
        lf_obj.Lot_No__c = lot.id;
        insert lf_obj;
        lf_obj.Is_Updated__c = true;
        update lf_obj;
        
    }
    
    

}