@istest
public class Opportunity_quote_content_trigger_test {
     @istest
    public static void test_method(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
         Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        list<Services__c> services =new list<Services__c>();
         Services__c ser1 =new Services__c();
         ser1.Name='Buyout Price';
         Ser1.Description__c='test';
         ser1.Default__c =true;
         services.add(ser1);
         
         Services__c ser2 =new Services__c();
         ser2.Name='Certificate of Disposal';
         Ser2.Description__c='test';
         ser2.Default__c =true;
         services.add(ser2);
         
         Services__c ser3 =new Services__c();
         ser3.Name='Asset Reporting';
         Ser3.Description__c='test';
         ser3.Default__c =true;
         services.add(ser3);
         
         Services__c ser4 =new Services__c();
         ser4.Name='Serialized Certificate of Data Destruction';
         Ser4.Description__c='test';
         ser4.Default__c =true;
         services.add(ser4);
         
         Services__c ser5 =new Services__c();
         ser5.Name='EasyShip';
         Ser5.Description__c='test';
         ser5.Default__c =true;
         services.add(ser5);
         
         Services__c ser6 =new Services__c();
         ser6.Name='Logistics (Freight Only)';
         Ser6.Description__c='test';
         ser6.Default__c =true;
         services.add(ser6);
         
         insert services;
         Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        Opportunity_Quote_Content__c opp_quot_obj = new Opportunity_Quote_Content__c();
        opp_quot_obj.Push_To_Portal__c = false;
        opp_quot_obj.opportunity__c = oppObj.id ;
         opp_quot_obj.Active__c = false;
        insert opp_quot_obj;
        opp_quot_obj.Push_To_Portal__c = true;
         opp_quot_obj.Active__c = true;
        update opp_quot_obj;
        Opportunity_Quote_Content__c opp_quot_obj1 = new Opportunity_Quote_Content__c();
        opp_quot_obj1.Push_To_Portal__c = true;
        opp_quot_obj1.opportunity__c = oppObj.id ;
        opp_quot_obj1.Active__c = true;
        insert opp_quot_obj1;
}
}