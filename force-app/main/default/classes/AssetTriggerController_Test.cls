@isTest
public class AssetTriggerController_Test {
    @istest 
    public static void CountAssetOnLotTest(){
        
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
        Test.startTest(); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id,catConfigObj.id );
        assetsList.add(assetObj);
        
        Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true, accountObj.Id);
        system.debug('SOObj-->'+SOObj);
        assetObj.Sales_Order_Number__c = SOObj.Id;
        
        RecursiveTriggerHandler.isFirstTime = true;
        Update assetObj;
        //Asset__C assetObjdel = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id );
       // delete assetObjdel;
        
        //Asset__C assetObjSaleResale = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id );
        assetObj.Sales_Order_Number__c = SOObj.Id;
        RecursiveTriggerHandler.isFirstTime = true;
        Update assetObj;

        RecursiveTriggerHandler.isFirstTime = true;
       // assetObj.Sales_Order_Number__c = null;
       // Update assetObj;
        
   		AssetTriggerController.base64ToBits('validFor');     
        AssetTriggerController.decimalToBinary(1);
       
        lotId.add(assetObj.Lot_No__c);
        
        
      //  AssetTriggerController assetcntrl = new AssetTriggerController();
       // AssetTriggerController.CntAssetOnLot(lotId);
        // AssetTriggerController.AvoiddeletionofLot(assetsList);
       
    }
    
    
    
    
    
}