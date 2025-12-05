@istest
public class create_opp_quote_ser_cntrl_test {
    @istest
    public static void test_method(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        list<Services__c> services =new list<Services__c>();
        Services__c ser1 =new Services__c();
        ser1.Name='Buyout Price1';
        Ser1.Description__c='test';
        ser1.Default__c =true;
        services.add(ser1);
        insert services;
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        create_opp_quote_ser_cntrl.craete_new_service(oppObj.id,services[0].id,'test',1,1,'test');
        create_opp_quote_ser_cntrl.get_services();
        create_opp_quote_ser_cntrl.get_description(services[0].id);
    }
}