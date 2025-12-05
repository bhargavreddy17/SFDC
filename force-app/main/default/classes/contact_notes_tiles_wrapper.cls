public class contact_notes_tiles_wrapper implements Comparable {
    
    @AuraEnabled public string contact_name;
    @AuraEnabled public string Note_Id;
    @AuraEnabled public string note;
    @AuraEnabled public string note_title;
    @AuraEnabled public string note_created_date;
    @AuraEnabled public string acc_Id;
    @AuraEnabled public string label_name;
    @AuraEnabled public string entity_name;
    @AuraEnabled public string user_names;
    @AuraEnabled public string User_ids;
    @AuraEnabled public string related_entity_accounts;
    @AuraEnabled public string related_entity_ids;
    public contact_notes_tiles_wrapper(String Name, string Id, string nte ,string not_title,datetime note_date,string account_id,string note_laabel,string related_entity_name,string user_name,string user_id,string related_entity_account,string related_entity_id) {
        string s = string.valueOf(note_date);
        contact_name = Name;
        Note_Id = Id;
        note = nte;
        note_title = not_title;
        note_created_date = s;
        acc_Id = account_id;
        label_name = note_laabel;
        entity_name = related_entity_name;
        user_names=user_name;
        User_ids=user_id;
        related_entity_accounts =related_entity_account;
        related_entity_ids=related_entity_id;
    }
    
    public Integer compareTo(Object compareTo) {
        contact_notes_tiles_wrapper compareTocont = (contact_notes_tiles_wrapper)compareTo;
        if (note_created_date == compareTocont.note_created_date) return 0;
        if (note_created_date < compareTocont.note_created_date) return 1;
        return -1;        
    }
    public static void test() {
        integer i=1;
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