@istest
public class newReportTypecntrl_test {
@istest
    public static void test(){
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        newReportTypeCntrl.fetchacc();
        newReportTypeCntrl.testcheck();
        
    }
}