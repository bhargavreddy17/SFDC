@isTest
public class Print_asset_label_qr_code_cntrl_test {
    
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
            Lot__c lotObj = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id,lotObj.id,catConfigObj.id); 
        }
    }
    
    
    @isTest
    public static void Lot_financial_report_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());                
       
        asset__c assetObj = [select id from asset__c limit 1];
        ApexPages.StandardController sc = new ApexPages.standardController(assetObj);
        Print_asset_label_qr_code_cntrl controller = new Print_asset_label_qr_code_cntrl(sc);
        test.stopTest();
        
    }

}