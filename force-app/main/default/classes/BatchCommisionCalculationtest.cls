@isTest(SeeAllData=False)
public class BatchCommisionCalculationtest {
    @testSetup static void testSetupData() {
         Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        UserRole r = new UserRole(DeveloperName = 'MyCustomRole', Name = 'My Role');
        insert r;
        
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            UserRoleId = r.Id,
            IsSalesRep__c=true
        );
        insert u;
        system.runAs(u){
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            contactobj.email='test@keenagile.com';
            update contactobj;
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        lotObj.isSettled__c = true;
     //   Update lotObj;
        lotObj.Ship_Address__c = null;
     //   Update lotObj;
        
        List<Asset__c> assetsList = new List<Asset__c>();
        
      //  List<Lot__c> lotList = new List<Lot__c>();
      //  lotList.add(lotObj);
      //  delete lotList;
        //LotStopDeleteCntrl.StopDeletionLot(lotList);
        
    //    lotObj = TestDataFactory_New.CreateLot(true, 'In-house',
    //                                           accountObj, contactObj.Id, 
    //                                           location.Id, accountAddress.Id, true);
        
        //List<Lot__c> lotList = new List<Lot__c>();
      //  lotList.add(lotObj);
        Lot__c lotObjNew = lotObj;
        lotObjNew.Quantity__c = 2;
        lotObjNew.Lot_Status__c = 'Received';
      //  update lotObjNew;
        
        List<Lot__c> lotListNew = new List<Lot__c>();
        lotListNew.add(lotObjNew);
        
     //   Lot__c lotObj1 = 
     //       TestDataFactory_New.CreateLot(true, 'In-house'
     //                                     , accountObj, contactObj.Id
     //                                     , null, accountAddress.Id, true);
        
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        //system.debug('oppObj'+oppObj);
        //system.debug('oppObj.Id'+oppObj.Id);
        
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, null, MasterItemObj.Id, null,null );
        
   //     Lot__c lotObjWithOppo = TestDataFactory_New.CreateLotWithOpp(true, 'In-house',
   //                                                                  accountObj, contactObj.Id, 
   //                                                                  location.Id, accountAddress.Id, false, oppObj.Id);
    //    lotObjWithOppo.Sales_Rep__c=u.Id;
    //    lotObjWithOppo.Quantity__c =2;
    //    lotObjWithOppo.Lot_Status__c = 'Received';
        system.debug('Updating quantity and status to received');
     //   update lotObjWithOppo;
        
     //   lotObjWithOppo.Ship_Address__c = null;
      //  update lotObjWithOppo;
        
    //    lotObjWithOppo.Opportunity__c = oppObj.Id;
      //  update lotObjWithOppo;
        
        
        Lot__c lotObj2 = 
            TestDataFactory_New.CreateLot(true, 'Brokered'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
        lotObj2.Actual_Shipping_Charges__c=90;
        lotObj2.Shipping_Vendor__c=accountObj.Id;
        lotObj2.Sales_Rep__c=UserInfo.getUserId();
        lotObj2.Settled_Datee__c = system.today();
        lotObj2.Internal_Service_Cost__c = true;
            lotObj2.Posted_Date__c=system.today();
        update lotObj2;
        
        
        lotObj2.isSettled__c =true;
        lotObj2.Actual_Shipping_Charges__c=100;
      //  update lotObj2;
        Lot_Financial__c LF =New Lot_Financial__c   ();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lotObj2.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = lotObj2.Id;
       
        
        insert LF;
         Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =lotObj2.New_Settlement_Amount__c;
        Insert LFI;
        
        CommissionSalesRep__c cr = new CommissionSalesRep__c ();
        cr.Commision_Month__c= Date.Today();
        cr.Associated_User__c= UserInfo.getUserId();
        insert cr;
        }        
        
    }
    
     public static testMethod void batchmethod(){
            Database.executeBatch(new BatchCreateCommision(), 10);
            Database.executeBatch(new BatchCommisionCalculation(),10);
            
            CommissionSalesRep__c cr=[Select id,CommisionPaid__c  from CommissionSalesRep__c limit 1];
            cr.CommisionPaid__c  =true;
            update cr;
    }
    
    public static testMethod void methodaura(){
            Id userId=[Select id from User Limit 1].id;
            commisionCalculationService.updateCommisiononCurrent(userId);
    }
}