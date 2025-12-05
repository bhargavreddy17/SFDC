/* Created by : Emp 1100                            Created Date : 26/12/2019     Edited On : 30/01/2020
Covered by : LotAssetsSettlementController          Called by : LotAssetsSettlement 100%

*/
@istest
public class LotAssetsSettlementController_Test 
{
    public static Id lotid;
    public static testmethod void getAccountsTest()
    {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        List<Asset__c> assetsList = new List<Asset__c>();
        List<Id> lotId = new List<Id>();
        
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
        
        Lot_Service__c lotServices = TestDataFactory_New.CreateLotService(true,lotObj.Id);
        
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id );
        assetsList.add(assetObj);
        

        
        
        List <Lot__c> ls = new List<Lot__c>();
        ls.add(lotObj);
        LotAssetsSettlementController.getAccounts(lotObj.Id);
        LotAssetsSettlementController.getAssets(lotObj.Id);
        LotAssetsSettlementController.GetLotService(lotObj.Id);
        LotAssetsSettlementController.TotalNos(lotObj.Id);
        LotAssetsSettlementController.TotalSumofservices(lotObj.Id);
        LotAssetsSettlementController.calculatetotalLotservices(lotObj.Id);
        LotAssetsSettlementController.getMasterItems(lotObj.Id);
        //Test.stopTest();
        
        
        /*     Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream Customer';
        insert acc;
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Quantity__c=123;
      //lot.Unit_Price__c=123;
        lot.Priority__c = 'High';
        insert lot;
        
       
        integer a ;
        a = 123;
        
        Lot_Service__c lots=  new Lot_Service__c();
     //   lots.Name = 'DeanTest';
        lots.Value__c = a;
        lots.Quantity__c=34124;
        lots.Unit_Price__c=123;
        lots.Lot_Services__c = lot.Id;
        insert lots;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category__c = 'PC';
        mas.Manufacturer__c = 'HP';
        insert mas;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.Category__c = 'PC';
        ass.Serial_Number__c = '12345';
        ass.Asset_Stage__c = 'Audit';
        ass.Sub_Category__c = 'Desktop';
        insert ass;
*/
        
    }
}