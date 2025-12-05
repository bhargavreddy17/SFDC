@isTest
public class razor_to_SFDC_test {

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
            Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            RecursiveTriggerHandler.skip_all_lot_trigger = true;
            Lot__c lot = 
                TestDataFactory_New.CreateLotWithOpp(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true,oppObj.Id);
           lot.Processing_Center__c = 'Texas';
           lot.Razor_Last_Updated__c = system.now();
           lot.Internal_brand__c = 'Avail Recovery';
            update lot;
        Lot_Package__c lotPackage = New Lot_Package__c();
        lotPackage.Status__c = 'Completed';
        lotPackage.Razor_Id__c = '556677';    
        lotPackage.Lot__c = lot.Id;
        insert lotPackage;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
            
            Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, lot.id, MasterItemObj.Id, catConfigObj.id,contactObj.id );
            
            
        }
        
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
            
              
        }
        test.startTest();
        System.runAs(u3) {
            
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            lot__c lotObj = [select id from lot__c limit 1];
        RecursiveTriggerHandler.skip_all_asset_trigger = true;    
        Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id);
        Manufacturer__c mnf = new Manufacturer__c();
    	mnf.Name='Dell'; 
        insert mnf;
        }
     }
        @isTest static void razr_sfdc_post_test(){
        
        Account accountObj = [select id,name from account where name ='Test Account' limit 1];
        Contact conObj = [select id,name from contact where accountid =:accountObj.id ];
        Asset__c assetObj = [select id,name from asset__c ];
        opportunity oppObj = [select id,name from opportunity limit 1];    
        lot__c lotObj = [select id,name from lot__c limit 1];
        lotObj.Opportunity__c = oppObj.id;
        update lotObj;    
        Master_Item__c master_item_obj = [select id,name from Master_Item__c limit 1];
        Manufacturer__c manu_obj = [select id,name from Manufacturer__c limit 1];    
        assetObj.Razor_Id__c = '009988';
        RecursiveTriggerHandler.skip_all_asset_trigger = true;
        update assetObj;   
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.addHeader('httpMethod', 'POST');
        req.requestUri = '/services/apexrest/Razor2SFDC/';
        String postData =  '{"lots\":[{'+
		'   \"sfdc_lot_number\":"'+lotObj.name+'",'+
		'   \"sfdc_lot_id\":"'+lotObj.id+'",'+
		'   \"lot_status\":\"Pending\",'+
  		'   \"Razor_inbound_order\":\"556677\",'+
        '   \"sfdc_lot_package\":['+
            '      {'+
            '         \"razor_lot_ID\":\"556677\",'+
            '         \"lp_status\":\"Completed\",'+
            '         \"razor_weight\":\"10\"'+
            '      }'+
            '   ],'+
       '    \"sfdc_asset\":['+
            '      {'+
            '         \"razor_lot_ID\":\"556677\",'+
             '         \"razor_ID\":\"112233\",'+
             '         \"razor_lot_no\":"'+lotObj.name+'",'+
             '         \"stage\":\"Resale\",'+
            '         \"part_number\":"'+master_item_obj.name+'",'+
             '         \"manufacturer\":"'+manu_obj.name+'",'+
            '         \"serial_number\":\"45645601\",'+
             '         \"defects\":\"\",'+
            '         \"sfdc_itemid\":"'+master_item_obj.name+'"'+
            '      }'+
            '   ]'+
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_SFDC.doPost();
         Test.stopTest();
     }
    @isTest static void razr_sfdc_get_test(){
      
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator()); 
        opportunity oppObj = [select id,name from opportunity limit 1];
        lot__c lotObj = [select id,name from lot__c limit 1];
        lotObj.Opportunity__c = oppObj.id;
        update lotObj;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'GET');
         req.requestUri = '/services/apexrest/Razor2SFDC/2022-04-15T08:48:17.000+0000_2022-09-30T19:17:27.000+0000';
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_SFDC.getItem();
         Test.stopTest();
    }
}