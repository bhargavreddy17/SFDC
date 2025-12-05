@isTest (SeeAllData=False)
public class OpportunityCreationOnContacttest {
@isTest static void testOpp() {
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
       
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(false, accountObj.Id, contactObj.Id );
    
        OpportunityCreationOnContact.fetchContactDetails(contactObj.id);
        OpportunityCreationOnContact.uploadOpportunity(Json.serialize(oppObj));
    

     }
}