@isTest
public class lwcLookupController_Test {
@istest
    public static void lookuptest(){
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;
        insert accObj;
        lwcLookupController.fetchRecords('Account','test','name','phone','name',5);
           lwcLookupController.fetchRecords('Account',accObj.id,'name','phone','Id',5);
  //       lwcLookupController.fetchRecords('Lot__c','test','name','Account_Name__c','Lot_Status__c',5);
    }
}