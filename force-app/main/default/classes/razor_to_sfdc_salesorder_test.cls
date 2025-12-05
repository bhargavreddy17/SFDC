@isTest
public class razor_to_sfdc_salesorder_test {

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
            RecursiveTriggerHandler.skip_all_lot_trigger = true;
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        Lot_Package__c lotPackage = New Lot_Package__c();
        lotPackage.Status__c = 'Completed';
        lotPackage.Razor_Id__c = 'testabc';    
        lotPackage.Lot__c = lotObj2.Id;
        insert lotPackage;  
            
        }
        
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            sop.Razor_Id__c = 'testabc';
            insert sop;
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
        }
     }
        @isTest static void razr_salesorder_test(){
        
        Account accountObj = [select id,name from account where name ='Test Account' limit 1];
        Contact conObj = [select id,name from contact where accountid =:accountObj.id ];
        Asset__c assetObj = [select id,name from asset__c ];
        assetObj.Razor_Id__c = '009988';
        RecursiveTriggerHandler.skip_all_asset_trigger = true;
        update assetObj;   
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.addHeader('httpMethod', 'POST');
        req.requestUri = '/services/apexrest/SalesOrderRazor/';
        String postData =  '{"Salesorder\":[{'+
		'   \"razor_salesorder\":\"112233\",'+
		'   \"salesorder_stage\":\"New\",'+
		'   \"account_name\":\"'+accountObj.Name+'",'+
  		'   \"account_Id\":"'+accountObj.id+'",'+
		'   \"contact_name\":"'+conObj.name+'",'+
        '   \"salesorder_type\":\"Resale\",'+  
        '   \"Sfdc_package\":['+
            '      {'+
            '         \"package_number\":\"testabc\"'+
            '      }'+
            '   ],'+
       '    \"sfdc_asset\":['+
            '      {'+
            '         \"razor_ID\":\"009988\",'+
             '         \"salesorder_no\":\"112233\",'+
             '         \"package_no\":\"testabc\",'+
             '         \"sold_price\":\"31\"'+
            
            '      }'+
            '   ]'+
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_sfdc_salesorder.doPost();
         Test.stopTest();
     }
   

}