/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 23, 2024
@description       : This class is used to Test the Opportunity Service Handler
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   23-12-2024	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
public class OpportunityServiceHandlerTest {
    @isTest
    static void testProcessOppService() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        

        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
       
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(false, accountObj.Id, contactObj.Id );

        // Step 3: Call the Method with Single Opportunity
        Test.startTest();
        OpportunityServiceHandler.processOppService(new List<Opportunity> { oppObj });
        Test.stopTest();       
    }
}