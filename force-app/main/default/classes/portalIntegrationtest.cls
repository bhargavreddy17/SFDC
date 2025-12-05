@isTest(SeeallData= false)
public class portalIntegrationtest {
  @isTest static void testCallout() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        TestDataFactory.CreateLocation(true);
      	Location__c lc=[Select id from Location__c limit 1];
        portalUpdateIntegration.sendDatatoPortal(lc.id,'insert');

    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {

    public HTTPResponse respond(HTTPRequest req) {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"example":"test"}');
        res.setStatusCode(200);
        return res;
    }
}
}