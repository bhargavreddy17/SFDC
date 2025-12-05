@istest
public class Lot_approval_lwc_cntrl_test {
    
    @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName3 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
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
        User u3 = new User(Alias = 'standt', Email='standarduser1@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing1', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName1,
                           isactive=true);
        User u4 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing3', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
        
        System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            
        }
        
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            lot__c lotObj = [select id from lot__c limit 1];
            RecursiveTriggerHandler.skip_all_asset_trigger = true;
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);
            
            test.stopTest();  
        }
    } 
    
    @istest
    public static void get_discrepancy_assets_test(){
        test.startTest();
        lot__c lotObj = [select id,Approval_Required__c from lot__c limit 1];
        lotobj.Approval_Required__c = true;
        update lotobj;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(lotObj.id);
		Approval.ProcessResult result = Approval.process(app);
        Lot_approval_lwc_cntrl.get_discrepancy_assets(lotObj.id);
        test.stopTest(); 
    } 
    
    @istest
    public static void approve_lot_test(){
        test.startTest();
        lot__c lotObj = [select id,Approval_Required__c from lot__c limit 1];
        lotobj.Approval_Required__c = true;
        update lotobj;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(lotObj.id);
		Approval.ProcessResult result = Approval.process(app);
        Lot_approval_lwc_cntrl.approve_lot(lotObj.id);
        test.stopTest(); 
    }
    
    @istest
    public static void reject_lot_test(){
        test.startTest();
        lot__c lotObj = [select id,Approval_Required__c from lot__c limit 1];
        lotobj.Approval_Required__c = true;
        update lotobj;
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(lotObj.id);
		Approval.ProcessResult result = Approval.process(app);
        Lot_approval_lwc_cntrl.reject_lot(lotObj.id);
        test.stopTest(); 
    }
}