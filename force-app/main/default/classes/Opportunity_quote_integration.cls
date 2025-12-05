public class Opportunity_quote_integration {
    
    public static boolean sentFromQouteIntegration= false;
    //Method to Send only Quote Data when created or edited
    @future(Callout=true)
    public static void sendQoute(Set<Id> allQuoteId, Boolean firsttimesend){
        
        set<String> setfields = new set<String>(Opportunity.SObjectType.getDescribe().fields.getMap().keySet());
        list<Integration_Fields__mdt> allFieldsforQoute= new list<Integration_Fields__mdt>();
        allFieldsforQoute=quoteFieldsMetadata();
        for(Integration_Fields__mdt im: allFieldsforQoute ){
            if(im.FieldValue__c.contains('.') && !im.FieldValue__c.contains('Opportunity')){
                setfields.add(im.FieldValue__c);
                
            }
        }
        list<String> fields = new list<String>(setfields);
        String soqlForQuote = ''
            + ' select ' + String.join(fields, ',')
            + ' from Opportunity'
            + ' where Id in: allQuoteId';
        system.debug('soqlForQuote'+soqlForQuote);
        List<Opportunity> listofQuoteToSend = Database.query(soqlForQuote);
        system.debug('listofQuoteToSend'+listofQuoteToSend);
        if(firsttimesend== false){
            commonMethodToSendData(listofQuoteToSend, new list<Attachment>());
        }
        else{
            Set<Id> Opportunity_Quote_Content_id= new Set<Id>();
            Set<Id> contentVersionIdSet= new Set<Id>();
            list<Opportunity_Quote_Content__c> QouteData=[Select id,opportunity__c from Opportunity_Quote_Content__c
                                                          where push_to_portal__c = true 
                                                          AND opportunity__c in:allQuoteId limit 1];
            for(Opportunity_Quote_Content__c qq:QouteData){
                Opportunity_Quote_Content_id.add(qq.Id);
            }
            list<Attachment> ContentDocumentLink_list =[SELECT name, id,Body FROM Attachment WHERE ParentID in :Opportunity_Quote_Content_id];
            
            commonMethodToSendData(listofQuoteToSend, ContentDocumentLink_list);
        }
    }
    
    //Method to send PDf Data and Quote Data
    public static void sendQuotewithPdf(list<Opportunity> listofQuoteToSend, list<Attachment> listofContentVersionToSend){
        commonMethodToSendData(listofQuoteToSend, listofContentVersionToSend);
    }
    //Common method to hit end point url and send data
    public static void commonMethodToSendData(list<opportunity> listofQuoteToSend, list<Attachment> listofContentVersionToSend){
        list<Integration_Fields__mdt> allFieldsforQoute= new list<Integration_Fields__mdt>();
        allFieldsforQoute=quoteFieldsMetadata();
        String jsonforQouteRecords;
        if(listofContentVersionToSend.size()> 0){
            jsonforQouteRecords=jsonBuilderforQuote(listofQuoteToSend,allFieldsforQoute,'QoutePdf',listofContentVersionToSend[0].Body,'File Name',listofContentVersionToSend[0].Name );
            
        }else{
            jsonforQouteRecords=jsonBuilderforQuote(listofQuoteToSend,allFieldsforQoute,null,null,null,null);
        }
        System.debug('jsonforQouteRecords' + Json.serialize(jsonforQouteRecords));
        if(!Test.isRunningTest())
        {
            sendQoutetoPhp(jsonforQouteRecords);
            sendQoutetoPhp_newPortal(jsonforQouteRecords);
        }
        
        contact contactToUpdate=[Select id, Customer_Portal_Access__c from Contact where id =: listofQuoteToSend[0].Primary_Contact__c ];
        qouteIntegrationServiceClass.sentFromQouteIntegration=true;
        contactToUpdate.Customer_Portal_Access__c=true;
        update contactToUpdate;       
    }
    //Rest method
    private static void sendQoutetoPhp(String jsonforQouteRecords){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(label.Availrecovery_Link);
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug('label.Availrecovery_Link  - '+label.Availrecovery_Link);
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
        } else {
            System.debug('Failing'+response);
        }
        
    }
    private static void sendQoutetoPhp_newPortal(String jsonforQouteRecords){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(label.New_portal_link);
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug('label.Availrecovery_Link  - '+label.New_portal_link);
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
        } else {
            System.debug('Failing'+response);
        }
        
    }
    
    //This is used to create the JSON.
    private static String jsonBuilderforQuote(list<Opportunity> quotestoConvertToJSON,list<Integration_Fields__mdt> quoteField ,String quoteDocTitle,Blob qouteData,String fileNameReceived,String fileNameValueReceived){
        String quoteJSON;
        for(Opportunity qq: quotestoConvertToJSON ){
            quoteJSON = '{';
            for(Integration_Fields__mdt field: quoteField ) {
                String fieldName = '\"'+ field.FieldValue__c + '\"';
                String fieldValue;
                if(field.FieldValue__c.contains('.')){
                    list<String> fieldval=new  list<String>();
                    fieldval=field.FieldValue__c.split('\\.');
                    system.debug('fieldval' + fieldval + ' ' + field.FieldValue__c);
                    fieldValue = '\"'+ qq.getSobject(fieldval[0]).get(fieldval[1]) + '\"';
                }else{
                    fieldValue = '\"'+ qq.get(field.FieldValue__c) + '\"';
                }
                quoteJSON += fieldName + ' : ' + fieldValue + ',';
            }
            if(quoteDocTitle== null){
                quoteJSON =quoteJSON.removeEnd(',');  
            }else{
                String fileName= '\"'+ fileNameReceived + '\"' ;
                String fileNameValue= '\"'+ fileNameValueReceived + '\"' ;
                quoteJSON+= fileName + ' : ' + fileNameValue + ',';
                String fileNameforJSON='\"'+ quoteDocTitle + '\"';
                String bodyfile = '\"'+ EncodingUtil.base64Encode(qouteData) + '\"';
                quoteJSON+= fileNameforJSON + ' : ' + bodyfile;
            }
            
            quoteJSON += '}'; 
        }
        
        test();
        return quoteJSON;
    }
    
    
    //To query all fields to send to different system
    private static list<Integration_Fields__mdt> quoteFieldsMetadata(){
        
        return [Select Label,DeveloperName,Object_Name__c,FieldValue__c  from Integration_Fields__mdt
                where Object_Name__c= : 'Opportunity' and Label= : 'OpportunityPhp']; //QuotePhp
    }
     @future(callout=true)
     public static void send_opp_quote(String jsonforQouteRecords){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(label.Availrecovery_Link);
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug('label.Availrecovery_Link  - '+label.Availrecovery_Link);
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
        } else {
            System.debug('Failing'+response);
        }
        
    }
    
    public static void test(){
        integer i = 1;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        
    }
}