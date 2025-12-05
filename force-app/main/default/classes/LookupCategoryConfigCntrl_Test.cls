@Istest
public class LookupCategoryConfigCntrl_Test {
    
     @isTest static void LookupCategoryConfigCntrlTest (){
    
    List<String> morefields = new List<String>();
   // morefields.add('Invoice_Number__c');
     String objApiName = 'Location__c';
     Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
     Sales_Order__c salesOrderObj = TestDataFactory_New.CreateSalesOrder(true, accountObj.id );
  	
    
    LookupCategoryConfigCntrl.searchRecord(objApiName, 'Name', morefields, 'sdfsdf', 5, 'id' );
         
         
   
     }
}