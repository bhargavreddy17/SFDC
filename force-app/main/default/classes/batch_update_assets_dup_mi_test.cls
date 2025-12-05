@isTest
public class batch_update_assets_dup_mi_test {
    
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
            
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);
            
            Category_Defects__c catdef_obj = new Category_Defects__c();
            catdef_obj.name = 'Screen';
            catdef_obj.Category_Config__c = category_obj.id; 
            insert catdef_obj;
            test.stopTest();  
        }
        
        System.runAs(u4) {
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c from asset__c limit 1];
            Asset_Return__c ast_ret_obj = new Asset_Return__c();
            ast_ret_obj.Asset__c = astobj.id;
            ast_ret_obj.Reason__c = 'Unknown';
            ast_ret_obj.Status__c = 'Unknown';
            ast_ret_obj.Set_Asset_Stage__c='Resale';
     //       ast_ret_obj.Set_Asset_Stage__c = 'Testing And Data Destruction';
            insert ast_ret_obj;
            
            
            CPU_Model__c cpu_obj = new CPU_Model__c();
            cpu_obj.name = 'i7-3540M';
            insert cpu_obj;
            
        }  
        
    }
    @isTest static void get_csv_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
       
           Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = category_obj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        mas.Screen_Size__c = '32';
        mas.so_avg_price__c = 500;
        mas.quotehistoryavgprice__c = 500;
        mas.Estimated_Weight__c = 20;
        
        insert mas;
        
        Master_Item__c mas1 = new Master_Item__c();
        mas1.Name = 'Test1';
        mas1.Category_Config__c = category_obj.id;
        mas1.Category__c = 'PC';
        mas1.Sub_Category__c = 'Laptop';
        mas1.Manufacturers__c = mnf.id;
        mas1.Part_Number_Manufacturer__c = 'abcdefgh';
        mas1.Default_Disposition__c = 'Testing and Data Destruction';
        mas1.Hard_Drive_Speed__c ='2056';
        mas1.Hard_Drive_Typee__c = 'Flash';
        mas1.Hard_Drive_Size__c = '512';
        mas1.Hard_Drive_Capacity_GB__c = 512;
        mas1.Memory_Capacity_GB__c = 32;
        mas1.Screen_Size__c = '32';
        mas1.so_avg_price__c = 500;
        mas1.quotehistoryavgprice__c = 500;
        mas1.Estimated_Weight__c = 20;
        
        insert mas1;
        
        Master_Item_Dup__c master_dup_obj = new Master_Item_Dup__c();
        master_dup_obj.master_dup_id__c = '123456abc';
        master_dup_obj.name = 'DELL ABCDEFGH';
        insert master_dup_obj;
        
        master_item__c masterobj = [select id,name from master_item__c limit 1];
        system.debug('masterobj --'+masterobj); 
  //      Master_item_dup_check_lwc_cntrl.get_mi_csv(); 
  //      Master_item_dup_check_lwc_cntrl.get_mi_simple_csv();
         batch_update_assets_dup_mi be = new batch_update_assets_dup_mi();
 		database.executeBatch(be,200); 
        test.stopTest();
        
    }

}