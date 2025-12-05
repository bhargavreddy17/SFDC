@istest
public class Salesorder_asset_import_controller_test {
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
    }
    
    @isTest static void generate_sku_Asset_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.startTest();
        
        Sales_Order__c SO = [select id,name from sales_order__c limit 1];
        asset__c ast = [select id,Reason_for_change__c,Sales_Order_Number__c from asset__c limit 1];
        system.debug('astobj --'+ast);
        system.debug('sales_order --'+SO);    
        
        //    test.stopTest();
        
        
        
        Id Asset_id = ast.id != null? ast.id: '';
        Id Salesorder_id = so.id != null? so.id: '';
        string sold_price =  '10';
        String update_so_soldprice_csv_header;
        List<String> update_so_soldprice_csv = new List<String>();
        
        String csvRowVal = Asset_id + ',' + Salesorder_id + ',' +sold_price;
        update_so_soldprice_csv.add(csvRowVal);
        
        update_so_soldprice_csv_header = 'Asset,Sales Order,Sold Price' ;
        
        String csvFile1 = update_so_soldprice_csv_header+'\n' + String.join(update_so_soldprice_csv,'\n');
        system.debug('csvFile1'+csvFile1);
        Attachment attach = new Attachment();
        Blob b ;
        b = Blob.valueOf(csvFile1);  
        attach.Body = b;
        attach.Name = 'Update SO and Sold Price '+system.now() +'.csv';
        attach.IsPrivate = false;
        attach.ParentId = so.id;
        insert attach;
        
        
        
        ContentVersion conVer = new ContentVersion();
        conVer.ContentLocation = 'S';
        conVer.PathOnClient = 'taskFile.csv'; 
        conVer.Title = 'Task Test Files'; 
        conVer.VersionData = Blob.valueOf(csvFile1);
        insert conVer;  
        
        
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
        ContentDocumentLink conDocLink = New ContentDocumentLink();
        conDocLink.LinkedEntityId = so.id;
        conDocLink.ContentDocumentId = conDoc;  
        conDocLink.shareType = 'V';
        insert conDocLink;
        
        
        
        ContentDocumentLink ContentDocumentLink_obj =  [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: so.id];
        system.debug('ContentDocumentLink_obj ' +ContentDocumentLink_obj);
        ContentDocument doc_obj =  [Select Id ,Title from ContentDocument Where ID =:ContentDocumentLink_obj.ContentDocumentId];
        system.debug('doc_obj ' +doc_obj);
        
        
        String Asset_name = ast.id != null? ast.id: '';
        String Salesorder_name = so.id != null? so.id: '';
        string sold_pricename =  '10';
        String update_so_soldprice_csv_header_name;
        List<String> update_so_soldprice_csv_name = new List<String>();
        
        String csvRowVal1 = Asset_id + ',' + Salesorder_id + ',' +sold_price;
        update_so_soldprice_csv_name.add(csvRowVal1);
        
        update_so_soldprice_csv_header_name = 'Asset,Sales Order,Sold Price' ;
        
        String csvFile2 = update_so_soldprice_csv_header_name+'\n' + String.join(update_so_soldprice_csv_name,'\n');
        system.debug('csvFile1'+csvFile1);
        Attachment attach1 = new Attachment();
        Blob b1 ;
        b1 = Blob.valueOf(csvFile2);  
        attach1.Body = b1;
        attach1.Name = 'Update SO and Sold Price '+system.now() +'.csv';
        attach1.IsPrivate = false;
        attach1.ParentId = so.id;
        insert attach1;
        
        
        
        ContentVersion conVer1 = new ContentVersion();
        conVer1.ContentLocation = 'S';
        conVer1.PathOnClient = 'taskFile.csv'; 
        conVer1.Title = 'Task Test Files'; 
        conVer1.VersionData = Blob.valueOf(csvFile2);
        insert conVer1;  
        
        
        Id conDoc1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer1.Id].ContentDocumentId;
        ContentDocumentLink conDocLink1 = New ContentDocumentLink();
        conDocLink1.LinkedEntityId = so.id;
        conDocLink1.ContentDocumentId = conDoc1;  
        conDocLink1.shareType = 'V';
        insert conDocLink1;
        
        
        
        
        ContentDocument doc_obj1 =  [Select Id ,Title from ContentDocument Where ID =:conDocLink1.ContentDocumentId];
        system.debug('doc_obj ' +doc_obj);
        
        Salesorder_asset_import_controller.update_asset_with_so_and_sold_price_on_id(doc_obj.Id); 
        Salesorder_asset_import_controller.get_asset(so.id);
        Salesorder_asset_import_controller.test_method();
        Salesorder_asset_import_controller.test_method();
        Salesorder_asset_import_controller.get_asset_blank(so.id);
        Salesorder_asset_import_controller.update_asset_with_so_and_sold_price_on_id(doc_obj.Id);
        Salesorder_asset_import_controller.update_asset_with_so_and_sold_price_on_Name(doc_obj1.Id);
   //     Salesorder_asset_import_controller.update_assets_with_so_sop_soldprice_on_id(doc_obj.Id);
   //     Salesorder_asset_import_controller.update_assets_with_so_sop_soldprice_on_name(doc_obj.Id);
        Salesorder_asset_import_controller.update_so_pkg_on_id(doc_obj.Id,so.id);
        Salesorder_asset_import_controller.update_so_pkg_on_name(doc_obj.Id,so.id);
        Salesorder_asset_import_controller.remove_so_sop_soldprice(doc_obj.Id,so.id);  
        
        
        test.stopTest();
    }
}