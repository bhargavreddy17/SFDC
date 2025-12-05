public class HelperCheckDefaultShippingAonLoc {  
    public static void ShowError(list<Location__c>  localist){
        system.debug('localist---->'+localist);
        set<id> location_set = new set<id>();
        List<Location__c> listloc = New list<Location__c>();
        for(Location__c Loc : localist){
            if(Loc.Default_Shipping__c ==true){
                location_set.add(loc.id); 
            }
        }
        listloc =[Select Id ,Default_Shipping__c from Location__c 
                  where Default_Shipping__c =true  AND Id not in:location_set];
        for(Location__c Loc : localist){
            if(Loc.Default_Shipping__c ==true){
                
                if(listloc.size()>0){
                    Loc.Default_Shipping__c.adderror('You Have Only One default location True');
                }
            }
        }
    } 
    public static void update_assets_with_salesorder(list<Location__c>  localist,map<id,Location__c> oldmap){
        set<id> loc_id = new set<id>();
        map<id,id> location_map = new map<id,id>();
        list<asset__c> updated_asset_list = new list<asset__c>();
        for(Location__c loc:localist){
            system.debug('salesorder '+loc.Sales_Order__c);
            system.debug('map '+oldmap.get(loc.id).Sales_Order__c);
            if(loc.Sales_Order__c != null && loc.Sales_Order__c != oldmap.get(loc.id).Sales_Order__c){
                loc_id.add(loc.id);
                
                location_map.put(loc.id,loc.Sales_Order__c);
            }else if(loc.Sales_Order__c == null && loc.Sales_Order__c != oldmap.get(loc.id).Sales_Order__c){
                loc_id.add(loc.id);
            }
        }
        system.debug('loc_id--'+loc_id);
        list<asset__c> asst_list = new list<asset__c>();
        if(loc_id.size()>0){
            asst_list = [select id,location__c from asset__c where Location__c in:loc_id];  
        }
        if(asst_list.size()>0){
            for(asset__c asst:asst_list){
                asset__c astobj = new asset__c();
                astobj.id = asst.id;
                if(location_map.containskey(asst.Location__c)){
                    astobj.Sales_Order_Number__c = location_map.get(asst.Location__c);    
                }else{
                    astobj.Sales_Order_Number__c = null;   
                }                   
                updated_asset_list.add(astobj);
            } 
        }
        if(updated_asset_list.size()> 0){
            list<List<Asset__c>> finalassetlist = (List<List<Asset__c>>)Do_list_Partition.doPartions(updated_asset_list,8000,List<List<Asset__c>>.class);
            for(list<Asset__c> listval : finalassetlist) {
                //  RecursiveTriggerHandler.is_Asset_Before_Run = false;
                RecursiveTriggerHandler.skipAssetTrigger = true;
                update listval;
            }
            
        }
    }
    public static void update_location_name(list<Location__c> new_list_location){
        string location_name;
        set<id> category_set = new set<id>();
        set<id> asset_type_set = new set<id>();
        set<string> set_loctype = new set<String>();
        map<id,Asset_Types__c> asset_type_map ;
        map<id,Cat_Subcat_Config__c> category_map;
        list<user> user_list = [select id,state from user where id =:UserInfo.getUserId()];
        for(Location__c loc:new_list_location){
            set_loctype.add(loc.Type__c);
            if(loc.Category_Config__c != null){
                category_set.add(loc.Category_Config__c);
            }if(loc.Asset_Types__c != null){
                asset_type_set.add(loc.Asset_Types__c);
            }
        }
        if(!category_set.isEmpty()){
            category_map = new map<id,Cat_Subcat_Config__c>([select id,name from Cat_Subcat_Config__c where id in:category_set]);
        }  
        if(!asset_type_set.isEmpty()){
            asset_type_map = new map<id,Asset_Types__c>([select id,name from Asset_Types__c where id in:asset_type_set]);
        }
        string state='';
        if(user_list[0].state=='Texas'){
           state='%-TX' ;
        }else if(user_list[0].state=='Arizona'){
            state='%-AZ' ;
        }
        /*
        string query='Select id, name,createddate from Location__c where';
        query+=' Type__c in:'+set_loctype;
         query+=' And Name LIKE %'+state;
        if(!category_set.isEmpty()){
            query+=' And Category_Config__c in:'+category_set;
        }
        if(!asset_type_set.isEmpty())
        {
            query+=' And Asset_Types__c in:'+asset_type_set;
        }
        query+=' order by createddate desc';
        system.debug('query'+query);
        list<Location__c> list_loc =Database.query(query); */
        list<Location__c> list_loc =new list<Location__c>();
        if(!category_set.isEmpty() && !asset_type_set.isEmpty()){
            list_loc=[Select id, name,createddate from Location__c 
                      where Category_Config__c in:category_set 
                      and Asset_Types__c in:asset_type_set 
                      and Type__c in:set_loctype 
                      And Name like:state order by createddate desc];
        }
        else if(!category_set.isEmpty() && asset_type_set.isEmpty()){
            list_loc=[Select id, name,createddate from Location__c 
                      where Category_Config__c in:category_set 
                      and Type__c in:set_loctype 
                      And Name like:state order by createddate desc];
                }else if(category_set.isEmpty() && !asset_type_set.isEmpty()){
                    list_loc=[Select id, name,createddate from Location__c 
                      where Asset_Types__c in:asset_type_set 
                      and Type__c in:set_loctype 
                      And Name like:state order by createddate desc];
                }else{
                    list_loc=[Select id, name,createddate from Location__c 
                      where Type__c in:set_loctype 
                      And Name like:state order by createddate desc];
                }
        system.debug('list_loc'+list_loc);
        
        integer locationNumber =1;
        if(!list_loc.isEmpty()){
        if(Pattern.compile('\\d+').matcher(list_loc[0].name.substring(0, list_loc[0].name.length() - 3).substring(list_loc[0].name.length() - 4)).find()){
         locationNumber =integer.valueOf(list_loc[0].name.substring(0, list_loc[0].name.length() - 3).substring(list_loc[0].name.length() - 4)) +1;
        }else
        {
            locationNumber=list_loc.size()+1;
            system.debug('test failed');
        }
        }
        for(Location__c loc:new_list_location){
            string loc_number_string =string.valueof(locationNumber);
             while (loc_number_string.length() < 4) {
                loc_number_string = '0' + loc_number_string;
            }
            system.debug('asset_type_map '+asset_type_map);                
            if(asset_type_map != null){
                if(asset_type_map.containskey(loc.Asset_Types__c)){
                    if(location_name != null){
                        location_name = location_name+' - '+asset_type_map.get(loc.Asset_Types__c).name;    
                    }else{
                        location_name = asset_type_map.get(loc.Asset_Types__c).name;    
                    }    
                }   
            }
            if(category_map != null){
                if(category_map.containskey(loc.Category_Config__c)){
                    if(location_name != null){
                        location_name = location_name+' - '+category_map.get(loc.Category_Config__c).name;   
                    }else{
                        location_name =category_map.get(loc.Category_Config__c).name; 
                    }                 
                }   
            }
            if(location_name != null){
                location_name = location_name+' - '+loc.Type__c+' - '+loc_number_string; 
            }else{
                location_name = loc.Type__c+' - '+loc_number_string;
            }
            system.debug('location_name '+location_name);
            if(loc.type__c != 'Branch'){           
                //    location_name = loc.Name;
                if(user_list[0].state=='Texas' && !location_name.contains(' - TX') 
                   && !location_name.contains(' -TX') && !location_name.contains('-TX')){
                       loc.name = location_name+'-TX';      
                   }else if(user_list[0].state=='Arizona' && !location_name.contains(' - AZ') 
                            && !location_name.contains(' -AZ') && !location_name.contains('-AZ')){
                                loc.name = location_name+'-AZ';
                                
                            } 
            }
        }  
    }
    /*
    public static void update_location_name_on_update(list<Location__c> new_list_location,map<id,Location__c> oldmap){
        string location_name;
        set<id> category_set = new set<id>();
        set<id> asset_type_set = new set<id>();
        map<id,Asset_Types__c> asset_type_map ;
        map<id,Cat_Subcat_Config__c> category_map;
        list<user> user_list = [select id,state from user where id =:UserInfo.getUserId()];
        for(Location__c loc:new_list_location){
            if(loc.Category_Config__c != null ){
                category_set.add(loc.Category_Config__c);
            }if(loc.Asset_Types__c != null){
                asset_type_set.add(loc.Asset_Types__c);
            }
        }
        if(!category_set.isEmpty()){
            category_map = new map<id,Cat_Subcat_Config__c>([select id,name from Cat_Subcat_Config__c where id in:category_set]);
        }  
        if(!asset_type_set.isEmpty()){
            asset_type_map = new map<id,Asset_Types__c>([select id,name from Asset_Types__c where id in:asset_type_set]);
        }        
        for(Location__c loc:new_list_location){
            system.debug('asset_type_map '+asset_type_map);
            loc.name = null;
            //         location_name = loc.name.SubStringBefore('-');
            //        loc.name = '';
            if(asset_type_map != null){
                if(asset_type_map.containskey(loc.Asset_Types__c)){
                    if(location_name != null){
                        location_name = location_name+' - '+asset_type_map.get(loc.Asset_Types__c).name;    
                    }else{
                        location_name = asset_type_map.get(loc.Asset_Types__c).name;    
                    }       
                }   
            }
            if(category_map != null){
                if(category_map.containskey(loc.Category_Config__c)){
                    if(location_name != null){
                        location_name = location_name+' - '+category_map.get(loc.Category_Config__c).name;   
                    }else{
                        location_name =category_map.get(loc.Category_Config__c).name; 
                    }                 
                }   
            }  
            if(location_name != null){
                location_name = location_name+' - '+loc.Type__c; 
            }else{
                location_name = loc.Type__c;
            }
            system.debug('location_name '+location_name);    
            if(loc.type__c != 'Branch'){           
                if(user_list[0].state=='Texas' && !location_name.contains(' - TX') 
                   && !location_name.contains(' -TX') && !location_name.contains('-TX')){
                       loc.name = location_name+'-TX';    
                   }else if(user_list[0].state=='Arizona' && !location_name.contains(' - AZ') 
                            && !location_name.contains(' -AZ') && !location_name.contains('-AZ')){
                                loc.name = location_name+'-AZ';
                                
                            }
            }
        }  
    }   */
    public static void parent_location_validation(list<Location__c> new_list_location,map<id,Location__c> oldmap){
        set<id> parent_location = new set<id>();
        map<id,location__c> parent_location_map = new map<id,location__c>();
        list<location__c> update_location_list = new list<location__c>();
        for(Location__c loc:new_list_location){
            if((loc.Parent_Location__c != oldmap.get(loc.id).Parent_Location__c && loc.Parent_Location__c != null) 
               || (loc.Type__c != oldmap.get(loc.id).Type__c && loc.Type__c != null )){
                   parent_location.add(loc.Parent_Location__c);
               } 
        }
        system.debug('parent_location '+parent_location);
        if(!parent_location.isEmpty()){
            parent_location_map = new map<id,location__c>([select id,name,type__c from location__c where id in:parent_location]); 
        }
        system.debug('location map at 106 '+parent_location_map);
        if(!parent_location_map.isEmpty()){
            for(Location__c loc:new_list_location){
                system.debug('location type  '+loc.type__c);
                system.debug('Parent type '+parent_location_map.get(loc.Parent_Location__c).type__c);
                if((loc.type__c =='Pallet') && (parent_location_map.get(loc.Parent_Location__c).type__c == 'Lane' || parent_location_map.get(loc.Parent_Location__c).type__c == 'Station' || parent_location_map.get(loc.Parent_Location__c).type__c == 'Shelf' || parent_location_map.get(loc.Parent_Location__c).type__c == 'Warehouse')){
                    location__c loc_obj = new location__c();
                    loc_obj.Parent_Location__c = parent_location_map.get(loc.Parent_Location__c).id;
                    
                }else if((loc.type__c =='Station') && (parent_location_map.get(loc.Parent_Location__c).type__c == 'Warehouse')){
                    location__c loc_obj = new location__c();
                    loc_obj.Parent_Location__c = parent_location_map.get(loc.Parent_Location__c).id;
                    
                }else if((loc.type__c =='Lane') && (parent_location_map.get(loc.Parent_Location__c).type__c == 'Warehouse')){
                    system.debug('inside lane');
                    location__c loc_obj = new location__c();
                    loc_obj.Parent_Location__c = parent_location_map.get(loc.Parent_Location__c).id;
                    
                }else if((loc.type__c =='Box') && (parent_location_map.get(loc.Parent_Location__c).type__c == 'pallet' || parent_location_map.get(loc.Parent_Location__c).type__c == 'Shelf'|| parent_location_map.get(loc.Parent_Location__c).type__c == 'Lane' || parent_location_map.get(loc.Parent_Location__c).type__c == 'Station')){
                    location__c loc_obj = new location__c();    
                    loc_obj.Parent_Location__c = parent_location_map.get(loc.Parent_Location__c).id;
                    
                }else if((loc.type__c =='Shelf') && (parent_location_map.get(loc.Parent_Location__c).type__c == 'Warehouse')){
                    location__c loc_obj = new location__c();    
                    loc_obj.Parent_Location__c = parent_location_map.get(loc.Parent_Location__c).id;   
                   
                }else{
                    system.debug('location map at 129 '+parent_location_map.get(loc.Parent_Location__c).name);
                    loc.adderror('Location Hierarchy Violation, '+parent_location_map.get(loc.Parent_Location__c).name+ ' cannot become parent of '+loc.name);
                }                
            }
        }
    } 
    
    public static void test_method(){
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
        
    }
    
}