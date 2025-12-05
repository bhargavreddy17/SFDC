@isTest
public class create_sales_order_lwc_cntrl_test {
    @isTest
    public static void test_method_SO(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        create_sales_order_lwc_cntrl.get_account(contactObj.id);
    }

}