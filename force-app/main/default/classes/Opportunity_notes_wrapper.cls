public class Opportunity_notes_wrapper {
    
    @AuraEnabled public string Opportunity_name;
    @AuraEnabled public string Note_Id;
    @AuraEnabled public string note;
    @AuraEnabled public string note_title;
    @AuraEnabled public string note_created_date;
    @AuraEnabled public string opportunity_id;
    @AuraEnabled public string label_name;
    @AuraEnabled public string entity_name;
    @AuraEnabled public string user_names;
    @AuraEnabled public string User_ids;
    @AuraEnabled public string message;
    @AuraEnabled public string related_entity_accounts;
    @AuraEnabled public string related_entity_ids;
    public Opportunity_notes_wrapper(String Name, string Id, string nte ,string not_title,datetime note_date,id opp_id,string label,string user_name,id user_id,string mssg) {
        string s = string.valueOf(note_date);
        Opportunity_name = Name;
        Note_Id = Id;
        note = nte;
        note_title = not_title;
        note_created_date = s;
        opportunity_id = opp_id;
        label_name = label;
        user_names = user_name;
        User_ids = user_id;
        message = mssg;
  /*      
        note_created_date = s;
        acc_Id = account_id;
        label_name = note_laabel;
        entity_name = related_entity_name;
        user_names=user_name;
        User_ids=user_id;
  */      
    }
}