@isTest
public class Account_child_consolidation_test {
@isTest
    public Static void account_child(){
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_child_consolidation.sum_revenue_and_gp(acc.Id);
    }
}