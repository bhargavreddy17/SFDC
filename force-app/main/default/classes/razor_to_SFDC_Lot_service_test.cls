@isTest
public class razor_to_SFDC_Lot_service_test {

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
        
         Lot_Service__c lot_servc_obj = new Lot_Service__c();
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Unit_Price__c = 10;
        lot_servc_obj.Razor_Id__c = '112233';
        lot_servc_obj.Lot_Services__c = lotObj1.id;
        insert lot_servc_obj; 
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'POST');
         req.requestUri = '/services/apexrest/Razor2SFDCLot_service/';
        String postData =  '{"Lot_Service\":[{'+
		'   \"Lot_Number\":"'+lotObj1.id+'",'+
		'   \"Lot_service_razor_id\":\"112233\",'+
		'   \"Service_Type\":\"Logistics\",'+
		'   \"Quantity\":\"1\",'+
		'   \"Unit_Price\":\"10\",'+
        '   \"Description\":\"Random Description\"'+    
            '},{'+
		'   \"Lot_Number\":"'+lotObj1.id+'",'+
		'   \"Lot_service_razor_id\":\"2345\",'+
		'   \"Service_Type\":\"Logistics\",'+
		'   \"Quantity\":\"1\",'+
		'   \"Unit_Price\":\"10\",'+
        '   \"Description\":\"Random Description\"'+    
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_SFDC_Lot_service.doPost();
         Test.stopTest();
    }
    
}