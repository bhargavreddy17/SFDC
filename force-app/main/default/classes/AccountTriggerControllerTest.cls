@isTest (SeeAllData=False)
public class AccountTriggerControllerTest {
	 @isTest static void testaccount() {
         qouteIntegrationServiceClass.sentFromQouteIntegration=true;
         Account acc = new Account();
         acc.Name = 'TestDean';
         acc.Type = 'Upstream';
         acc.Phone= '8888899999';
         acc.WFHCode__c='';
         insert acc;
         
         AccountTriggerCOntroller.GenCode(5);
         
         Contact c= new Contact();
         c.AccountId=acc.Id;
         c.LastName='test';
         c.Customer_Portal_Access__c=true;
         insert c;
     }
}