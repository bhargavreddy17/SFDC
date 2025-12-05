@istest
public class Opportunity_services_cntrl_test {
    @istest
    public static void test_method(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        opportunity opp_obj = [select id from opportunity limit 1];
        ApexPages.StandardController sc1 = new ApexPages.StandardController(oppObj);
        Test.setCurrentPage(Page.Itemized_Pricing);
        apexpages.currentpage().getparameters().put('opportunityIds',oppObj.Id);
        Opportunity_services_cntrl opp_ser=new Opportunity_services_cntrl(sc1);
        
        list<AggregateResult>Opp_service_aggr_list = opp_ser.Opp_service_aggr_list;
        list<Opportunity_Services__c>OppServiceList = [select id,Name,Total_Price__c,Unit_Price__c,Unit_Price_1__c,Quantity__c,description__c from Opportunity_Services__c where Opportunity__c=:oppObj.Id];
        list<Quote_Calculation__c>Quote_calculation_list = opp_ser.Quote_calculation_list; 
        list<Contact>list_contact = opp_ser.list_contact; 
        list<User>list_owner = opp_ser.list_owner;
        list<Opportunity>list_Opp = opp_ser.list_Opp;
        list<Account_Address__c>list_accnt_address = opp_ser.list_accnt_address;
        
        
    }
    
}