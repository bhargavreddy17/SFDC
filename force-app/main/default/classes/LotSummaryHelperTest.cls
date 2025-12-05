/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 19, 2024
@description       : This class is used to Test the Lot Summary Helper
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   19-12-2024	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
public class LotSummaryHelperTest {

    @isTest
    static void testGetLotSummary() {
        // 1. Create test data
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        
        // List to hold assets for assertions later
        List<Asset__c> assetList = new List<Asset__c>();

        // Create test Account and related records
        Account accountObj = TestDataFactory_New.createAccount(true, 'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true, accountObj.Id, 'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);

        // Create test Location
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse', true);
        insert location;

        // Create test Lot
        Lot__c lotObj = TestDataFactory_New.CreateLot(
            true, 
            'In-house', 
            accountObj, 
            contactObj.Id, 
            location.Id, 
            accountAddress.Id, 
            true
        );
        
        // Create Lot_Service__c records
        Lot_Service__c lotService1 = new Lot_Service__c(
            Lot_Services__c = lotObj.Id,
            Service_Type__c = 'Reporting',
            Description__c = 'HDD, Tape Media',
            Quantity__c = 10,
            Unit_Price__c = 5
        );
        Lot_Service__c lotService2 = new Lot_Service__c(
            Lot_Services__c = lotObj.Id,
            Service_Type__c = 'Reporting',
            Description__c = 'Printer',
            Quantity__c = 15,
            Unit_Price__c = 8
        );
        Lot_Service__c lotService3 = new Lot_Service__c(
            Lot_Services__c = lotObj.Id,
            Service_Type__c = 'Reporting',
            Description__c = 'Office Phone',
            Quantity__c = 5,
            Unit_Price__c = 5
        );
        insert new List<Lot_Service__c>{ lotService1, lotService2, lotService3 };

        // 2. Call the method to test
        Test.startTest();
        List<LotSummaryHelper.ReportingCategorySummary> result = LotSummaryHelper.getLotSummary(lotObj.Id);
        Test.stopTest();
    }
}