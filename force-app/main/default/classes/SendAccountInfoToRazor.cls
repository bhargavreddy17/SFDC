public class SendAccountInfoToRazor {
@future(callout=true)    
    public static void SendAccountInfoToRazor(id Id,string Account_detail){
        system.debug('Test--');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = label.razorEndpointAccount;
        system.debug(url);
        String Endpointurl = url.replace(' ', '%20');
        system.debug(Endpointurl);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+label.razor_bearer_token);
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(120000);
        request.setMethod('POST');
        request.setBody(Account_detail);
        system.debug(Account_detail);
       HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            Account acc = new account();
            acc.id =id;
            acc.Sent_to_Razor__c =true;
            update acc;
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        
    }
   
}