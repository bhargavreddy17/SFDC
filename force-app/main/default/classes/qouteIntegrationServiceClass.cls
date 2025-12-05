/**
* ─────────────────────────────────────────────────────────────────────────────────────────────────┐
* Apex REST class designed to send Quote and Quote PDf data to PHP System.
*
* [This class has methods to send data from SFDC whenever a Quote is created or updated to PHP system. Also
	when a PDF is generated]
*
* URL Mapping: [label.Availrecovery_Link]
*
* HTTP Verbs Handled:
*
*   POST    -   [Post data based on JSOn Created]
*   GET     -   [Insert Functional Description Here]
*   PUT     -   [Insert Functional Description Here]
*   DELETE  -   [Insert Functional Description Here]
*   PATCH   -   [Insert Functional Description Here]
*
* ──────────────────────────────────────────────────────────────────────────────────────────────────
* @author         Deepak
* @version        1.0
* @created        02/02/2020
* @see            ????
* @see            ????
* ──────────────────────────────────────────────────────────────────────────────────────────────────
* @changes
* vX.X            Deepak
* 02/02/2020      Created this COntroller
*
* ─────────────────────────────────────────────────────────────────────────────────────────────────┘
*/


public class qouteIntegrationServiceClass {
    public static boolean sentFromQouteIntegration= false;
   //Method to Send only Quote Data when created or edited
    @future(Callout=true)
    public static void sendQoute(Set<Id> allQuoteId, Boolean firsttimesend){
        
        List<String> fields = new List<String>(Quote.SObjectType.getDescribe().fields.getMap().keySet());
        list<Integration_Fields__mdt> allFieldsforQoute= new list<Integration_Fields__mdt>();
        allFieldsforQoute=quoteFieldsMetadata();
        for(Integration_Fields__mdt im: allFieldsforQoute ){
            if(im.FieldValue__c.contains('.')){
                fields.add(im.FieldValue__c);
            }
        }
        
        String soqlForQuote = ''
            + ' select ' + String.join(fields, ',')
            + ' from Quote'
            + ' where Id in: allQuoteId';
        
        List<Quote> listofQuoteToSend = Database.query(soqlForQuote);
        if(firsttimesend== false){
            commonMethodToSendData(listofQuoteToSend, new list<ContentVersion>());
        }
        else{
            Set<Id> contentVersionIdSet= new Set<Id>();
            list<QuoteDocument> QouteData=[Select id,ContentVersionDocumentId,QuoteId,Quote.Push_To_Portal__c from QuoteDocument
            	                                          where QuoteId in: allQuoteId ORDER BY CreatedDate DESC  limit 1];
            for(QuoteDocument qq:QouteData){
                contentVersionIdSet.add(qq.ContentVersionDocumentId);
            }
            
            List<ContentVersion> newContentVersionList = [SELECT Id,FileExtension,FileType,Title,VersionData FROM ContentVersion where id in: contentVersionIdSet ];
       		commonMethodToSendData(listofQuoteToSend, newContentVersionList);
        }
    }
    
    //Method to send PDf Data and Quote Data
    public static void sendQuotewithPdf(list<Quote> listofQuoteToSend, list<ContentVersion> listofContentVersionToSend){
        commonMethodToSendData(listofQuoteToSend, listofContentVersionToSend);
    }
    //Common method to hit end point url and send data
    public static void commonMethodToSendData(list<Quote> listofQuoteToSend, list<ContentVersion> listofContentVersionToSend){
        list<Integration_Fields__mdt> allFieldsforQoute= new list<Integration_Fields__mdt>();
        allFieldsforQoute=quoteFieldsMetadata();
        String jsonforQouteRecords;
        if(listofContentVersionToSend.size()> 0){
            jsonforQouteRecords=jsonBuilderforQuote(listofQuoteToSend,allFieldsforQoute,'QoutePdf',listofContentVersionToSend[0].VersionData,'File Name',listofContentVersionToSend[0].Title );
            
        }else{
            jsonforQouteRecords=jsonBuilderforQuote(listofQuoteToSend,allFieldsforQoute,null,null,null,null);
        }
        System.debug('jsonforQouteRecords' + Json.serialize(jsonforQouteRecords));
        if(!Test.isRunningTest())
        {
            sendQoutetoPhp(jsonforQouteRecords);
        }
        
        contact contactToUpdate=[Select id, Customer_Portal_Access__c from Contact where id =: listofQuoteToSend[0].ContactId ];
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
            System.debug('Failing');
        }
        
    }
    
  
    //This is used to create the JSON.
    private static String jsonBuilderforQuote(list<Quote> quotestoConvertToJSON,list<Integration_Fields__mdt> quoteField ,String quoteDocTitle,Blob qouteData,String fileNameReceived,String fileNameValueReceived){
        String quoteJSON;
        for(Quote qq: quotestoConvertToJSON ){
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
        
        
        return quoteJSON;
    }
    
    
    //To query all fields to send to different system
    private static list<Integration_Fields__mdt> quoteFieldsMetadata(){
        
        return [Select Label,DeveloperName,Object_Name__c,FieldValue__c  from Integration_Fields__mdt
                where Object_Name__c= : 'Quote' and Label= : 'QuotePhp'];
    }
    
}