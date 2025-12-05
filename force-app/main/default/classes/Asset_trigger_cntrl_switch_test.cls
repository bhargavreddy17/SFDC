@istest
public class Asset_trigger_cntrl_switch_test {
    
    @testSetup static void test_data_set_up() {
        System.debug('SOQL Queries Used Before TestData setup: ' + Limits.getQueries());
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
            System.debug('SOQL Queries Used Before U2: ' + Limits.getQueries());
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
             Account accntobj = TestDataFactory_New.createAccount(true,'Upstream');//Modified by Pradeep Barla for 1074
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
            System.debug('SOQL Queries Used After U2: ' + Limits.getQueries());
        }
        
        System.runAs(u2) {
            System.debug('SOQL Queries Used Before U3: ' + Limits.getQueries());
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accntobj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accntobj.Id);
            
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
             Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accntobj, contactObj.Id
                                              , null, accountAddress.Id, true);
          
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            test.startTest();
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj2.id,category_obj.id); 
            Asset_Return__c ast_ret_obj = new Asset_Return__c();
            ast_ret_obj.Asset__c = assetObj.id;
            ast_ret_obj.Reason__c = 'Unknown';
            ast_ret_obj.Status__c = 'Unknown';
            ast_ret_obj.Set_Asset_Stage__c='Resale';
     //       ast_ret_obj.Set_Asset_Stage__c = 'Testing And Data Destruction';
            insert ast_ret_obj;
            
            Category_Defects__c catdef_obj = new Category_Defects__c();
            catdef_obj.name = 'Screen';
            catdef_obj.Category_Config__c = category_obj.id; 
            insert catdef_obj;
            test.stopTest();
            System.debug('SOQL Queries Used After U3: ' + Limits.getQueries());
        }
         
        System.runAs(u3) {
            System.debug('SOQL Queries Used Before U4: ' + Limits.getQueries());
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            CPU_Model__c cpu_obj = new CPU_Model__c();
            cpu_obj.name = 'i7-3540M';
            insert cpu_obj;
           System.debug('SOQL Queries Used After U4: ' + Limits.getQueries()); 
        }
        System.debug('SOQL Queries Used After TestData setup: ' + Limits.getQueries());
    }
    
    
    @isTest static void generate_sku_Asset_test(){
        System.debug('SOQL Queries Used Inside ASSET: ' + Limits.getQueries());
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c from asset__c limit 1];
        system.debug('astobj --'+astobj);  
        astobj.Reason_for_change__c = 'random reason';  
        update astobj;
        System.debug('SOQL Queries Used After Update ASSET: ' + Limits.getQueries());
        test.stopTest();
        
    }
    
    @isTest static void test_asset_so_pending_packaging(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c,asset_stage__c from asset__c limit 1];
        system.debug('ast before update '+astobj);
        Sales_Order__c soobj = [select id,name,Type__c from Sales_Order__c where Type__c = 'Resale'];
        system.debug('salesorder '+soobj);
        astobj.Sales_Order_Number__c = soobj.id;
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update astobj;
        test.stopTest();
    }
    
    @isTest static void test_offset_calculator(){  
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        
        CPU_Model__c cpu_obj = [select id from CPU_Model__c limit 1]; 
        Global_Element__c glob_element_obj = new Global_Element__c();
        glob_element_obj.name = 'Baseline Laptop';
        insert glob_element_obj;
        PC_Calculator_Offset__c gen1 = new PC_Calculator_Offset__c();
        gen1.Category_Config__c =category_obj.id;
        gen1.Offset__c =10;
        gen1.Offset_Type__c ='Series';
        insert gen1;
        CPU_Generation_Series__c cpu_gen_obj1 = new CPU_Generation_Series__c();
        cpu_gen_obj1.name = 'i5';
        cpu_gen_obj1.CPU_Model__c = cpu_obj.id;
        cpu_gen_obj1.Series__c =gen1.id;
        cpu_gen_obj1.Category_Config__c = category_obj.id;
        insert cpu_gen_obj1;
        
        PC_Calculator_Offset__c gen = new PC_Calculator_Offset__c();
        gen.Category_Config__c =category_obj.id;
        gen.Offset__c =10;
        gen.Offset_Type__c ='Generation';
        insert gen;
        CPU_Generation_Series__c cpu_gen_obj = new CPU_Generation_Series__c();
        cpu_gen_obj.name = 'i5';
        cpu_gen_obj.CPU_Model__c = cpu_obj.id;
        cpu_gen_obj.Generation__c =gen.id;
        cpu_gen_obj.Category_Config__c = category_obj.id;
        
        insert cpu_gen_obj;
        
        Sales_Order__c soobj = [select id,name,Type__c from Sales_Order__c where Type__c = 'Resale'];
        asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c,Category_Name__c,Asset_Stage__c,Category_Config__r.name from asset__c limit 1];
        system.debug('asset at 182'+astobj);
        astobj.CPU_Model__c=cpu_obj.id;
        astobj.Reason_for_change__c = 'randomly changed';
        astobj.Sales_Order_Number__c = soobj.id;
        astobj.Asset_Stage__c = 'Sold';
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update astobj;
        system.debug('asset at 192'+astobj);
        test.stopTest();
    }
    
    @isTest static void test_create_asset_defect_screen(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c,Category_Name__c,defects__c from asset__c limit 1];
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        astobj.Defects__c = (String.isBlank(astobj.Defects__c) ? '' : astobj.Defects__c + '; ') + 'Screen';
        update astobj;
        astobj.Defects__c = (String.isBlank(astobj.Defects__c) ? '' : astobj.Defects__c + '; ') + 'Missing Ram';
        update astobj;   
        astobj.Defects__c = (String.isBlank(astobj.Defects__c) ? '' : astobj.Defects__c + '; ') + 'No Power';
        update astobj;  
        astobj.Defects__c = (String.isBlank(astobj.Defects__c) ? '' : astobj.Defects__c + '; ') + 'keyboard Malfunction';
        update astobj;   
        system.debug('asset at 182'+astobj); 
        test.stopTest();
         System.debug('SOQL Queries Used Before U4: ' + Limits.getQueries());
    }
  
    @isTest static void test_asset_stage(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        asset__c astobj = [select id,Lot_No__r.recycling__c,Reason_for_change__c,Sales_Order_Number__c,Category_Name__c,defects__c from asset__c limit 1];
        system.debug('asset at 201 '+astobj);
        lot__c lotobj = [select id,recycling__c from lot__c limit 1];
        lotobj.recycling__c = true;
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update lotobj;
        system.debug('lotobj --'+lotobj); 
        test.stopTest();
    }
    @isTest static void test_update_cpu_model(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        id category_id;
        asset__c astobj = [select id,Lot_No__r.recycling__c,Reason_for_change__c,Category_Config__c,Category_Name__c,defects__c,CPU_Model__c from asset__c limit 1];
        system.debug('asset at 154 '+astobj);
        category_id =astobj.Category_Config__c; 
        Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        system.debug('category_obj --'+category_obj);
        astobj.Reason_for_change__c = 'a';
        astobj.CPU_Model__c = null;
        astobj.Category_Config__c = category_obj.id;
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update astobj;
        system.debug('astobj --'+astobj);
        test.stopTest();
    }
    
    
    @isTest static void test_update_RMA_credit_asset_return(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
        Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        lot__c lotObj = [select id from lot__c limit 1];
        
        Asset__c assetObj = TestDataFactory_New.CreateAsset3(true, master_item_obj.id,lotObj.id,category_obj.id);
        
        delete assetObj;
        test.stopTest();   
    }
   
   @isTest static void update_config_on_asset_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        Sales_Order__c soobj = [select id,name,Type__c from Sales_Order__c where Type__c = 'Resale'];
        so_package__c sopackage =[select id from so_package__c where Sales_Order__c=:soobj.id];
        asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c,Sold_Price__c,defects__c from asset__c  limit 1];
        astobj.Category_Config__c = null;
        astobj.Sales_Order_Number__c=soobj.id;
        astobj.SOPackage__c=sopackage.id;
        astobj.Asset_Stage__c ='sold';
