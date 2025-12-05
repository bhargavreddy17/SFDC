public class opportunity_notes {
    @AuraEnabled
    public static list<Opportunity_notes_wrapper> get_opp_notes(id lot_id){
        system.debug('lot_id '+lot_id);
        id opportunity_id;
        string opportunity_name;
        list<lot__c> lot_list = new list<lot__c>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        set<id> ContentDocumentLink_id_opportunity =new set<id>();
        list<ContentDocumentLink> ContentDocumentLink_list_opportunity = new list<ContentDocumentLink>();
        list<Opportunity_notes_wrapper> wrapper_list = new list<Opportunity_notes_wrapper>();
        
        lot_list = [select id,name,Opportunity__c from lot__c where id=:lot_id];
      
        system.debug('lot_list '+lot_list);
        opportunity_id = lot_list[0].opportunity__c;
        system.debug('opportunity_id '+opportunity_id);
        opportunity_list = [Select id,name from Opportunity where id =:opportunity_id];
        if(opportunity_id != null){
            opportunity_name = opportunity_list[0].name; 
        }
       
        system.debug('opportunity_name '+opportunity_name);
         
        if(opportunity_id != null){
         ContentDocumentLink_list_opportunity = [SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink 
                                       WHERE LinkedEntityId =:opportunity_id];   
        }else{
            Opportunity_notes_wrapper opn_obj = new Opportunity_notes_wrapper('','','','',null,null,'','',null,'failure');
             wrapper_list.add(opn_obj);
             return wrapper_list;
        }
        
        system.debug('ContentDocumentLink_list_opportunity '+ContentDocumentLink_list_opportunity);
        
        if(ContentDocumentLink_list_opportunity.size()>0){
            for(ContentDocumentLink cdl:ContentDocumentLink_list_opportunity){
                system.debug('CDL '+cdl);
                ContentDocumentLink_id_opportunity.add(cdl.ContentDocumentId);
  //              opportunity_map_document_link.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
            }  
        }
        
        list<ContentNote> ContentNote_list_opportunity = new list<ContentNote>();
        if(ContentDocumentLink_id_opportunity.size()>0){
            ContentNote_list_opportunity =[SELECT Id,CreatedById,CreatedDate,OwnerId,LatestContentId,LatestPublishedVersionId,TextPreview,Title,Content FROM ContentNote 
                               WHERE Id in:ContentDocumentLink_id_opportunity 
                               Order by CreatedDate Desc]; 
             system.debug('ContentNote_list_opportunity -'+ContentNote_list_opportunity);
        }
        
        if(ContentNote_list_opportunity.size()>0){
            for(ContentNote cn:ContentNote_list_opportunity){
                user usr =[Select ID, Name from user where id =:cn.CreatedById];
                Opportunity_notes_wrapper opn_obj = new Opportunity_notes_wrapper(opportunity_name,cn.Id,cn.TextPreview,cn.title,cn.CreatedDate,opportunity_id,'Opportunity Name',usr.Name,usr.Id,'Success');
                
                wrapper_list.add(opn_obj);
                
            }
        }
        
        return wrapper_list;
    }
    
    @AuraEnabled
    public static void create_notes(string note_text,string note_title,string record_id){
        id opportunity_id;
       list<lot__c> lot_list = new list<lot__c>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        lot_list = [select id,name,Opportunity__c from lot__c where id=:record_id];
      
        system.debug('lot_list '+lot_list);
        opportunity_id = lot_list[0].opportunity__c;
        system.debug('record_id '+record_id);
        
        ContentNote cn = new ContentNote();
        cn.Title = note_title;
        String body = note_text;
        cn.Content = Blob.valueOf(body);     // Blob.valueOf(body.escapeHTML4());
        insert cn;
        ContentDocumentLink cdl = new ContentDocumentLink();
    				cdl.ContentDocumentId = cn.id; 
                	cdl.LinkedEntityId =opportunity_id;
    				cdl.ShareType = 'V'; 
                    insert cdl; 
        system.debug('new list '+cn);
    }
    
    @AuraEnabled
    public static void update_notes(id noteid,string note_title_update,string note_text){
        system.debug('noteid '+noteid);
        system.debug('note_title_update '+note_title_update);
        system.debug('note_text '+note_text);
        ContentNote cn = new ContentNote();
        cn.Title = note_title_update;
        cn.id = noteid;
        String body = note_text;
        cn.Content = Blob.valueOf(body);     
        update cn;
        
       
    }

}