/*
*********************************************************
Apex Class Name    : CSVGeneratorTest
Created Date       : June 03, 2025
@description       : This Test class used for CSVGenerator of Account "Core and Main"
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   03-06-2025	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
public class CSVGeneratorTest {
    
    @testSetup
    static void setup() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        
        // Create standard user
        User u1 = new User(
            Alias = 'standt', 
            Email = 'standarduser0@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing0', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = [SELECT Id FROM Profile WHERE Name='Standard User'].Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser0' + DateTime.now().getTime() + '@testorg.com',
            isactive = true
        );
        
        System.runAs(u1) { 
            // Create core data objects
            Account accountObj = TestDataFactory_New.createAccount(true, 'Core and Main');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true, accountObj.Id, 'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            Cat_Subcat_Config__c catConfigObj = TestDataFactory_New.CreateCatConfig(true); 
            Master_Item__c masterItemObj = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id);
            
            insert new asset_types__c(Default__c = true);
            
            // Create lots with settled status in batch date range
            Date settledDate = Date.today().addDays(-2); // Within 7-day range
            List<Lot__c> allLots = new List<Lot__c>();
            Test.startTest();
            // Create 4 lots (3 from loop + 1 main lot)
            for(Integer i = 0; i < 4; i++) {
                Lot__c lot = TestDataFactory_New.CreateLot(false, 'In-house', accountObj, contactObj.Id, null, accountAddress.Id, true);
                lot.Lot_Status__c = 'Settled';
                lot.Settled_Datee__c = settledDate;
                lot.PO_No__c = (i == 0) ? 'PO-MAIN-001' : 'PO-TEST-001';
                lot.Shipping_Reference__c = (i == 0) ? 'SHIP-MAIN' : 'SHIP-REF-' + i;
                allLots.add(lot);
            }
            insert allLots;
            Test.stopTest();
            // Create asset and DDS for the first lot
            Asset__c asset = TestDataFactory_New.CreateAsset(true, masterItemObj.Id, allLots[0].Id, catConfigObj.Id);
            
            Asset_Data_Destruction__c dds = new Asset_Data_Destruction__c(
                Asset__c = asset.id,
                Erasure_Status__c = 'Success',
                HDDSerialNo__c = asset.Serial_Number__c,
                Erasure_Date__c = System.now(),
                Erasure_Method__c = 'NIST 800-88 Clear',
                Lot_No__c = asset.Lot_No__c,
                Erasure_Source__c = 'Securaze PXE',
                Tested_By__c = u1.Id
            );
            insert dds;
        }        
    }
    
    @isTest
    static void testAssetBatch() {
        Test.startTest();
        List<Lot__c> batchLots = [SELECT Id, Name, PO_No__c, Shipping_Reference__c, Settled_Datee__c, Lot_Status__c 
                                  FROM Lot__c 
                                  WHERE Lot_Status__c = 'Settled'
                                  AND Settled_Datee__c >= :Date.today().addDays(-7)
                                  AND Settled_Datee__c <= :Date.today().addDays(-1)];
        
        
        CSVGenerator batch = new CSVGenerator();
        batch.execute(null, batchLots);
        batch.execute((SchedulableContext)null);        
        Test.stopTest();
    }
    @isTest
    static void assetProcessing() {
        
        // Check which lots have assets
        List<Lot__c> lotsWithAssets = [SELECT Id, Name, PO_No__c, Shipping_Reference__c 
                                       FROM Lot__c 
                                       WHERE Id IN (SELECT Lot_No__c FROM Asset__c WHERE Lot_No__c != null)];
        
        Test.startTest();
        CSVGenerator batch = new CSVGenerator();
        batch.execute(null, lotsWithAssets);
        Test.stopTest();
    }
}