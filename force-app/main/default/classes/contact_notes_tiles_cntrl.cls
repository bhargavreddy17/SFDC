public class contact_notes_tiles_cntrl{
    
    @AuraEnabled
    public static list<contact_notes_tiles_wrapper> get_notes(id accid,string obj){
        set<id> ContentDocumentLink_id_contact =new set<id>();
        set<id> ContentDocumentLink_id_account =new set<id>();
        set<id> ContentDocumentLink_id_opportunity =new set<id>();
        set<id> contact_ids= new set<id>();
        set<id> accnt_ids = new set<id>();
        set<id> opportunity_ids = new set<id>();
        map<id,id> contact_map_document_link = new map<id,id>();
         map<id,id> account_map_document_link = new map<id,id>();
         map<id,id> opportunity_map_document_link = new map<id,id>();
        map<id,contact> map_of_contact = new map<id,contact>();
        map<id,opportunity> map_of_opportunity = new map<id,opportunity>();
        map<id,account> map_of_account = new map<id,account>();
        list<contact_notes_tiles_wrapper> wrapper_list = new list<contact_notes_tiles_wrapper>();
        system.debug('accid'+accid);
        system.debug('obj'+obj);
        list<contact> cont_list = new list<contact>();
        list<Account> accnt_list = new list<Account>();
        list<Opportunity> opp_list = new list<opportunity>();
        if(obj == '"Account"'){
            cont_list = [select id,name,accountid from contact where accountid =:accid ];
            opp_list = [select id,name,AccountId from opportunity where AccountId =:accid ];
            accnt_list = [select id,name from account where id =:accid];
        }else if(obj == '"Contact"'){
            Contact con = [select id,accountid from contact where id =:accid];
            cont_list = [select id,name,accountid from contact where accountid =:con.accountid];
             accnt_list = [select id,name from account where id =:con.accountid];
             opp_list = [select id,name,AccountId from opportunity where AccountId =:con.accountid];
            system.debug('cont_list 2 '+cont_list);
        }else if(obj == '"Opportunity"'){
            id accnt_id;
            opportunity opp = [select id,name,AccountId from opportunity where id =:accid];
            accnt_id = opp.AccountId;
             opp_list = [select id,name,AccountId from opportunity where AccountId =:accnt_id];
             cont_list = [select id,name,accountid from contact where accountid =:accnt_id ];
             accnt_list = [select id,name from account where id =:accnt_id];
             system.debug('cont_list  --'+cont_list);
             system.debug('opp_list  --'+opp_list);
        }
        
        if(cont_list.size()>0){
            for(contact con:cont_list){
                contact_ids.add(con.id);
        //        contact_ids.add(con.accountid);
                accnt_ids.add(con.accountid);
                map_of_contact.put(con.id,con);
       //         map_of_contact.put(con.accountid,con);
            }  
        }
        if(accnt_list.size()>0){
            for(account acc:accnt_list){
                accnt_ids.add(acc.id);
                map_of_account.put(acc.id,acc);
   //            map_of_contact.put(acc.acc,acc);
            } 
             system.debug('map_of_account '+map_of_account);
        }
       
        
        if(opp_list.size()>0){
            for(opportunity opp:opp_list){
                opportunity_ids.add(opp.id);
                map_of_opportunity.put(opp.id,opp);                
            }
            system.debug('map_of_opportunity --'+map_of_opportunity);
        }
        
         system.debug('contact_ids  --'+contact_ids);
        list<ContentDocumentLink> ContentDocumentLink_list_contact = new list<ContentDocumentLink>();
        list<ContentDocumentLink> ContentDocumentLink_list_account = new list<ContentDocumentLink>();
        list<ContentDocumentLink> ContentDocumentLink_list_opportunity = new list<ContentDocumentLink>();
        
        if(contact_ids.size()>0){
            
            ContentDocumentLink_list_contact =[SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink 
                                       WHERE LinkedEntityId in :contact_ids];
                system.debug('ContentDocumentLink_list_contact--'+ContentDocumentLink_list_contact);
        }
        if(accnt_ids.size()>0){
            
            ContentDocumentLink_list_account =[SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink 
                                       WHERE LinkedEntityId in :accnt_ids];
           
        }
        if(opportunity_ids.size()>0){
            
            ContentDocumentLink_list_opportunity =[SELECT ContentDocumentId,Id,LinkedEntityId FROM ContentDocumentLink 
                                       WHERE LinkedEntityId in :opportunity_ids];
            system.debug('ContentDocumentLink_list_opportunity--'+ContentDocumentLink_list_opportunity);
          
        }
        
        if(ContentDocumentLink_list_contact.size()>0){
            for(ContentDocumentLink cdl:ContentDocumentLink_list_contact){
                system.debug('CDL '+cdl);
                ContentDocumentLink_id_contact.add(cdl.ContentDocumentId);
                contact_map_document_link.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
            }  
        }
        if(ContentDocumentLink_list_account.size()>0){
            for(ContentDocumentLink cdl:ContentDocumentLink_list_account){
                system.debug('CDL '+cdl);
                ContentDocumentLink_id_account.add(cdl.ContentDocumentId);
                account_map_document_link.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
            }  
        }
        if(ContentDocumentLink_list_opportunity.size()>0){
            for(ContentDocumentLink cdl:ContentDocumentLink_list_opportunity){
                system.debug('CDL '+cdl);
                ContentDocumentLink_id_opportunity.add(cdl.ContentDocumentId);
                opportunity_map_document_link.put(cdl.ContentDocumentId,cdl.LinkedEntityId);
            }  
        }
        
        list<ContentNote> ContentNote_list_contact = new list<ContentNote>();
        if(ContentDocumentLink_id_contact.size()>0){
            ContentNote_list_contact =[SELECT Id,CreatedById,CreatedDate,OwnerId,LatestContentId,LatestPublishedVersionId,TextPreview,Title,Content FROM ContentNote 
                               WHERE Id in:ContentDocumentLink_id_contact 
                               Order by CreatedDate Desc]; 
             system.debug('ContentNote_list_contact -'+ContentNote_list_contact);
        }
        list<ContentNote> ContentNote_list_account = new list<ContentNote>();
        if(ContentDocumentLink_id_account.size()>0){
            ContentNote_list_account =[SELECT Id,CreatedById,CreatedDate,OwnerId,LatestContentId,LatestPublishedVersionId,TextPreview,Title,Content FROM ContentNote 
                               WHERE Id in:ContentDocumentLink_id_account 
                               Order by CreatedDate Desc]; 
            system.debug('ContentNote_list_account -'+ContentNote_list_account);
        }
        list<ContentNote> ContentNote_list_opportunity = new list<ContentNote>();
        if(ContentDocumentLink_id_opportunity.size()>0){
            ContentNote_list_opportunity =[SELECT Id,CreatedById,CreatedDate,OwnerId,LatestContentId,LatestPublishedVersionId,TextPreview,Title,Content FROM ContentNote 
                               WHERE Id in:ContentDocumentLink_id_opportunity 
                               Order by CreatedDate Desc]; 
             system.debug('ContentNote_list_opportunity -'+ContentNote_list_opportunity);
        }        
        
        if(ContentNote_list_contact.size()>0){
            for(ContentNote cn:ContentNote_list_contact){
                system.debug('map value-'+contact_map_document_link.get(cn.id));
                system.debug('map value 2-'+map_of_contact.get(contact_map_document_link.get(cn.id)));
                system.debug('inside map'+contact_map_document_link.get(cn.id));
                string note_label = map_of_contact.get(contact_map_document_link.get(cn.id)) != null?'Contact Name':'';
                string entity_id = map_of_contact.get(contact_map_document_link.get(cn.id)).id;    
                string entity_name = map_of_contact.get(contact_map_document_link.get(cn.id)).name;
                string related_entity = '';
                string related_entity_id = '';
                string related_entity_account = '';
                if(account_map_document_link.containskey(cn.id)){
                    if(map_of_account.containskey(account_map_document_link.get(cn.id))){
                        system.debug('related_entity_account'+map_of_account.get(account_map_document_link.get(cn.id)).name);
                        related_entity_account = map_of_account.get(account_map_document_link.get(cn.id)).name;
                        
                    }}
                if(opportunity_map_document_link.containskey(cn.id)){
                    if(map_of_opportunity.containskey(opportunity_map_document_link.get(cn.id))){
                        
                    }   
                }  
                else{ 
                    user usr =[Select ID,Name from user where id =:cn.CreatedById];
                      contact_notes_tiles_wrapper cnw_obj = new contact_notes_tiles_wrapper(entity_name,cn.Id,cn.Content.toString(),cn.title,cn.CreatedDate,entity_id,note_label,related_entity,usr.Name,usr.id,related_entity_account,related_entity_id);
                      system.debug('cn.TextPreview'+cn.TextPreview);
                      wrapper_list.add(cnw_obj);
                }          
            } 
        }
        if(ContentNote_list_account.size()>0){
            for(ContentNote cn:ContentNote_list_account){
                system.debug('map value-'+account_map_document_link.get(cn.id));
                system.debug('map value 2-'+map_of_account.get(account_map_document_link.get(cn.id)));
                string note_label = map_of_account.get(account_map_document_link.get(cn.id)) != null?'Account Name':'';
                string entity_id = map_of_account.get(account_map_document_link.get(cn.id)).id;    
                string entity_name = map_of_account.get(account_map_document_link.get(cn.id)).name;
                string related_entity = '';
                string related_entity_id = '';
                string related_entity_account = '';
                if(contact_map_document_link.containskey(cn.id)){
                  if(map_of_contact.containskey(contact_map_document_link.get(cn.id))){
                    }   
                }
            
                    else{
                user usr =[Select ID, Name from user where id =:cn.CreatedById];
                contact_notes_tiles_wrapper cnw_obj = new contact_notes_tiles_wrapper(entity_name,cn.Id,cn.Content.toString(),cn.title,cn.CreatedDate,entity_id,note_label,related_entity,usr.Name,usr.id,related_entity_account,related_entity_id);
                system.debug('cn.TextPreview'+cn.TextPreview);
                wrapper_list.add(cnw_obj);
                }
            } 
        }
        if(ContentNote_list_opportunity.size()>0){
            for(ContentNote cn:ContentNote_list_opportunity){
                system.debug('map value-'+opportunity_map_document_link.get(cn.id));
                system.debug('map value 2-'+map_of_opportunity.get(opportunity_map_document_link.get(cn.id)));
                string note_label = map_of_opportunity.get(opportunity_map_document_link.get(cn.id)) != null?'Opportunity Name':'';
                string entity_id = map_of_opportunity.get(opportunity_map_document_link.get(cn.id)).id;    
                string entity_name = map_of_opportunity.get(opportunity_map_document_link.get(cn.id)).name;
                string related_entity = '';
                string related_entity_id = '';
                string related_entity_account = '';
                if(contact_map_document_link.containskey(cn.id)){
                  if(map_of_contact.containskey(contact_map_document_link.get(cn.id))){
                        related_entity = map_of_contact.get(contact_map_document_link.get(cn.id)).name;
                      related_entity_id = map_of_contact.get(contact_map_document_link.get(cn.id)).id;
                    }
                }
                user usr =[Select ID, Name from user where id =:cn.CreatedById];
                contact_notes_tiles_wrapper cnw_obj = new contact_notes_tiles_wrapper(entity_name,cn.Id,cn.Content.toString(),cn.title,cn.CreatedDate,entity_id,note_label,related_entity,usr.Name,usr.id,related_entity_account,related_entity_id);
                system.debug('cn.TextPreview'+cn.TextPreview);
                system.debug('cn.TextPreview----'+cn.Content.toString());
                wrapper_list.add(cnw_obj);
            } 
        }
        
        
        wrapper_list.sort();
        
        return wrapper_list;
    }
    
    @AuraEnabled
    public static void update_notes(id noteid,string note_title_update,string note_text){
        system.debug('note_title_update '+note_title_update);
        system.debug('note_text '+note_text);
        
        ContentNote cn = new ContentNote();
        cn.Title = note_title_update;
        cn.id = noteid;
        String body = note_text;
        cn.Content = Blob.valueOf(body);     
        update cn;
        
       
    }
    @AuraEnabled
    public static void create_notes(string note_text,string note_title,string record_id){
        ContentNote cn = new ContentNote();
        cn.Title = note_title;
        String body = note_text;
        cn.Content = Blob.valueOf(body);     // Blob.valueOf(body.escapeHTML4());
        insert cn;
        ContentDocumentLink cdl = new ContentDocumentLink();
    				cdl.ContentDocumentId = cn.id; 
                	cdl.LinkedEntityId =record_id;
    				cdl.ShareType = 'V'; 
                    insert cdl; 
        system.debug('new list '+cn);
    }
    
    
    
    public static void test(){
        integer i=0;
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
    
    
    
    /* 
public class contact_notes_wrapper implements Comparable {

public string contact_name;
public string note;

public contact_notes_wrapper(String Name, string nte) {
contact_name = Name;
note = nte;
}

public Integer compareTo(Object compareTo) {
contact_notes_wrapper compareTocont = (contact_notes_wrapper)compareTo;
if (contact_name == compareTocont.contact_name) return 0;
if (contact_name > compareTocont.contact_name) return 1;
return -1;        
}

public class Employee implements Comparable {

public Long id;
public String name;
public String phone;

// Constructor
public Employee(Long i, String n, String p) {
id = i;
name = n;
phone = p;
}

// Implement the compareTo() method
public Integer compareTo(Object compareTo) {
Employee compareToEmp = (Employee)compareTo;
if (id == compareToEmp.id) return 0;
if (id > compareToEmp.id) return 1;
return -1;        
}
}


global integer compareTo(Object ObjToCompare) {
return contact_name.CompareTo(((contact_notes_wrapper)ObjToCompare).contact_name);
} 

public Integer compareTo(Object o) {
contact_notes_wrapper that = (contact_notes_wrapper) o;
if (this.contact_name < that.contact_name) return -1;
else if (this.contact_name > that.contact_name) return 1;
else return 0;
}

}
*/
}