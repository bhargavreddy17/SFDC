@istest
public class accountaddresstriggertest 
{
	 public testmethod static void testmethod1()
     {
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
         Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
         update accountAddress;
         delete accountAddress;
     }    
}