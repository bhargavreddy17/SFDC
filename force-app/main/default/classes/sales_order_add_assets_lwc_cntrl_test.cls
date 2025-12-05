@isTest
public class sales_order_add_assets_lwc_cntrl_test {
    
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
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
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
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            lot__c lotObj = [select id from lot__c limit 1];    
            
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);          
            test.stopTest();  
        }
        
        
        
    } 
    
    @isTest static void add_assets_test(){
        asset__c astobj = [select id,E_Commerce__c,serial_number__c,Reason_for_change__c,Sales_Order_Number__c from asset__c limit 1];
        Sales_Order__c soobj = [select id,E_Commerce__c from Sales_Order__c limit 1];
          Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        Location__c loc_obj = [select id,name from location__c limit 1];
       
        string serial_number = astobj.serial_number__c;
        integer filter_limit = 5;
        decimal sold_price = 10;
        list<id> assetids = new list<id>();
        assetids.add(astobj.id);
        
        Asset_Sales_Container__c ast_bundle_obj = new Asset_Sales_Container__c();
        ast_bundle_obj.name = 'demo bundle';
        insert ast_bundle_obj;
        
        sales_order_add_assets_lwc_cntrl.getAssetList(filter_limit,serial_number,soobj.id); 
        sales_order_add_assets_lwc_cntrl.getLocationAssetsList(loc_obj.id,filter_limit,soobj.id);
         sales_order_add_assets_lwc_cntrl.getCategoryAssetsList(category_obj.id,filter_limit,soobj.id);
        sales_order_add_assets_lwc_cntrl.updateSelectedAssets(assetids,sold_price,soobj.id);
        sales_order_add_assets_lwc_cntrl.get_bundle_list();
 //       sales_order_add_assets_lwc_cntrl.update_assets(ast_bundle_obj.id,soobj.id,sold_price);
        
        astobj.E_Commerce__c = true;
        astobj.Asset_Sales_Container__c = ast_bundle_obj.id;
        soobj.E_Commerce__c = true;
        
        update astobj;
        update soobj;
        
        sales_order_add_assets_lwc_cntrl.getAssetList(filter_limit,serial_number,soobj.id); 
        sales_order_add_assets_lwc_cntrl.getLocationAssetsList(loc_obj.id,filter_limit,soobj.id);
        sales_order_add_assets_lwc_cntrl.getCategoryAssetsList(category_obj.id,filter_limit,soobj.id);
        sales_order_add_assets_lwc_cntrl.update_assets(ast_bundle_obj.id,soobj.id,sold_price);
    }

}