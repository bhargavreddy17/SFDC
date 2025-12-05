@isTest
public class razor_to_SFDC_data_destruction_test {

    static testMethod void test_lotservice_parse(){
       Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
            Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
            Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            Insert location;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
            Lot__c lotObj1 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        Asset__c assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id,lotObj1.id,catConfigObj.id);
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
         User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        insert u1;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'POST');
         req.requestUri = '/services/apexrest/Razor2SFDCdatadestruction/';
        String postData =  '{"Data_Destruction\":[{'+
		'   \"Asset\":"'+assetObj.id+'",'+
		'   \"Erasure_Status\":\"Success\",'+  
		'   \"HDDSerialNo\":\"21230\",'+
		'   \"Erasure_Date\":\"2022-06-1T08:48:17.000+0000\",'+
		'   \"Erasure_Method\":\"Destroyed\",'+
        '   \"Lot_No\":"'+lotObj1.id+'",'+
        '   \"Erasure_Source\":\"Octane\",'+
        '   \"Tested_By\":"'+u1.id+'"'+
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_SFDC_data_destruction.doPost();
         Test.stopTest();
    }
}