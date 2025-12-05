@istest
public class Quote_calc_details_controller_test {
    @istest
    public static void test_method(){
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,acc.Id,'Shipping');
        
        Contact conObj = new Contact();
        conObj.LastName = 'test_contact1';
        conObj.AccountId = acc.Id;
        insert conobj;
        
        Contact conObj1 = new Contact();
        conObj1.LastName = 'test_contact2';
        conObj1.AccountId = acc.Id;
        insert conobj1;
        
        Opportunity opp     = new Opportunity();
        opp.Name        = 'test opp';
        opp.CloseDate   = system.today()+1;
        opp.StageName   = 'New';
        opp.AccountId   = acc.Id;
        opp.Primary_Contact__c = conobj.id;
        insert opp;
        
        Quote_calc_details_controller.get_distinct_count(opp.id);
        
    }

}