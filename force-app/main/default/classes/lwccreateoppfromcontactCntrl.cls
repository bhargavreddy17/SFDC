public with sharing class lwccreateoppfromcontactCntrl {
    @AuraEnabled(cacheable=true)
    public static list<Contact> loadcontactdetail(string recid){
        list<Contact> con_list=[Select id,Name,Account.Name,Account.Internal_Brand__c,AccountId from Contact where id =:recid];
        return con_list;
    }
    @AuraEnabled
    public static List<Account_Address__c> getAccoutAddress(id acc){
        list<Account_Address__c> list_acc_address=[Select id,Name,Street__c,City__c,Country__c,Full_Address__c 
                                                   from Account_Address__c where Account__c=:acc];
        system.debug(list_acc_address);
        Return list_acc_address;       
    }
    
    @AuraEnabled
    public static list<User> get_owner_value(){
        
        list<User> user_list = [select id, name,userrole.name 
                                from user where (userrole.name ='Sales Rep' OR userrole.name ='Sales Director') AND isactive = true];
        system.debug('user_list '+user_list);
        
        return user_list;
        
    }
    @AuraEnabled
    public static list<User> get_loggedin_user(){
        id user_id = UserInfo.getUserId();
        list<User> user_list = [select id, name from user where id =:user_id];
        return user_list;
    }
    
}