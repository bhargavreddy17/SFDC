@istest
public class account_to_razor_cntrl_test {
 @istest
    public static void test(){
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        account_to_razor_cntrl.get_account_blank();
        account_to_razor_cntrl.test_method();
    }
}