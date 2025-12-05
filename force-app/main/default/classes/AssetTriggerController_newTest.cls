@isTest
public class AssetTriggerController_newTest {
    
    //public static void CountAssetOnLot(List<Asset__c> AssetlistOld)
    //Public static void AvoiddeletionofLot(List<Asset__c> Assetlist)
    //Public static void GenerateSKUAsset(list<Asset__c> AssetNewList)
    //public static void CheckMasteritemSKU(list<Asset__c>AssetList )
    //public static void insertMasterItemSku(Asset__c Asset)
    //public static void handleMasterSkuItems(List<Asset__c> assetList, Map<Id, Asset__c> oldMap)
    //public static void updateLotStatus(List<Asset__c> assetList, Map<Id, Asset__c> oldMap)
    //Public static void assetSOPendingPackaging(List<Asset__c> AssetsOld)
    //Public static void assetSOTotalSoldValue(List<Asset__c> AssetsOld)
    //public static void SONoUpdate(List<Asset__c> assetList,Map<Id, Asset__c> oldMap)
    @istest static void CountAssetOnLot(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Cat_Subcat_Config__c configObj=TestDataFactory.createcategory(true);
        List<Asset__c> assetsList = new List<Asset__c>();
        Test.startTest();
        RecursiveTriggerHandler.isFirstTime = true;
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='DELL'; 
        insert mnf;
        Asset__c asset = TestDataFactory.CreateAsset(True);
        
       
        system.debug('asset------>'+asset);

        RecursiveTriggerHandler.isFirstTime = true;
        Asset__c assetHDD = TestDataFactory.CreateAssetHardDrive(true,'Recycle', false,configObj.id);

        /*asset.Next_Step__c = 'Resale';
        asset.Condition__C='Used';
        asset.Caddy__c = TRUE;
        asset.Service_Applied__c = TRUE;
        asset.Manufacturer__c = 'Dell';
        asset.Handset__c = True;
        asset.Stand__c = True;*/
        assetHDD.Asset_Stage__c = 'Resale';
        RecursiveTriggerHandler.isFirstTime = true;
        update assetHDD;
        
        RecursiveTriggerHandler.isFirstTime = true;
		Asset__c assetHDDparent = TestDataFactory.CreateAssetHardDrivewWithParent(true,'Testing And Data Destruction', 
                                                                                  false, 
                                                                                  assetHDD.Id,
                                                                                  configObj.id);
		
       system.debug('asset.Id'+asset.Id);
		list<Asset_Data_Destruction__c> dd=[select id from Asset_Data_Destruction__c where Asset__c=:asset.Id];
        delete dd;
        assetHDDparent.Asset_Stage__c = 'Recycle';
        RecursiveTriggerHandler.isFirstTime = true;
      //  update assetHDDparent;
        
        assetHDDparent.Asset_Stage__c = 'Testing And Data Destruction';
        RecursiveTriggerHandler.isFirstTime = true;
      //  update assetHDDparent;
       
       

        system.debug('assetHDDparent'+assetHDDparent);
        system.debug('asset.Id'+asset.Id);
        system.debug('configObj'+configObj);
        
        //asset.Next_Step__c = 'Recycle';
        asset.Asset_Stage__c = 'Recycle';
        asset.Condition__C='Used';
        asset.Caddy__c = TRUE;
        asset.Service_Applied__c = TRUE;
        asset.Manufacturers__c = mnf.id;
        asset.Handset__c = True;
        asset.Stand__c = True;
        RecursiveTriggerHandler.isFirstTime = true;
       // update asset;


        asset.Asset_Stage__c = 'Testing And Data Destruction';
        RecursiveTriggerHandler.isFirstTime = true;
       // update asset;

        asset.Asset_Stage__c = 'Resale';
        RecursiveTriggerHandler.isFirstTime = true;
       // update asset;

        asset.Asset_Stage__c = 'Recycle';
        RecursiveTriggerHandler.isFirstTime = true;
       // update asset;
        
        assetHDD.Asset_Stage__c = 'Testing And Data Destruction';
        RecursiveTriggerHandler.isFirstTime = true;
      //  update assetHDD;

        assetHDD.Asset_Stage__c = 'Recycle';
        RecursiveTriggerHandler.isFirstTime = true;
        update assetHDD;

        assetHDD.Asset_Stage__c = 'Testing And Data Destruction';
        RecursiveTriggerHandler.isFirstTime = true;
       // update assetHDD;
        
        assetHDD.Next_Step__c = 'Resale';
        assetHDD.Condition__C='Used';
        assetHDD.R2_Status__c='Tested for Full Functions/R2 Ready for Reuse';
        RecursiveTriggerHandler.isFirstTime = true;
       // update assetHDD;
		
		
        
       
        AssetTriggerController.decimalToBinary(1);
        AssetTriggerController.base64ToBits('sdsdf');
        
        Test.stopTest();
    }
}