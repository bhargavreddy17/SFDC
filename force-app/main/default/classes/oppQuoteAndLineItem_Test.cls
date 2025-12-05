@istest
public class oppQuoteAndLineItem_Test {
 @isTest
    static void OppQuoteCalcTest(){
        
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;
            insert accObj;
        
         Contact conObj = new Contact();
        conObj.LastName = 'LastName';
        conObj.AccountId = accObj.id;
            insert conObj;
        
         Logistics_Cost_by_Location__c loc= new Logistics_Cost_by_Location__c(Name='US', Vendor__c=accObj.id, Country__c='US');
        insert loc;
        
        opportunity opp = New opportunity();
        opp.AccountId =accObj.id;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =conObj.id;
        opp.Recommended_Routing__c='In-House';
        opp.Primary_Product_Type__c='Mixed Lot';
       // opp.Pricebook2Id='01s2E000002cGMcQAM';
        opp.StageName='Downstream Quoted';
        opp.CloseDate =system.today();
        Opp.Name = 'OppoName';
        
        opp.Pickup_Location__c = loc.Id;
       
        insert opp;
Test.startTest();
oppQuoteAndLineItem.createQuote(opp.id);

        Test.stopTest();
    }
}