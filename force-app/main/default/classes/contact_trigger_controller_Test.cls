@isTest
public class contact_trigger_controller_Test {
    @isTest
    public static void test_method(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
      Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;
        accObj.CustomerPortalAccess__c = false;
        insert accobj;
        
        Contact conObj = new Contact();
        conObj.LastName = 'LastName';
        conObj.AccountId = accObj.Id;
        conObj.Customer_Portal_Access__c = true;
        conObj.Phone = '9654707795';
        insert conobj;
        
        accObj.CustomerPortalAccess__c = false;
        update accobj;
        
        conObj.Customer_Portal_Access__c = false;
        conobj.Outreach_Stage__c ='Replied';
        conObj.Last_Quickmail_Checkpoint__c = 'Avail (First Contact)';
        conObj.Phone = '965470779555';
        update conobj;
        
        conObj.Customer_Portal_Access__c = true;
        conObj.Outreach_stage__c ='Interested';
        conObj.Has_Open_Lot__c = true;
        conObj.Last_Quickmail_Checkpoint__c = 'Avail (Unresponsive)';
        conObj.Phone = '9654707';
        update conobj;
        
        
    }

}