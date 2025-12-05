@isTest(SeeAllData=False)
public class qouteIntegrationServiceClassTest {

    @testSetup static void testSetupData() {
        Account acc=new Account(name='testAccount', Shipping_Vendor__c=true);
        insert acc;
        
        Contact c= new Contact(lastName='testContact',AccountId=acc.Id,Email='test@test.com');
        insert c;
        
        Logistics_Cost_by_Location__c lc = new Logistics_Cost_by_Location__c(Vendor__c=acc.Id,Country__c= 'India');
        insert lc;
        
        Opportunity opp= new Opportunity(AccountId=acc.Id,Name='Test Opp', Primary_Contact__c= c.id,Pickup_Location__c= lc.Id,StageName='Proposal',CloseDate=System.today(),Customer_Expectation__c='Cost Neutral');
        insert opp;
        
        Quote q= new Quote(OpportunityId= opp.Id,ContactId= c.Id,Name='testQuote');
        insert q;
        
        
        QuoteDocument qd= new QuoteDocument();
        qd.QuoteId = q.Id;
        qd.Document =Blob.valueOf('Unit Test Attachment Body');
        
        insert qd;
        
    }
    
    public static testMethod void qoutemethod(){
        Quote q=[Select id from Quote limit 1];
        q.Push_To_Portal__c=true;
        q.Type__c='Brokered';
        update q;
    }
    
    public static testMethod void documentMethod(){
        Quote q=[Select id from Quote limit 1];
        q.Push_To_Portal__c=true;
        q.Type__c='Brokered';
        update q;
        
        QuoteDocument qd= new QuoteDocument();
        qd.QuoteId = q.Id;
        qd.Document =Blob.valueOf('Unit Test Attachment Body');
        
        insert qd;
        
    }
    
}