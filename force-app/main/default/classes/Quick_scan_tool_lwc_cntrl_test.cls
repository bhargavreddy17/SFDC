@isTest
public class Quick_scan_tool_lwc_cntrl_test {
    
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
            insert location;
            Location__c loc_obj2 = TestDataFactory_New.createLocation2(false, 'Station',false);
            insert loc_obj2;
            Location__c loc_obj3 = TestDataFactory_New.createLocation3(false, 'Lane',false);
            insert loc_obj3;
            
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
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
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
            
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);
            
            Category_Defects__c catdef_obj = new Category_Defects__c();
            catdef_obj.name = 'Screen';
            catdef_obj.Category_Config__c = category_obj.id; 
            insert catdef_obj;
            test.stopTest();  
        }
    }
    
    public static testmethod void get_object_name_test(){
        test.startTest();
        location__c loc_obj = [select id,name from location__c limit 1];
        Quick_scan_tool_lwc_cntrl.get_object_name(loc_obj.id);
        test.stopTest();
    }
    
    public static testmethod void update_asset_or_location_test(){
        test.startTest();
        
        location__c loc_obj = [select id,name,type__c from location__c limit 1];       
        loc_obj.Type__c = 'Box';
        update loc_obj;
        system.debug('first location '+loc_obj);
        location__c loc_obj2 = [select id,name,type__c from location__c where type__c= 'Station' ];
        system.debug('second location '+loc_obj2);
        loc_obj2.type__c = 'Station';
        update loc_obj2;
        
        
     
        Asset__c astobj = [select id,name from asset__c limit 1];
        Quick_scan_tool_lwc_cntrl.update_asset_or_location(loc_obj.id,'location__c',astobj.id,'Asset__c');
        Quick_scan_tool_lwc_cntrl.update_asset_or_location(loc_obj.id,'location__c',loc_obj.id,'location__c');
        Quick_scan_tool_lwc_cntrl.update_asset_or_location(loc_obj2.id,'location__c',loc_obj.id,'location__c');
        
        test.stopTest();
    }
    
    public static testmethod void update_asset_or_location_test2(){
        location__c loc_obj_ware = [select id,name,type__c from location__c where type__c = 'Warehouse' limit 1];
        location__c loc_obj3 = [select id,name,type__c from location__c where type__c= 'Lane' ];
        Quick_scan_tool_lwc_cntrl.update_asset_or_location(loc_obj_ware.id,'location__c',loc_obj3.id,'location__c');
        
    }
    
    public static testmethod void update_asset_or_location_test3(){
        location__c loc_obj_pallet = [select id,name,type__c from location__c where type__c = 'Warehouse' limit 1];
        
        location__c loc_obj3 = [select id,name,type__c from location__c where type__c= 'Station' ];
        Quick_scan_tool_lwc_cntrl.update_asset_or_location(loc_obj_pallet.id,'location__c',loc_obj3.id,'location__c');
        
    }

}