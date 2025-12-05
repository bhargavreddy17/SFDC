public class cycle_count_tool_cntrl {
    @AuraEnabled
    public static list<Asset__c> asset_detail( Id assetRecordId ) {
        list<Asset__c> asset_list=[select id,name,LocationName__c
                                   ,Location__c
                                   ,Serial_Number__c
                                   ,Asset_Stage__c 
                                   from asset__c 
                                   where Id =:assetRecordId];
        return asset_list;
    }    
    @AuraEnabled
    public static list<asset_lwc_csv> get_final_list_Assets( list<Id> assetId_in_loc,list<Id> assetId_not_in_loc,id location_id ) {
        list<asset_lwc_csv> list_to_lwc =new list<asset_lwc_csv>();
        list<Asset__c> list_of_asset =new list<Asset__c>();
        List<Location__c> location =[select id,Name from Location__c where Name like 'Not Found%'];
        map<string,Location__c> map_location =new map<String,Location__c>();
        for(Location__c loc:location){
            if(loc.name=='NOT FOUND'){
                map_location.put(loc.name,loc);
            }else {
                string state_name =loc.name.right(loc.name.length()-10);
                system.debug('state_name '+state_name);
                map_location.put(state_name,loc);
            }
           
        }
        Location__C selected_loction =[select id,Name from Location__c where id =:location_id];
        list<Asset__c> asset_list_loc=[select id,name,LocationName__c
                                       ,Location__c
                                       ,Serial_Number__c
                                       ,Asset_Stage__c 
                                       from asset__c 
                                       where Location__c =:location_id];
        for(id astid:assetId_not_in_loc){
            Asset__c asset_obj =new Asset__c();
			asset_obj.id= astid;
			asset_obj.Location__c= location_id;
            asset_obj.LocationName__c = selected_loction.name;
            list_of_asset.add(asset_obj);
            
        }
        map<Id,Id> asset_id_map =new map<Id,Id>();
        for(id astid:assetId_in_loc){
            asset_id_map.put(astid,astid);
        }
        map<String,String> Map_locations_not_in_loc1 =new map<String,String>();
        set<id> Set_of_loc1 =new set<id>();
        for(Asset__c ast:asset_list_loc){
            Set_of_loc1.add(ast.Location__c);
        }
        list<Location__c> list_loc1 =[Select id, Name from Location__c where id in:Set_of_loc1];
        for(Location__c loc:list_loc1){
            Map_locations_not_in_loc1.put(loc.id,loc.Name);
        }
        for(Asset__c ast:asset_list_loc){
            asset_lwc_csv alc =new asset_lwc_csv();
            if(asset_id_map.containskey(ast.id)){
            alc.asset_id =ast.id;
            alc.asset_name=ast.name;
            alc.asset_location=Map_locations_not_in_loc1.get(ast.Location__c);
            alc.asset_stage=ast.Asset_Stage__c;
            alc.asset_status='At Location';
            }else{
            Asset__c asset_obj =new Asset__c();
			asset_obj.id= ast.id;
            string state_name='';
            if(ast.LocationName__c!=''){
            	state_name =selected_loction.name.right(selected_loction.name.length()-(selected_loction.name.length()-2));
            }else{
                state_name ='NOT FOUND';
            }
            system.debug('state_name at 64'+selected_loction.name);    
			asset_obj.Location__c= map_location.get(state_name).id;
            asset_obj.LocationName__c =map_location.get(state_name).Name;
            list_of_asset.add(asset_obj);
            alc.asset_id =ast.id;
            alc.asset_name=ast.name;
            alc.asset_location=Map_locations_not_in_loc1.get(ast.Location__c);
            alc.asset_stage=ast.Asset_Stage__c;
            alc.asset_status='Not Found-'+state_name;  
            }
            list_to_lwc.add(alc);
        }
        list<Asset__c> asset_list_not_in_loc=[select id,name,LocationName__c
                                              ,Location__c
                                              ,Serial_Number__c
                                              ,Asset_Stage__c 
                                              from asset__c 
                                              where Id in:assetId_not_in_loc];
        map<String,String> Map_locations_not_in_loc =new map<String,String>();
        set<id> Set_of_loc =new set<id>();
        for(Asset__c ast:asset_list_not_in_loc){
            Set_of_loc.add(ast.Location__c);
        }
        list<Location__c> list_loc =[Select id, Name from Location__c where id in:Set_of_loc];
        for(Location__c loc:list_loc){
            Map_locations_not_in_loc.put(loc.id,loc.Name);
        }
        for(Asset__c ast:asset_list_not_in_loc){
            asset_lwc_csv alc =new asset_lwc_csv();
            alc.asset_id =ast.id;
            alc.asset_name=ast.name;
            alc.asset_location=Map_locations_not_in_loc.get(ast.Location__c);
            alc.asset_stage=ast.Asset_Stage__c;
            alc.asset_status='At Different Location';
            list_to_lwc.add(alc);
        }
        RecursiveTriggerHandler.skip_all_asset_trigger =true;
        update list_of_asset;
        return list_to_lwc;
    }
    public class asset_lwc_csv{
        @AuraEnabled public String asset_id {get; set;}
        @AuraEnabled public String asset_name {get; set;}
        @AuraEnabled public String asset_location {get; set;}
        @AuraEnabled public String asset_stage {get; set;}
        @AuraEnabled public String asset_status {get; set;}
    }
}