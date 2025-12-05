@istest
public class WebhookReceiverTest{
    
    private static final String checkpointDescription = 'test description';
    
    public static testMethod void  testReply()
    {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        RestResponse res = new RestResponse();
        RestRequest req = setRequest('reply'); 
        
        
        RestContext.request = req;
        RestContext.response = res; 
        Test.startTest();
            WebhookReceiver.handlePost();
        Test.stopTest();  
        
        //System.assertEquals('Replied', [SELECT Outreach_Stage__c FROM Contact LIMIT 1].Outreach_Stage__c);
    }
    
    
    public static testMethod void  testInvalid(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        RestResponse res = new RestResponse();
        RestRequest req = new RestRequest(); 
        
        
        RestContext.request = req;
        RestContext.response = res; 
        Test.startTest();
            WebhookReceiver.handlePost();
        Test.stopTest();  
    }
    
    public static testMethod void noContact(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        RestResponse res = new RestResponse();
        RestRequest req = setInvalidRequest('reply'); 
        
        
        RestContext.request = req;
        RestContext.response = res; 
        Test.startTest();
            WebhookReceiver.handlePost();
        Test.stopTest();  
    }
    
    private static RestRequest setRequest(String event)
    {
        Contact testContact = new Contact(LastName = 'test');
        insert testContact;
    
        RestRequest req = new RestRequest();
        
        req.requestURI = '/services/apexrest/Webhook'; 
        req.httpMethod = 'Post';
        req.addHeader('Content-Type', 'application/json'); 
        
        req.addParameter('prospect.custom.salesforceid', testContact.Id);
        req.addParameter('event_name', event);
        req.addParameter('checkpoint.description', checkpointDescription);
        //req.addParameter('prospect.unsubscribed', 'false');
        
        return req;
    }
    
    private static RestRequest setInvalidRequest(String event)
    {
        Contact testContact = new Contact(LastName = 'test');
        insert testContact;
    
        RestRequest req = new RestRequest();
        
        req.requestURI = '/services/apexrest/Webhook'; 
        req.httpMethod = 'Post';
        req.addHeader('Content-Type', 'application/json'); 
        
        req.addParameter('prospect.custom.salesforceid', testContact.Id);
        delete testContact;
        req.addParameter('event_name', event);
        req.addParameter('checkpoint.description', checkpointDescription);
        //req.addParameter('prospect.unsubscribed', 'false');
        
        return req;
    }
}