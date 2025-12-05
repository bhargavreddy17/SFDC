public class create_lot_from_contact_lwc_cntrl {
    public class lotrectype{
    @AuraEnabled public Id rectypeid;
    @AuraEnabled public string rectypename;
    }
    @AuraEnabled
    public static contact getcondetails(string con_id){
        return [select id,accountid from contact where id=:con_id];
    }
    @AuraEnabled        
    public static List<lotrectype> fetchRecordTypeValues(){
        List<Schema.RecordTypeInfo> recordtypes = Lot__c.SObjectType.getDescribe().getRecordTypeInfos();    
       list<lotrectype> lotrectype =new list<lotrectype>();
        for(RecordTypeInfo rt : recordtypes){
            lotrectype retypeobj =new lotrectype();
            if(rt.getName() != 'Master'){
              retypeobj.rectypeid =rt.getRecordTypeId();
             retypeobj.rectypename =rt.getName();
            lotrectype.add(retypeobj);
            }
        }        
        return lotrectype;
    }
    
    @AuraEnabled
    public static List<Account_Address__c> getAccoutAddress(id acc){
        list<Account_Address__c> list_acc_address=[Select id,Name,Street__c,City__c,Country__c,Full_Address__c 
                                                   from Account_Address__c where Account__c=:acc];
        system.debug(list_acc_address);
        Return list_acc_address;       
    }
    @AuraEnabled(cacheable=true)
    public static List<List<sObject>> getalladdress(String searchKey,id acc){
        
        List<List<sObject>> searchResult = [FIND :searchKey
                                            IN ALL FIELDS RETURNING
                                            Account_Address__c (Id, Name, Street__c,City__c, Country__c,Full_Address__c where Account__c=:acc)];
        return searchResult;
        
    }
    @AuraEnabled(cacheable=true)
    public static List<List<sObject>> getfilteredcontact(String searchKey,id acc){
        
        List<List<sObject>> searchResult = [FIND :searchKey
                                            IN ALL FIELDS RETURNING
                                            Contact (Id, Name where AccountId=:acc)];
        return searchResult;
        
    }
    
    @AuraEnabled(cacheable=true)
    public static List<List<sObject>> get_filtered_accnt_address(String searchKey,id acc){
        system.debug('searchKey '+searchKey);
        system.debug('acc '+acc);
        List<List<sObject>> searchResult = [FIND :searchKey
                                            IN ALL FIELDS RETURNING
                                            Account_Address__c (Id, Name where Account__c=:acc)];
        return searchResult;
        
    }
    @AuraEnabled(cacheable=true)
    public static List<Contact> getallcontact(id acc){
        list<Contact> list_acc_con=[Select id,Name from Contact where AccountId=:acc];
        system.debug(list_acc_con);
        Return list_acc_con;  
        
    }
    @AuraEnabled
    public static list<Logistics_Cost_by_Location__c> get_pickup_location_state(id accnt_address){
        system.debug('accnt_address '+accnt_address);
        string state_name;  
        list<Account_Address__c> accnt_adress_list = [select id,State__c from Account_Address__c where id =:accnt_address];  
        system.debug('accnt_adress_list '+accnt_adress_list);
        state_name = accnt_adress_list[0].State__c;
        
        list<Logistics_Cost_by_Location__c> location_list = [select id,name from Logistics_Cost_by_Location__c where name =:state_name];
        system.debug('location_list '+location_list);
        return location_list;
    }
    
    @AuraEnabled
    public static list<User> get_owner_value(){
        
        list<User> user_list = [select id, name,userrole.name 
                                from user where (userrole.name ='Sales Rep' OR userrole.name ='Sales Director') AND isactive =true];
        
        return user_list;
        
    }
    @AuraEnabled
    public static list<User> get_loggedin_user(){
        id user_id = UserInfo.getUserId();
        list<User> user_list = [select id, name from user where id =:user_id];
        return user_list;
    }
    
    @AuraEnabled
    public static list<Account_Address__c> get_accnt_address(id ship_to_id){
        list<Account_Address__c> accnt_address_list = [select id, name from Account_Address__c where Account__c =:ship_to_id];
        return accnt_address_list;
    }
}