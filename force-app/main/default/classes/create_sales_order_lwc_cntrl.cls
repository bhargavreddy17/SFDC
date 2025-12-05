public class create_sales_order_lwc_cntrl {
    @AuraEnabled
    public static list<Contact> get_account(id con_id){
        
        list<Contact> contact_list = [Select id,name,AccountId from Contact where id =:con_id];
        return contact_list;
        
    }
    
}