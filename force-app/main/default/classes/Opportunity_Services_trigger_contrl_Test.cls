@isTest
public class Opportunity_Services_trigger_contrl_Test {
    
    @testSetup 
    static void testSetupData() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        
        // Create Test Data
        Account accountObj = TestDataFactory_New.createAccount(true, 'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );        
        
        // Insert Opportunity Services
        Opportunity_Services__c oppService = new Opportunity_Services__c(
            Opportunity__c = oppObj.Id,
            Unit_Price__c = 100,
            Quantity__c = 2
        );
        insert oppService;
    }

    @isTest
    static void gen_service() {
        // Fetch the inserted Opportunity Service record
        List<Opportunity_Services__c> oppServiceList = [
            SELECT Id, Unit_Price__c, Quantity__c
            FROM Opportunity_Services__c
        ];


        // Store the old values in a map (simulate Trigger.oldMap)
        Map<Id, Opportunity_Services__c> opportunity_oldmap = new Map<Id, Opportunity_Services__c>();
        for (Opportunity_Services__c record : oppServiceList) {
            opportunity_oldmap.put(record.Id, record.clone(false, true, false, false));
        }

        // Modify records to trigger 'before update'
        for (Opportunity_Services__c record : oppServiceList) {
            record.Quantity__c = 20;
            record.Unit_Price__c = 150;
        }

        // Perform update, which should trigger beforeUpdate method
        Test.startTest();
        update oppServiceList;  // This ensures the trigger runs
        Test.stopTest();
    }
}