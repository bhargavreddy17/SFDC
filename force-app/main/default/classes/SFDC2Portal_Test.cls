@istest
public class SFDC2Portal_Test{
    @istest
    public static void  testschedule() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        List<Asset__c> assetsList = new List<Asset__c>();
        List<Id> lotId = new List<Id>();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        contactobj.Email='test@abc.com';
        update contactObj;
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
         
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id,catConfigObj.id );
        Third_Party_COD__c tpc = new Third_Party_COD__c();
        tpc.name='tpc1';
        tpc.Lot_No__c =lotObj.id;
        insert tpc;
        
        Lot_Service__c lsc = new Lot_Service__c();
        lsc.Lot_Services__c = lotObj.id;
        lsc.Quantity__c = 11;
        lsc.Service_Type__c = 'Disposal Fee';
        lsc.Unit_Price__c = 20;
       	insert lsc;
        
        list<id> list_id =new list<id>();
        
            list_id.add(accountObj.id);
        
        Test.StartTest();
        SFDC2Portal_entity_count.Account_Entity(list_id);
      /*  SFDC2Portal_entity_count_Schedulable sh1 = new SFDC2Portal_entity_count_Schedulable();      
        String sch = '0 0 23 * * ?';
        system.schedule('Test check', sch, sh1);*/
        Test.stopTest();
        
    }
}