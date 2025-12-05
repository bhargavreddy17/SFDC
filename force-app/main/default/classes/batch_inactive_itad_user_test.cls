@isTest
public class batch_inactive_itad_user_test {
    
    @isTest
    public static void test_method(){
        test.startTest();
        Database.executeBatch(new batch_inactive_itad_user(),200);
        Test.stopTest();
    }

}