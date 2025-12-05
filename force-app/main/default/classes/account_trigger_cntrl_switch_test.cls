@isTest
public class account_trigger_cntrl_switch_test {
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
    }
    @isTest
    public static void phone_format_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.phone='1234567899';
        accountObj.WFHCode__c='';
        update accountObj;
        accountObj.phone='123456789';
        update accountObj;
        test.stopTest();
    }
    @isTest
    public static void phone_format_test1() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.phone='123456789';
        accountObj.WFHCode__c=null;
        update accountObj;
        test.stopTest();
    }
    @isTest
    public static void phone_format_test2() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.phone='12345678911';
        accountObj.WFHCode__c=null;
        update accountObj;
        test.stopTest();
    }
    @isTest
    public static void update_portal_for_account_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = 'Upstream';
        accObj.CustomerPortalAccess__c= true;
        insert accObj;
        test.stopTest();
    }
    @isTest
    public static void updateGenerateWFHCode_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.CustomerPortalAccess__c=true;
        update accountObj;
        test.stopTest();
    }
    @isTest
    public static void supression_date_update_update_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        contact con_obj = [Select id,name from contact limit 1];
        accountObj.Marketing_Suppression__c='Suppress Cold and Warm';
        accountObj.Primary_Contact__c = con_obj.id;
        accountObj.BillingCity = 'Rohini';
        accountObj.BillingStreet = 'abc';
        accountObj.BillingCountry = 'United States';
        accountObj.BillingState = 'Arizona';
        accountObj.BillingPostalCode = '009988';
        accountObj.ShippingCountry = 'United States';
        accountObj.Shippingstreet = 'Arizona';
        accountObj.ShippingCity = 'Arizona';
        accountObj.Shippingstate = 'Arizona';
        accountObj.ShippingPostalCode = '008899';
        
        update accountObj;
        test.stopTest();
    }
    @isTest
    public static void update_Razor_for_account_test(){
        
    }
}