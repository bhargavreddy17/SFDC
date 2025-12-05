/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 28, 2024
@description       : This class used to Test the Lot Service Handler Class.
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   28-12-2024	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
private class LotServiceHandlerTest {
    @testSetup
    static void setupTestData() {
        // Set up the mock HTTP callout
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        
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
        asset_types__c ast_typ_obj = new asset_types__c();
        ast_typ_obj.Default__c = true;
        insert ast_typ_obj;
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id,catConfigObj.id );
        assetsList.add(assetObj);
        Test.stopTest();
		system.debug('assetList-->'+assetsList);    
    }
    
    @isTest
    static void testProcessAssets() {
        // Query test data
        List<Asset__c> assets = [SELECT Id, Lot_No__c, Category_Config__c FROM Asset__c LIMIT 2];
        
        // Start test execution
        Test.startTest();
        LotServiceHandler.processAssets(assets);
        Test.stopTest();
    }

    @isTest
    static void testUpdateLotServicesOnAssetDeletion() {
        // Query test data
        List<Asset__c> deletedAssets = [SELECT Id, Lot_No__c, Category_Config__c FROM Asset__c LIMIT 2];

        // Call the method under test
        Test.startTest();
        LotServiceHandler.updateLotServicesOnAssetDeletion(deletedAssets);
        Test.stopTest();
    }
}