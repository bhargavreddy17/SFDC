@isTest
public class Contact_trigger_controller_switch_test {
    @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName  = 'standarduser'  + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName2 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName,
                           isactive=true);
        User u3 = new User(Alias = 'standt', Email='standarduser1@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing1', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName1,
                           isactive=true);
        User u4 = new User(Alias = 'standt', Email='standarduser2@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing2', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName2,
                           isactive=true);
        String uniqueUserName3 = 'standarduser3' + DateTime.now().getTime() + '@testorg.com';
        User u5 = new User(Alias = 'standt', Email='standarduser3@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing2', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
        String uniqueUserName4 = 'standarduser4' + DateTime.now().getTime() + '@testorg.com';
        User u6 = new User(Alias = 'standt', Email='standarduser4@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing4', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName4,
                           isactive=true);
        System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
            Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
            
        }
        
        System.runAs(u2) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            Contact contactObj1 =[select id from Contact where lastname ='LastName1' limit 1];
            
            
        }
        
    }
    
    @isTest
    public static void phone_format_test() {
        test.startTest();
        contact contactObj=[select id from contact limit 1];
        contactObj.Phone = '965470779512';
        update contactObj;
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        contactObj.Phone = '965470';
        update contactObj;
        test.stopTest();
        
    }
    
    @isTest
    public static void Interested_Date_Time_AND_Replied_Date_Time_test(){
        test.startTest();
        contact contactObj=[select id from contact limit 1];
        contactObj.Outreach_Stage__c = 'Interested';
        update contactObj;
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        contactObj.Outreach_Stage__c = 'Replied';
        update contactObj; 
        test.stopTest();
    }
    
    @isTest
    public static void update_outreach_stage_test(){
        test.startTest();
        contact contactObj=[select id from contact limit 1];
        contactObj.Has_Open_Lot__c = true;
        contactObj.Outreach_Stage__c = 'Replied';
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        update contactObj;
        test.stopTest();
    }
    
    @isTest
    public static void update_Completed_Marketing_Segment_test(){
        test.startTest();
        contact contactObj=[select id from contact limit 1];
        contactObj.Last_Quickmail_Checkpoint__c = 'Avail (First Contact)';
        update contactobj;
         contactObj.Last_Quickmail_Checkpoint__c = 'Avail (Unresponsive)';
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        update contactObj;
        test.stopTest();
    }
    
    @isTest
    public static void Customer_to_Account_Portal_Access_update_test(){
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        contact contactObj=[select id,Customer_Portal_Access__c from contact where lastname ='LastName1' limit 1];
        system.debug('contactObj '+contactObj);
        contactObj.Customer_Portal_Access__c = true;
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        update contactObj;
        test.stopTest();
        
    }
    
    @isTest
    public static void title_update_date_test(){
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        contact contactObj=[select id,Customer_Portal_Access__c from contact limit 1];
        contactObj.Title = 'abcdefg';
        RecursiveTriggerHandler.set_of_new_contact_before_update.clear();
        update contactObj;
        
    }
    
}