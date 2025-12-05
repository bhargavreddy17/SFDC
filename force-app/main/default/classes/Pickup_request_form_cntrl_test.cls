@istest
public class Pickup_request_form_cntrl_test {
    @isTest static void testCallout() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Profile p = [select Id from profile where Name = 'System Administrator'];
            String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';        
            User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                               EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                               LocaleSidKey='en_US', ProfileId = p.Id,
                               TimeZoneSidKey='America/Los_Angeles',
                               UserName=uniqueUserName0,
                               isactive=true);
            insert u1;            
             Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
          
            Pickup_request_form_cntrl.get_loggedin_user_details(oppObj.id);
            Pickup_request_form_cntrl.send_Info_portal(oppObj.id,accountObj.Id,contactObj.Id,u1.id,'test');
        
    }
}