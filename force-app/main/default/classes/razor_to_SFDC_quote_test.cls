@isTest
public class razor_to_SFDC_quote_test {

    static testMethod void test_quote_get(){
      Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator()); 
       Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
         Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        lotObj.Opportunity__c = oppobj.id;
        update lotobj;
        Contact contactObj1 = TestDataFactory_New.createContact(true, accountObj.Id,'Downstream');
        RecursiveTriggerHandler.isFirstTime=true;
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, lotObj.id, MasterItemObj.Id, catConfigObj.id,contactObj1.id );
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'GET');
         req.requestUri = '/services/apexrest/Razor2SFDC_quote/2022-04-15T08:48:17.000+0000_2022-09-17T19:17:27.000+0000';
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         razor_to_SFDC_quote.getItem();
         Test.stopTest();
    }
}