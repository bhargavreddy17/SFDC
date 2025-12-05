@isTest(SeeallData= false)
public class acccountaddresstriggertest {

	 @isTest static void testaddress() {
         Account acc = new Account();
         acc.Name = 'TestDean'; 
         acc.Type = 'Upstream'; 
         insert acc;
         
         Account_Address__c  accadd = new Account_Address__c  ();
         accadd.Name = 'Testing';
         accadd.Account__c = acc.id;
         accadd.Type__c = 'Pickup';
         insert accadd;
         
         update accadd;
         
         delete accadd;

     }
}