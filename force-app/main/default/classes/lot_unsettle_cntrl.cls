public class lot_unsettle_cntrl {
    
    @AuraEnabled
    public static string unsettle_lot(string lotid){
        
        list<string> profile_list = new list<string>();
        map<string,string> user_map = new map<string,string>();
        profile_list = label.Unsettle_profiles.split(';');
        
        if(!profile_list.isEmpty()){
            for(string str:profile_list){
                user_map.put(str,str);
            }
        }
        string userid = UserInfo.getUserId();
        system.debug('user_map '+user_map);
        user userobj = [select id,name,profile.name from user where id =:userid];
        if(user_map.containskey(userobj.profile.name)){
        lot__c lotobj = new lot__c();
        lotobj.id = lotid;
        lotobj.isSettled__c = false;
        lotobj.Lot_Status__c = 'Complete';
        RecursiveTriggerHandler.skip_all_lot_trigger = true;
        update lotobj;
        return 'success'; 
        }else{
            return 'not authorized';
        }

        
        
        
    }

}