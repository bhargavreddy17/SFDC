@istest
public class quote_calculation_trigger_cntrl_test {
@testSetup static void test_data_set_up(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        test.startTest();
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
         Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        Contact contactObj1 = TestDataFactory_New.createContact(true, accountObj.Id,'Downstream');
        RecursiveTriggerHandler.isFirstTime=true;
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, lotObj.id, MasterItemObj.Id, catConfigObj.id,contactObj1.id );
        test.stopTest();
    }
        @istest
    public static void quote_calculation1(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='Tiered FMV Formula';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        
        update oppobj;
        OppQuoteCalc.Quantity__c=9;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
    } 
    @istest
    public static void quote_calculation2(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='60% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Quantity__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
    }
      @istest
    public static void quote_calculation3(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        test.startTest();
        oppobj.Calculate_Offer_By__c='75% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Quantity__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
        test.stopTest();
    }
      @istest
    public static void quote_calculation4(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='70% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Quantity__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
    }
      @istest
    public static void quote_calculation5(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
         oppobj.Calculate_Offer_By__c='50% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Quantity__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
    }
      @istest
    public static void quote_calculation6(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='Tiered FMV Formula';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Offer_Price_Manual__c=9;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
         }
      @istest
    public static void quote_calculation7(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='60% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Offer_Price_Manual__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
         }
      @istest
    public static void quote_calculation8(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='75% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Offer_Price_Manual__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
         }
      @istest
    public static void quote_calculation9(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
        oppobj.Calculate_Offer_By__c='70% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Offer_Price_Manual__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        update OppQuoteCalc;
         }
      @istest
    public static void quote_calculation10(){
        Quote_Calculation__c OppQuoteCalc =[select id from Quote_Calculation__c];
        Opportunity oppObj =[Select id from Opportunity];
         oppobj.Calculate_Offer_By__c='50% Rev Share';
        RecursiveTriggerHandler.skip_all_opportunity_trigger =true;
        update oppobj;
        OppQuoteCalc.Offer_Price_Manual__c=8;
        RecursiveTriggerHandler.isFirstTime = true;
        
        update OppQuoteCalc;
        quote_calculation_trigger_cntrl.test();
    }
}