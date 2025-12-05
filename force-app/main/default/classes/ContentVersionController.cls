public class ContentVersionController {
	@future(Callout=true)
    public Static void sendQouteToOtherSystem(Set<ID> idRecieved ){
        
        List<ContentVersion> newContentVersionList = [SELECT Id,FileExtension,FileType,Title,VersionData FROM ContentVersion where id in: idRecieved ];
        list<Id> contentVersionId= new list<Id>();
        for(ContentVersion cv: newContentVersionList){
            contentVersionId.add(cv.Id);
        }
        
        if(contentVersionId.size()>0){
            system.debug('contentVersionId' + contentVersionId);
            list<QuoteDocument> newQouteDocumentList=[Select id,ContentVersionDocumentId,QuoteId,Quote.Push_To_Portal__c from QuoteDocument
            	                                          where ContentVersionDocumentId in: contentVersionId];
            system.debug('newQouteDocumentList' + newQouteDocumentList);
            list<ContentVersion> contectVersontoSend= new list<ContentVersion>();
            if(newQouteDocumentList.size()>0){
              	list<Id> allQuoteId= new list<Id>();
                for(QuoteDocument qId: newQouteDocumentList){
                    if(qId.Quote.Push_To_Portal__c==true){
                        allQuoteId.add(qId.QuoteId);
                    for(ContentVersion cv: newContentVersionList){
                        contectVersontoSend.add(cv);
                    }}
                }
                

                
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
                
                list<Quote> allQuoteList=Database.query(soqlForQuote);
                
                if(allQuoteList.size()>0){
                    qouteIntegrationServiceClass.sendQuotewithPdf(allQuoteList,contectVersontoSend);
                }
            }
            
        }
        
        
    }
    
    //To query all fields to send to different system
    private static list<Integration_Fields__mdt> quoteFieldsMetadata(){
        
        return [Select Label,DeveloperName,Object_Name__c,FieldValue__c  from Integration_Fields__mdt
                where Object_Name__c= : 'Quote' and Label= : 'QuotePhp'];
    }

}