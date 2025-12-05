@isTest
public class account_last_created_record_test {
 @isTest   
 public static void StopDeletionLotTest(){
     RecursiveTriggerHandler.isFirstTime=true;
    LotStopDeleteCntrl.skippartfortestclass = true;
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
         accountObj.Marketing_Suppression__c = 'Suppress Cold Only (Recommended)';
         update accountObj;
        
//        Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
        Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
     
        contactObj.email = 'abab@xyz.com';
       update contactObj;
     
//        Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        LotStopDeleteCntrl.TEST();
        
        RecursiveTriggerHandler.isFirstTime=true;
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
//       Opportunity oppObj1 = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );        
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, null, MasterItemObj.Id, null,contactObj.Id );
        
        RecursiveTriggerHandler.isFirstTime = true;
        Lot__c lotObj2 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
     
      RecursiveTriggerHandler.isFirstTime = true;
      Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj2.id,catConfigObj.id );
      list<asset__c> astlist = new list<asset__c>();
        astlist.add(assetObj);
       
        
        
        system.debug('Record type from test class');
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        RecursiveTriggerHandler.isFirstTime = true;
        
  /*      Lot__c brokkeredLot = 
            TestDataFactory_New.CreateLot(
                true
                , 'Brokered'
                , accountObj, contactObj.Id
                , null, accountAddress.Id, true); 
*/
   

    
        
        
   

        test.starttest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.stoptest();
     
    account_last_created_record.integer_test();
}
}