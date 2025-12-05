@isTest
public class Task_Trigger_Controller_Test {
    @isTest
    public static void CreateTask(){
          Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Test.startTest();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Task taskObj = TestDataFactory_New.createTask(false, contactObj.Id);
        Insert taskObj;
 //       Task taskObj = New Task();
        Test.stopTest();
    }
    
    
    
}