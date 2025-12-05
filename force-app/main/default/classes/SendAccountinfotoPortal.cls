public class SendAccountinfotoPortal {
    
    @future(callout=true)    
    public static void SendAccountinfotoPortal(String Id, String OwnerId, String Name){
        system.debug('Test--');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
   //     string url = 'https://qaportal.availrecovery.com/get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId;
        // string url = 'https://portal.keenagile.in/get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId; 
        string url = label.portal_Url+'get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId; 
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(Endpointurl);
        request.setMethod('GET');       
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        
    }
    @future(callout=true)
    public static void SendContactinfotoPortal(String Id, String OwnerId, String Name, String AccountId){
        
        List<Account> AcntObj = [Select Id, Name from Account where Id =: AccountId and  CustomerPortalAccess__c = True];
        if(AcntObj.size()>0){        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
            
        // string url = 'https://portal.keenagile.in/get_contacts_fromsfdc?Name='+Name+'&ContcatId='+Id+'&AccountId='+AccountId+'&OwnerId='+OwnerId;
        string url = label.portal_Url+'get_contacts_fromsfdc?Name='+Name+'&ContcatId='+Id+'&AccountId='+AccountId+'&OwnerId='+OwnerId;
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(Endpointurl);
        request.setMethod('GET');       
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        }
    }
      @future(callout=true)    
    public static void SendAccountinfotoPortal_new_portal(String Id, String OwnerId, String Name){
        system.debug('Test--');
        Http http = new Http();
        HttpRequest request = new HttpRequest();
   //     string url = 'https://qaportal.availrecovery.com/get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId;
        // string url = 'https://portal.keenagile.in/get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId; 
        string url = label.New_portal_url+'get_accounts_fromsfdc?Name='+Name+'&AccountId='+Id+'&OwnerId='+OwnerId; 
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(Endpointurl);
        request.setMethod('GET');       
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        
    }
    @future(callout=true)
    public static void SendContactinfotoPortal_new_portal(String Id, String OwnerId, String Name, String AccountId){
        
        List<Account> AcntObj = [Select Id, Name from Account where Id =: AccountId and  CustomerPortalAccess__c = True];
        if(AcntObj.size()>0){        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
            
        // string url = 'https://portal.keenagile.in/get_contacts_fromsfdc?Name='+Name+'&ContcatId='+Id+'&AccountId='+AccountId+'&OwnerId='+OwnerId;
        string url = label.New_portal_url+'get_contacts_fromsfdc?Name='+Name+'&ContcatId='+Id+'&AccountId='+AccountId+'&OwnerId='+OwnerId;
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(Endpointurl);
        request.setMethod('GET');       
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() != 201) {
            System.debug('The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        }
    }
    
   /* public static HttpResponse makeGetCallout() {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://portal.availrecovery.com/get_accounts_fromsfdc');
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept','application/json');
        HttpResponse response = http.send(request);
        system.debug('YY-'+response.getStatusCode());
        // If the request is successful, parse the JSON response.
        if (response.getStatusCode() == 200) {
            // Deserializes the JSON string into collections of primitive data types.
            Map<String, Object> results = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            // Cast the values in the 'animals' key as a list
            system.debug('results-'+results);
        }
        return response;
    }*/
}