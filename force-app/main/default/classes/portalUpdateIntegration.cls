public class portalUpdateIntegration {
    @future(callout=true)
    public static void sendDatatoPortal(Id recordId,String operation){
        portalJson port= new portalJson();
        port.SfdcId=recordId;
        port.object_name= recordId.getSObjectType().getDescribe().getName();
        port.action_name=operation;

        String linkforPortal= operation=='Delete'? label.DeleteLinkforPortal: label.insertUpdatelinkforPortal;

        system.debug('with Preety ' + Json.serializePretty(port) +' without ' + Json.serialize(port));
		//sendportalValue(operation=='Delete'? label.DeleteLinkforPortal: label.insertUpdatelinkforPortal,Json.serialize(port) );
        sendportalValue_new_portal(operation=='Delete'? label.New_Portal_DeleteLinkforPortal: label.New_Portal_insertUpdatelinkforPortal,Json.serialize(port) );
    }
  /*  
    public static void sendportalValue(String linktoportal,String body){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(linktoportal);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setTimeout(120000);
        // Set the body as a JSON object
        request.setBody(body);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
        } else {
            System.debug('Failing');
        }
        
    } */
    public static void sendportalValue_new_portal(String linktoportal,String body){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(linktoportal);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        request.setTimeout(120000);
        // Set the body as a JSON object
        request.setBody(body);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
        } else {
            System.debug('Failing');
        }
        
    }
    
    public class portalJson{
        String object_name;
        String SfdcId;
        String action_name;
    }

}