astobj.Sold_Price__c = 10;
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update astobj; 
        system.debug('329');
        test.stopTest();
         System.debug('SOQL Queries Used Before U4: ' + Limits.getQueries());
    }
    @isTest static void calculate_fmv_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        lot__c lotObj = [select id from lot__c limit 1]; 
        lotObj.Calculate_Settlement_By__c='50% Rev Share';
        RecursiveTriggerHandler.skip_all_lot_trigger =true;
        update lotObj;
        system.debug('342');
        test.stopTest();
    }
    @isTest static void rma_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        Sales_Order__c soobj = [select id,name,Type__c from Sales_Order__c where Type__c = 'Resale'];
        asset__c ast =[select id,Asset_Return__c from asset__c limit 1];
    	Asset_Return__c ast_ret_obj = new Asset_Return__c();
            ast_ret_obj.Asset__c = ast.id;
            ast_ret_obj.Reason__c = 'Unknown';
            ast_ret_obj.Status__c = 'Unknown';
            insert ast_ret_obj;
        
        ast.Asset_Return__c =ast_ret_obj.id;
        ast.Sales_Order_Number__c =soobj.id;
        RecursiveTriggerHandler.set_of_new_asset_after_update.clear();
        update ast; 
        
         test.stopTest();
    }
    @isTest static void fmv_calculate1(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        account accountObj =[select id from account limit 1];
        contact contactobj =[select id from contact limit 1];
        account_address__c accountAddressId=[select id from account_address__c limit 1];
        location__c location =[select id from location__c limit 1];
        Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
        Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
        Lot__c lot =TestDataFactory_New.createlot11(accountObj,contactobj,accountAddressId,'50% Rev Share');
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(false, accountObj.Id, contactObj.Id );
        RecursiveTriggerHandler.skip_all_opportunity_trigger=true;
        insert oppObj;
        lot.Opportunity__c=oppObj.id;
        RecursiveTriggerHandler.skip_all_lot_trigger=true;
        update lot;
        Quote_Calculation__c quote_cal = TestDataFactory_New.CreateOppQuoteCalc(true, oppObj.id, Lot.Id, master_item_obj.id, category_obj.id, contactobj.id);
      
        asset__c ast1 =TestDataFactory_New.CreateAsset4(true,master_item_obj.id,lot.id,category_obj.id,'testingfmv2');
        ast1.Reason_for_change__c='a';
        update ast1;
        system.debug('asset '+ast1);
        
         test.stopTest();
    }
    
    @isTest static void child_ast_summary_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        asset__c ast =[select id,Asset_Return__c,In_Parent_Asset__c from asset__c limit 1];
        location__c loc_obj = [select id,name from location__c limit 1];
        Asset_Sales_Container__c ast_bundle = new Asset_Sales_Container__c();
        ast_bundle.name = 'test bundle';
        insert ast_bundle;
         system.debug('asset at 372'+ast);
        ast.Location__c = null;
         RecursiveTriggerHandler.set_of_new_asset_before_update.clear();
        update ast;
        system.debug('asset at 376'+ast);
        ast.Location__c = loc_obj.id;
         RecursiveTriggerHandler.set_of_new_asset_before_update.clear();
        update ast;
        system.debug('asset at 379'+ast);
        ast.Asset_Sales_Container__c = ast_bundle.id;
        ast.Asset_Sales_Bundle_Estimated_Price__c = 11;
         RecursiveTriggerHandler.set_of_new_asset_before_update.clear();
        update ast;
        system.debug('bundle'+ast.Asset_Sales_Container__c);
        system.debug('bundle'+ast.Asset_Sales_Bundle_Estimated_Price__c);
        asset_trigger_cntrl_switch.test();  
       
        Test.stopTest();
    }
  
    
}