@istest
public class Opportunity_lot_offer_summary_test {
   @istest
    public static void method1(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        RecursiveTriggerHandler.skip_all_lot_trigger = true;
        Lot__c lotObj = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        catConfigObj.Resale_Difficulty__c = 'High';
        catConfigObj.Assumed_Weight__c = 5;
        catConfigObj.Scrap_Value__c = 2;
        update catConfigObj;
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        oppObj.For_New_Unit_Offer_Price_Formula__c = true;
        update oppObj;
        decimal rev_percent = 20;
        
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, lotObj.id, MasterItemObj.Id, catConfigObj.id,contactObj.id );
        OppQuoteCalc.Unit_Value_Manual__c = 100;
        OppQuoteCalc.Quantity__c = 50;
        update OppQuoteCalc;
        Opportunity_lot_offer_summary.calculate_lot_offer(oppObj.id,rev_percent);
    }
}