@isTest
public class LotStopDeleteCntrl_Test {
    public static testMethod void StopDeletionLotTest(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        LotStopDeleteCntrl.skippartfortestclass = true;
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
        Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        LotStopDeleteCntrl.TEST();
      /*  Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        RecordType rtypes = [Select Name
                             , Id 
                             From RecordType 
                             where sObjectType='Lot__c' 
                             and isActive=true 
                             and Name = 'Brokered'];
        
       RecursiveTriggerHandler.isFirstTime = true;
        lotObj.isSettled__c = true;
       // Update lotObj;
        
        RecursiveTriggerHandler.isFirstTime = true;
        lotObj.Ship_Address__c = null;
        lotObj.Quantity__c = 2;
        lotObj.Lot_Status__c = 'Received';
        lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
        lotObj.isSettled__c = false;
        lotObj.Actual_Shipping_Charges__c = 5;
        
        RecursiveTriggerHandler.isFirstTime = true;
       // Update lotObj; 
        
        List<Asset__c> assetsList = new List<Asset__c>();
        
        
        lotList.add(lotObj);
        
        
        
        
        //LotStopDeleteCntrl.StopDeletionLot(lotList);
        
       // lotObj = TestDataFactory_New.CreateLot(true, 'In-house',
       //                                        accountObj, contactObj.Id, 
       //                                        location.Id, accountAddress.Id, true);
        
        List<Lot__c> lotList = new List<Lot__c>();
        lotList.add(lotObj);
        Lot__c lotObjNew = lotObj;
        lotObjNew.Quantity__c = 2;
        lotObjNew.Lot_Status__c = 'Received';
        lotObjNew.Actual_Shipping_Charges__c = 2;
        lotObjNew.Shipping_Vendor__c = accountObj.id;
        RecursiveTriggerHandler.isFirstTime = true;
        
       // update lotObjNew;
        
        
        List<Lot__c> lotListNew = new List<Lot__c>();
        lotListNew.add(lotObjNew); */
        
     /*   Lot__c lotObj1 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
        
        */
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        //system.debug('oppObj'+oppObj);
        //system.debug('oppObj.Id'+oppObj.Id);
        
      //  Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
      //      true, oppObj.Id, null, MasterItemObj.Id, null,contactObj1.Id );
        
        
       Lot__c lotObjWithOppo = TestDataFactory_New.CreateLotWithOpp(true, 'In-house',
                                                                     accountObj, contactObj.Id, 
                                                                     location.Id, accountAddress.Id, false, oppObj.Id);
        
        lotObjWithOppo.Quantity__c =2;
        lotObjWithOppo.Lot_Status__c = 'Received';
        system.debug('Updating quantity and status to received');
        RecursiveTriggerHandler.isFirstTime = true;
        
        update lotObjWithOppo;
       /*  
        lotObjWithOppo.Ship_Address__c = null;
        RecursiveTriggerHandler.isFirstTime = true;
        
        update lotObjWithOppo;
        
        lotObjWithOppo.Opportunity__c = oppObj.Id;
        RecursiveTriggerHandler.isFirstTime = true;
        
        update lotObjWithOppo;
        
        
        Lot__c lotObj2 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
        lotObj2.Actual_Shipping_Charges__c=90;
        lotObj2.Shipping_Vendor__c=accountObj.Id;
        lotObj2.Secondary_Shipping_Vendor__c=secondary_shipping_vendorObj.id;
        lotObj2.Secondary_Shipping_Vendor_Actual_Charges__c=20;
        lotObj2.isSettled__c = false;
        lotObj2.Service_Vendor__c=accountObj.Id;
        lotObj2.Additional_Service_Cost__c=30;
        lotObj2.Internal_Service_Cost__c=false;
        RecursiveTriggerHandler.isFirstTime = true;
        
        update lotObj2;
        
        try{
            system.debug('111111');
            lotObj2.Is_Placeholder__c=true;
            lotObj2.isSettled__c = true;
            lotObj2.Lot_Status__c ='Settled';
            lotObj2.Actual_Shipping_Charges__c=100;
            lotObj2.Settlement_Amount__c=20;
            lotObj2.Buyout_Offer__c=100;
            lotObj2.Settlement_Amount_Split__c = 10;
            //            RecursiveTriggerHandler.isFirstTime = true;
            
            RecursiveTriggerHandler.isFirstTime = true;
            
            update lotObj2;
        }catch(Exception e){
            
        }
        
        
        
        system.debug('Record type from test class');
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        RecursiveTriggerHandler.isFirstTime = true;
        
        Lot__c brokkeredLot = 
            TestDataFactory_New.CreateLot(
                true
                , 'Brokered'
                , accountObj, contactObj.Id
                , null, accountAddress.Id, true);
        
        brokkeredLot.Actual_Shipping_Charges__c=90;
        brokkeredLot.Shipping_Vendor__c=accountObj.Id;
        brokkeredLot.Buyout_Offer__c =80;
        brokkeredLot.Actual_Price_to_Downstream__c =80;
        system.debug('Recordtype 1111'+rt_map.get(brokkeredLot.recordTypeID).getName());
        RecursiveTriggerHandler.isFirstTime = true;
        
        update brokkeredLot;
        
        try{
            brokkeredLot.Lot_Status__c ='Settled';
            brokkeredLot.Actual_Shipping_Charges__c=100;
            RecursiveTriggerHandler.isFirstTime = true;
            
            update brokkeredLot;
        }catch(Exception e){
            
        }
        
        try{
            brokkeredLot.Lot_Status__c ='Settled';
            brokkeredLot.Buyout_Offer__c=100;
            RecursiveTriggerHandler.isFirstTime = true;
            
            update brokkeredLot;
        }catch(Exception e){
            
        }
        
        try{
            brokkeredLot.Lot_Status__c ='Settled';
            brokkeredLot.Actual_Price_to_Downstream__c=100;
            RecursiveTriggerHandler.isFirstTime = true;
            
            update brokkeredLot;
        }catch(Exception e){
            
        }
        
        RecursiveTriggerHandler.isFirstTime = true;
        
        Lot__c brokkeredLotWith_sec_ship = 
            TestDataFactory_New.CreateLot(
                true
                , 'Brokered'
                , accountObj
                , secondary_shipping_vendorObj
                , contactObj.Id
                , null, accountAddress.Id, true, 'pending');
        
        
        Lot__c lotObj_x = TestDataFactory_New.CreateLot(true, 'In-house'
                                                        ,accountObj, contactObj.Id
                                                        , location.Id, accountAddress.Id, true);
        lotObj_x.isSettled__c = true;
        RecursiveTriggerHandler.isFirstTime = true;
        
        Update lotObj_x;
        lotObj_x.Ship_Address__c = null;
        RecursiveTriggerHandler.isFirstTime = true;
        
        Update lotObj_x;
        
        List<Lot__c> lotListx= new List<Lot__c>();
        
       // lotList.add(lotObj);
        lotListx.add(lotObj_x);
        RecursiveTriggerHandler.isFirstTime = true;
        delete lotListx;
        
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.stoptest();
        
        //LotStopDeleteCntrl.AddLotPackageRecordsAfterinsert(lotListNew, lotList);
        //LotStopDeleteCntrl.AddLotPackageRecords(lotListNew);
    } */
    
    /*    public static testMethod void meth1(){
List<Lot__c> lotlistNew = new List<Lot__c>();
Lot__c  lt = testdatafactory.CreateLot(True);
lotlistNew.add(lt);
List<Lot__c> lotlistOld = new List<Lot__c>();
Lot__c  ltt = testdatafactory.CreateLot(True);
lotlistOld.add(ltt);
LotStopDeleteCntrl.AddLotPackageRecords(lotlistNew);
}*/
    
    /* @isTest
public static void  method1(){
List<Lot__c> lotlistold = new List<Lot__c>();
List<Lot__c> lotlistNew = new List<Lot__c>();

lot__c lott =testdatafactory.CreateLottreceovedstatus(true);
lotlistold.add(lott);
Account acc = new Account();
acc.Name = 'TestDean';
acc.Type = 'Upstream';
insert acc;
Contact con = new Contact();
con.LastName = 'Testing';
con.AccountId = acc.Id;
insert con;
Lot__c lot = new Lot__c();
lot.Account__c = acc.Id;
lot.Contact__c = con.Id;
lot.Quantity__c =2;
lot.Lot_Status__c = 'Pending';
lot.Pickup_Date__c = system.today();
lot.Priority__c = 'High';
insert lot;
lot.Received_Date__c=system.today();
lot.Lot_Status__c = 'Received';
update lot;
lotlistNew.add(lot);

LotStopDeleteCntrl.AddLotPackageRecordsAfterinsert(lotlistNew,lotlistold);

}*/
    
    
    
    }
    
    
}