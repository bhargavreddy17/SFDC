@istest
public class Case_trigger_cntrl_test {
    @istest
    public static void testmethod1(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;
        insert accObj;
        Contact conObj = new Contact();
        conObj.LastName = 'LastName';
        conObj.AccountId = accObj.id;
        conObj.Email ='sandeepsingh@keenagile.com';
        insert conObj; 
        Contact conObj1 = new Contact();
        conObj1.LastName = 'LastName1';
        conObj1.AccountId = accObj.id;
        conObj1.Email ='bhagirathsingh@keenagile.com';
        insert conObj1; 
        Case case_obj =new Case();
        Case_obj.Subject ='Testing High';
        Case_obj.Priority ='High';
        Case_obj.SuppliedEmail ='testing@gamil.com';
        insert Case_obj;
        Case case_obj1 =new Case();
        Case_obj1.Subject ='Testing Medium';
        Case_obj1.Priority ='Medium';
        Case_obj1.Type='Salesforce Bug';
        Case_obj1.ContactId=conObj.id;
        Case_obj1.SuppliedEmail ='testing@gamil.com';
        insert Case_obj1;
        Case case_obj2 =new Case();
        Case_obj2.Subject ='Testing Low';
        Case_obj2.Priority ='Low';
        Case_obj2.Type='Portal Bug';
        Case_obj2.ContactId=conObj1.id;
        Case_obj2.SuppliedEmail ='testing@gamil.com';
        insert Case_obj2;
        
        Case_obj2.Type='Salesforce Bug';
        update Case_obj2;
        
         Case_obj2.Type='Portal Bug';
        update Case_obj2;
        CaseComment_cntrl.create_comment(Case_obj2.id,'testing',true);
          CaseComment_cntrl.create_comment(Case_obj2.id,'testing',false);
        Database.executeBatch(new Batch_for_Case_feed(),200);
    }
}