/*
*********************************************************
Apex Class Name    : InactiveUserReassignBatchTest
Created Date       : May 10, 2025
@description       : This class used for Inactivate Users Account and Contact to Default User test Class.
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   10-05-2025	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
private class InactiveUserReassignBatchTest {
    @testSetup
    static void setupData() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        UserRole role = [SELECT Id FROM UserRole WHERE Name = 'System Admin' LIMIT 1];
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           UserRoleId = role.Id,
                           isactive=true);
        System.runAs(u1) {
            System.debug('Running User Role: ' + UserInfo.getUserRoleId());
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream','Upstream Account');
            Contact contactObj = TestDataFactory_New.createContact1(true, accountObj.Id);
        }
        
        u1.IsActive = false;
        update u1;
    }
    @isTest
    Public static void testBatchExecution(){
        Test.startTest();
        Database.executeBatch(new InactiveUserReassignBatch('Account'));
        Test.stopTest();
    }  
}