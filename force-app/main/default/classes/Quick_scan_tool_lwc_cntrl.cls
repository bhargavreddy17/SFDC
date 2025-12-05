public class Quick_scan_tool_lwc_cntrl {
    @AuraEnabled
    public static string get_object_name(string object_id){
        id myId = object_id;
        String sObjName = myId.getSObjectType().getDescribe().getName();
        system.debug('sObjName '+sObjName);
        return sObjName;
    }
    
    @AuraEnabled
    public static string update_asset_or_location(string first_recrd_id, string first_recrd_name, string second_recrd_id,string second_recrd_name ){
        system.debug('first_recrd_name '+first_recrd_name);
        system.debug('second_recrd_name '+second_recrd_name);
        try{
            
         if(first_recrd_name == 'location__c' && second_recrd_name == 'Asset__c'){
            asset__c ast_obj = new asset__c();
            ast_obj.id = second_recrd_id;
            ast_obj.Location__c = first_recrd_id;
            update ast_obj;
            return 'Asset Updated';
        }else if(first_recrd_name == 'location__c' && second_recrd_name == 'location__c'){
            if(first_recrd_id == second_recrd_id){
                return 'Same Location'; 
            }
            location__c parent_loc_obj = [select id,name,Type__c from location__c where id=:first_recrd_id];
            location__c child_loc_obj = [select id,name,Type__c from location__c where id=:second_recrd_id];    
            if((child_loc_obj.Type__c == 'Pallet') && (parent_loc_obj.Type__c =='Lane' || parent_loc_obj.Type__c =='Station')){
                location__c loc_obj = new location__c();
                loc_obj.id = second_recrd_id;
                loc_obj.Parent_Location__c = first_recrd_id;
                update loc_obj;
                return 'Location Updated'; 
            }else if((child_loc_obj.Type__c == 'Station') && (parent_loc_obj.Type__c =='Warehouse')){
                location__c loc_obj = new location__c();
                loc_obj.id = second_recrd_id;
                loc_obj.Parent_Location__c = first_recrd_id;
                update loc_obj;
                return 'Location Updated'; 
            }else if((child_loc_obj.Type__c == 'Lane') && (parent_loc_obj.Type__c =='Warehouse')){
                location__c loc_obj = new location__c();
                loc_obj.id = second_recrd_id;
                loc_obj.Parent_Location__c = first_recrd_id;
                update loc_obj;
                return 'Location Updated'; 
            }else if((child_loc_obj.Type__c == 'Box') && (parent_loc_obj.Type__c =='pallet' || parent_loc_obj.Type__c =='Shelf' || parent_loc_obj.Type__c =='Lane' ||parent_loc_obj.Type__c =='Station')){
                location__c loc_obj = new location__c();
                loc_obj.id = second_recrd_id;
                loc_obj.Parent_Location__c = first_recrd_id;
                update loc_obj;
                return 'Location Updated'; 
            }else{
                return 'Location Hierachy Violation';
            }          
            
        }
    
        return 'error';
    }
    catch(Exception e){
        System.debug('Exception msg :: ' + e.getMessage());
        return e.getMessage();  
        }
    }
    
}