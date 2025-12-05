public class OpportunityCreationOnContact {
@AuraEnabled 
    public static Contact fetchContactDetails(Id recordId){
        return [Select id,Name,Account.Name,AccountId from Contact where id =: recordId limit 1];
        
    }

	@AuraEnabled
    public static void uploadOpportunity(String opp){
        Opportunity oppdata = (Opportunity)Json.deserialize(opp,Opportunity.class);
		system.debug('oppdata ' + oppdata);
        oppdata.Name= 'XYZ';
        
        insert oppdata;
    }
 /*   
 @AuraEnabled
    public static Id saveoppandattachment(String opp, String fileName, String base64Data, String contentType, String fileId) {
		system.debug('opp ' + opp);
        
        //opp.Name='XYZ';
        //insert opp;
        
        if(fileName != null){
             if (fileId == '') {
           // fileId = saveTheFile(opp.ID, fileName, base64Data, contentType);
        } else {
          //  appendToFile(fileId, base64Data);
        }
        }
       
 
        return Id.valueOf(fileId);
    }
 
    public static Id saveTheFile(Id parentId, String fileName, String base64Data, String contentType) {
        base64Data = EncodingUtil.urlDecode(base64Data, 'UTF-8');
 
        Attachment oAttachment = new Attachment();
        oAttachment.parentId = parentId;
 
        oAttachment.Body = EncodingUtil.base64Decode(base64Data);
        oAttachment.Name = fileName;
        oAttachment.ContentType = contentType;
 
        insert oAttachment;
 
        return oAttachment.Id;
    }
 
    private static void appendToFile(Id fileId, String base64Data) {
        base64Data = EncodingUtil.urlDecode(base64Data, 'UTF-8');
 
        Attachment a = [
            SELECT Id, Body
            FROM Attachment
            WHERE Id =: fileId
        ];
 
        String existingBody = EncodingUtil.base64Encode(a.Body);
 
        a.Body = EncodingUtil.base64Decode(existingBody + base64Data);
 
        update a;
    }
*/
}