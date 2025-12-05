@isTest
private class SendAccountinfotoPortalTest {
    @isTest static void testCallout() {
        // Set mock callout class 
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        if(Test.isRunningTest()){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
            
            Profile p = [select Id from profile where Name = 'System Administrator'];
              String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';        
               User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
            insert u1;
        
        acc.OwnerId = u1.Id;
        acc.CustomerPortalAccess__c = true;
        update acc;
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        con.Customer_Portal_Access__c = true;
        insert con;
         
        con.Customer_Portal_Access__c = false;
        update con;
        
        
        // Call method to test.
        // This causes a fake response to be sent
        // from the class that implements HttpCalloutMock. 
        
            SendAccountinfotoPortal res = new SendAccountinfotoPortal();
            SendAccountinfotoPortal.SendAccountinfotoPortal(acc.id, acc.OwnerId, acc.Name);
            
            SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, acc.OwnerId, con.Name, con.AccountId);
        }
        
        // Verify response received contains fake values
        /* String contentType = res.getHeader('Content-Type');
System.assert(contentType == 'application/json');
String actualValue = res.getBody();
String expectedValue = '{"example":"test"}';
System.assertEquals(actualValue, expectedValue);
System.assertEquals(200, res.getStatusCode());*/
    }
}