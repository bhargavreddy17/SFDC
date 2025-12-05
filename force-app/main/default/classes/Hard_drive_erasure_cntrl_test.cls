@isTest
public class Hard_drive_erasure_cntrl_test {
    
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
            lot.Processing_Center__c = 'Arizona';
            update lot;           
            
        }
        System.runAs(u2) {
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1];            
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig_hard_drive(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id,name from Cat_Subcat_Config__c where Category__c = 'Component' AND Subcategory__c = 'Hard Drive' limit 1];
            category_obj.Name = 'Component - Hard Drive';
            update category_obj;
            system.debug('category_obj '+category_obj);
            lot__c lotObj = [select id from lot__c limit 1];
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            Asset__c assetObj1 = TestDataFactory_New.CreateAsset3(true, master_item_obj.id,lotObj.id,category_obj.id);
            
            
            test.stopTest();
        }
    }
   
    @isTest static void Hard_drive_erasure_test(){
        
        Asset__c astobj = [Select id,name,serial_number__c,Category_Config__r.name  from asset__c limit 1];
        Asset__c astobj2 = [Select id,name,serial_number__c,Category_Config__r.name  from asset__c where id !=:astobj.id limit 1];
        system.debug('astobj '+astobj);
        system.debug('astobj2 '+astobj2);
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.addHeader('httpMethod', 'POST');
        req.requestUri = '/services/apexrest/Hard_drive_erasure/';
        string erasr_date = '10/14/2022 11:46 AM';
        String postData =  '{"Asset\":[{'+
            '   \"Serial_Number\":"'+astobj.serial_number__c+'",'+
            '   \"Erasure_status\":"Success",'+ 
            '   \"Erasure_date\": "'+erasr_date+'"'+
            '}]}';
        req.requestBody = Blob.valueof(postData);
        RestContext.request = req; 
        RestContext.response= res;
        Test.startTest();
        Hard_drive_erasure_cntrl.doPost();        
        Test.stopTest();
        
    }
    
    @isTest static void Hard_drive_erasure_test2(){
        
        Asset__c astobj = [Select id,name,serial_number__c,Category_Config__r.name  from asset__c limit 1];
        Asset__c astobj2 = [Select id,name,serial_number__c,Category_Config__r.name  from asset__c where id !=:astobj.id limit 1];
        system.debug('astobj '+astobj);
        system.debug('astobj2 '+astobj2);
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        string erasr_date = '10/14/2022 11:46 AM';
        req.addHeader('httpMethod', 'POST');
        req.requestUri = '/services/apexrest/Hard_drive_erasure/';
        String postData =  '{"Asset\":[{'+
            '   \"Serial_Number\":"'+astobj.serial_number__c+'",'+
            '   \"Erasure_status\":"Failure",'+ 
        	'   \"Erasure_date\": "'+erasr_date+'"'+
            '}]}';
  /*      
        String json = '{ \"Asset\":'+
		'   [{\"Serial_Number\":\"asdads\",'+
		'     \"Erasure_status\":\"Failure\",'+
		'     \"Erasure_date\": \"10/14/2022 11:46 AM\"'+
		'   }'+
		'  ]  '+
		'}';
   */
        req.requestBody = Blob.valueof(postData);
        RestContext.request = req; 
        RestContext.response= res;
        Test.startTest();
        Hard_drive_erasure_cntrl.doPost();        
        Test.stopTest();
  
    }
}