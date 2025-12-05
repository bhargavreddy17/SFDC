@istest
public class Delete_process_for_asset_test {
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
    
    /*    Modified by Pradeep Barla for 1067 code starts
          System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
           Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');//Modified by Pradeep Barla for 1067
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id); //Modified by Pradeep Barla for 1067
           Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            RecursiveTriggerHandler.skip_all_lot_trigger =true;
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        }  Code Ends  */ 
     
        
        System.runAs(u2) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream'); //Modified by Pradeep Barla for 1067
          //  account accntobj = [select id from account where name ='Test Account' limit 1];//Modified by Pradeep Barla for 1067
           // lot__c lotObj = [select id from lot__c limit 1]; //Modified by Pradeep Barla for 1067
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accountObj.id);//Modified by Pradeep Barla for 1067
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            //Modified by Pradeep Barla for 1067 Code Starts
             Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accntobj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accntobj.Id);
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accntobj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            //Code Ends
            
            lot__c lotObj = [select id from lot__c limit 1];
            lotObj.Lot_Status__c = 'Settled';
            update lotObj;
            RecursiveTriggerHandler.skip_all_asset_trigger =true;
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            RecursiveTriggerHandler.skip_all_asset_trigger =true;
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);
            system.debug('ast_obj '+assetObj);
            system.debug('assetObj1 '+assetObj);
            Category_Defects__c catdef_obj = new Category_Defects__c();
            catdef_obj.name = 'Screen';
            catdef_obj.Category_Config__c = category_obj.id; 
            insert catdef_obj;
            
            Asset_Return__c ast_ret_obj = new Asset_Return__c();
            ast_ret_obj.Asset__c = assetObj.id;
            ast_ret_obj.Reason__c = 'Unknown';
            ast_ret_obj.Status__c = 'Unknown';
            ast_ret_obj.Set_Asset_Stage__c='Resale';
            insert ast_ret_obj;
           
        }
        
    }
    @isTest static void Delete_process_for_asset_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        set<id> lot_id = new set<id>();
        Sales_Order__c SOObj  = [select id from Sales_Order__c limit 1];
        list<asset__c> ast_list = [select id,lot_no__c,lot_no__r.Lot_Status__c,Sales_Order_Number__c,Serial_Number__c from asset__c];
        system.debug('ast_list before'+ast_list);
        for(asset__c ast:ast_list){
           lot_id.add(ast.lot_no__c);
           ast.Sales_Order_Number__c = SOObj.id;
           ast.Sold_Price__c = 10;
        }
        RecursiveTriggerHandler.skip_all_asset_trigger =true;
        update ast_list;
         system.debug('ast_list after'+ast_list);
        lot__c lotObj = [select id,Lot_Status__c from lot__c where id in: lot_id];
        system.debug('lotObj before'+lotObj);
        lotObj.Lot_Status__c = 'Settled';
        test.startTest();
        RecursiveTriggerHandler.skip_all_lot_trigger =true;
        update lotObj;
        system.debug('lotObj after'+lotObj);
       
        
        
        
        Database.executeBatch(new Delete_process_for_asset(),1);
        test.stopTest(); 
      
    }
}