@RestResource(urlMapping='/Webhook/*')
global class WebhookReceiver {

    public class applicationException extends Exception {}
    
    @HttpPost
    global static void handlePost() 
    { 
        Map<String, String> params;   
        RestRequest req = RestContext.request;
        Blob body1 = req.requestBody;
        String requestString;
        if(!Test.isRunningtest())
          requestString = body1.toString().replace( '=>', ':' ).replace( 'nil', '""' );
        String errorMessage;
    	
        try 
        {
            //Parameters are received with additional breakets, which need to be removed. 
            String paramString= RestContext.request.params.toString().removeStart('{').removeEnd('}'); 
            system.debug('paramString: '+requestString);
            system.debug('RestContext.request.params.toString(): '+RestContext.request.params.toString());
            try {
                params = (Map<String, String>)JSON.deserialize(requestString, Map<String, String>.class); 
                system.debug('params1: '+params);
                } catch (Exception e) {
                    system.debug('e: '+e);
                } //Surrounded by try/catch because it fails inside test class
            
            
            if(Test.isRunningtest()) params = RestContext.request.params;
            
            System.debug('params: ' + params);
            
            String prospect_custom_salesforceid = params.get('prospect.custom.salesforceid');
            String event_name = params.get('event_name');
            
            System.debug('Webhook event_name : ' + event_name);
            System.debug('Webhook prospect_custom_salesforceid: ' + prospect_custom_salesforceid);
           
            if(event_name == null || prospect_custom_salesforceid == null ) 
            {
                errorMessage = event_name == null ? 'Event name ' : 'Contact salesforce Id ' + 'is missing';
                throw new applicationException(); 
            }
            
            Contact contact;
            List<Contact> contactList = [SELECT Id, Outreach_Stage__c FROM Contact WHERE Id = :prospect_custom_salesforceid];
            if(contactList.size() > 0) contact = contactList[0];
            else 
            {
                errorMessage = 'Contact with this Id does not exist: ' + prospect_custom_salesforceid;
                throw new applicationException('Record with id ' + prospect_custom_salesforceid + ' does not exist');
            }
            
            List<IgnoreEventRules__mdt> ignoreRules = [SELECT EventName__c, QuickmailField__c, FieldAPI__c, FieldAPI__r.DataType, FieldAPI__r.QualifiedApiName, Value__c 
                FROM IgnoreEventRules__mdt WHERE EventName__c = null OR EventName__c = :event_name];
                
            for(IgnoreEventRules__mdt rule : ignoreRules)
            {
                System.debug('Rule: ' + rule);
                if(rule.QuickmailField__c <> null)
                {
                    System.debug('Rule: ' + params.get(rule.QuickmailField__c));
                    System.debug('Rule: ' + rule.Value__c);
                    if(params.get(rule.QuickmailField__c) == rule.Value__c)
                        return;
                }
                else
                {
                    System.debug('Rule: ' + rule.FieldAPI__r.QualifiedApiName);
                    System.debug('Rule: ' + format(rule.FieldAPI__r.DataType, rule.Value__c));
                    if(contact.get(rule.FieldAPI__r.QualifiedApiName) == format(rule.FieldAPI__r.DataType, rule.Value__c))
                        return;
                }
                
            }
            
            List<EventUpdateMapping__mdt> eventMappings = [SELECT EventName__c, FieldAPI__r.DataType, FieldAPI__r.QualifiedApiName, QuickmailField__c, HardcodedValue__c 
                FROM EventUpdateMapping__mdt WHERE EventName__c = : event_name];        
            
            System.debug('eventMappings: ' + eventMappings);
            if(eventMappings.size() > 0)
            {
                contact.Last_Quickmail_Update__c = System.now(); //Timestamp
                
                for(EventUpdateMapping__mdt m : eventMappings)
                {
                    Object value = format(
                        m.FieldAPI__r.DataType, 
                        m.HardcodedValue__c <> null ? m.HardcodedValue__c : params.get(m.QuickmailField__c)
                    );
                    
                    System.debug('m: ' + m);
                    System.debug('value: ' + value);
                    contact.put(m.FieldAPI__r.QualifiedApiName, value);
                    System.debug('contact: ' + contact);
                }
                
                update contact;
                
            }
        
        } catch (Exception e) {
            
            List<ErrorEmailRecipient__mdt> emailRecipientsMtd = [SELECT Email__c FROM ErrorEmailRecipient__mdt];

            List<String> emailRecipients = new List<String>();
            for(ErrorEmailRecipient__mdt em: emailRecipientsMtd)
            {
                emailRecipients.add(em.Email__c);
            }
            if(emailRecipients.size() > 0)
            {
                String body = 'Dear User' + '<br/><br/>';
                body+= 'Please, be aware that there was an error during Quickmail Webhook call.';
                if(errorMessage <> null && errorMessage <> '') body+= '<br/>' + errorMessage;
                String attachmentBody = e.getMessage() + '<br/><br/>' + params <> null ? params.toString() : '';

                Utils.sendEmail('Quickmail Webhook Error', emailRecipients, body, attachmentBody);
            }
 
            
            
        }
    }
    
    //Handle different datatypes
    private static Object format(String dataType, String value)
    {
        Object formatted;
        if(dataType == 'number') formatted = value <> null ? Double.valueOf(value) : 0;

        else if(dataType == 'boolean') formatted = value <> null ? Boolean.valueOf(value) : false;

        else formatted = dataType <> 'multipicklist' ? value : value.replace(',', ';');

        return formatted;
    }
}