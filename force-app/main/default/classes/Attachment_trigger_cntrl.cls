public class Attachment_trigger_cntrl {
    public static void after_insert(list<Attachment> new_list_attachment){
        update_url(new_list_attachment);
    }
    public static void update_url(list<Attachment> new_list_attachment){
        set<Id> Set_attachment_id =new set<Id>();
        map<id,id>map_attachment_quote_pdf =new map<id,id>();
        list<Opportunity_Quote_Content__c> opp_quote_list =new list<Opportunity_Quote_Content__c>();
        for(Attachment cd: new_list_attachment){
            if(cd.ParentID.getSObjectType().getDescribe().getName()== 'Opportunity_Quote_Content__c'){
                Set_attachment_id.add(cd.ParentID);
                map_attachment_quote_pdf.put(cd.ParentID,cd.Id);
            }
        }
        if(!Set_attachment_id.isEmpty()){
            for(id opp_quote_id:Set_attachment_id){
                Opportunity_Quote_Content__c opp_quote_obj =new Opportunity_Quote_Content__c();
                opp_quote_obj.id=opp_quote_id;
                opp_quote_obj.PDF_Url__c='/servlet/servlet.FileDownload?file='+map_attachment_quote_pdf.get(opp_quote_id)+'&operationContext=S1';
                opp_quote_list.add(opp_quote_obj);
            }
            if(!opp_quote_list.isEmpty()){
                update opp_quote_list;
            }
        }
    }
}