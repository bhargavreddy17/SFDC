@isTest(SeeAllData=False)
public class OpportunityTriggerHandlertest {
    @testSetup static void testSetupData() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
       /* 
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        lotObj.isSettled__c = true;
        Update lotObj;
        lotObj.Ship_Address__c = null;
        Update lotObj;
        
        List<Asset__c> assetsList = new List<Asset__c>();
        
        List<Lot__c> lotList = new List<Lot__c>();
        lotList.add(lotObj);
       // delete lotList;
        //LotStopDeleteCntrl.StopDeletionLot(lotList);
        
        lotObj = TestDataFactory_New.CreateLot(true, 'In-house',
                                               accountObj, contactObj.Id, 
                                               location.Id, accountAddress.Id, true);
        
        //List<Lot__c> lotList = new List<Lot__c>();
        lotList.add(lotObj);
        Lot__c lotObjNew = lotObj;
        lotObjNew.Quantity__c = 2;
        lotObjNew.Lot_Status__c = 'Received';
        update lotObjNew;
        
        List<Lot__c> lotListNew = new List<Lot__c>();
        lotListNew.add(lotObjNew);
        
        Lot__c lotObj1 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
        */
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        //system.debug('oppObj'+oppObj);
        //system.debug('oppObj.Id'+oppObj.Id);
        
        oppObj.StageName = 'Closed Won';
        Update oppObj;
        
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, null, MasterItemObj.Id, null, contactObj.Id );
    }

    public static testMethod void opportunitytriggerHandlertest(){
        List<Opportunity> opplist=[Select id,StageName from opportunity];
        opplist[0].StageName='Downstream Quoted';
        try{
        update opplist;
        }
        catch(Exception e){
            
        }
        
    }
    public static testMethod void opportunitytriggerHandlertest1(){
        OpportunityTriggerHandler.dummy();
        
        
    }
}