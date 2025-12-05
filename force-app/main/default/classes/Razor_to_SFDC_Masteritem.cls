@RestResource(urlMapping='/Razor2SFDCMasteritem/*')
Global class Razor_to_SFDC_Masteritem {
    @HttpPost
    global static String doPost() {
        list<MasterItem_details_wrap> return_to_razor =new list<MasterItem_details_wrap>();
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body ;
        try{
            set<string> category_set = new set<string>();
            map<String,string> map_asset_razor_id =new map<String,String>();
            set<string> manufacturer_set = new set<string>();  
            set<string> Master_item_name = new set<string>(); 
            map<string,id> category_map = new map<string,id>();
            map<string,id> manufacturer_map = new map<string,id>();
            list<Master_Item__c> master_list = new list<Master_Item__c>();
            
            if (requestString!=null){
                system.debug('requestString '+requestString);
                Razor_to_SFDC_Masteritem_Parser data_from_razor = Razor_to_SFDC_Masteritem_Parser.parse(requestString);
                for(Razor_to_SFDC_Masteritem_Parser.Master_Item mi_data:data_from_razor.Master_Item){
                    category_set.add(mi_data.Category_config);
                    manufacturer_set.add(mi_data.Manufacturer); 
                    Master_item_name.add(mi_data.Item_Number);
                }
                system.debug('category_set '+category_set);
                system.debug('manufacturer_set '+manufacturer_set);
                system.debug('Master_item_name '+Master_item_name);
                Map<string,Master_Item__c> Map_Master_item =new map<String,Master_Item__c>();
                for(Master_Item__c mast:[Select id,Part_Number_Manufacturer__c,Razor_Id__c from Master_Item__c where Part_Number_Manufacturer__c in:Master_item_name]){
                    Map_Master_item.put(mast.Part_Number_Manufacturer__c,mast);
                }
                system.debug('Map_Master_item'+Map_Master_item);
                list<Manufacturer__c> manufacture_list = [select id,name from Manufacturer__c where name in:manufacturer_set];
                for(Manufacturer__c manf:manufacture_list){
                    manufacturer_map.put(manf.name,manf.id);
                }
                system.debug('manufacturer_map'+manufacturer_map);
                list<Cat_Subcat_Config__c> category_list = [select id,name from Cat_Subcat_Config__c where name in:category_set];
                for(Cat_Subcat_Config__c catg:category_list){
                    category_map.put(catg.name,catg.id); 
                }
                system.debug('category_map'+category_map);
                map<string,string> map_razor_MI =new map<string,string>();
                for(Razor_to_SFDC_Masteritem_Parser.Master_Item mi_data:data_from_razor.Master_Item){
                    Master_Item__c mi_obj = new Master_Item__c();
                    map_razor_MI.put(mi_data.razor_id,mi_data.Item_Number);
                    map_razor_MI.put(mi_data.Item_Number.touppercase(),mi_data.razor_id);
                    mi_data.Default_Disposition = 'Razor Generated'; 
                    mi_obj.Default_Disposition__c = mi_data.Default_Disposition;
                    //      mi_obj.Manufacturer__c = mi_data.Manufacturer;
                    mi_obj.Part_Number_Manufacturer__c = mi_data.Item_Number.touppercase();
                    mi_obj.Category_Config__c =category_map.containskey(mi_data.Category_config)?category_map.get(mi_data.Category_config):null;
                    mi_obj.Create_Source__c = 'Razor';
                    mi_obj.Manufacturers__c = manufacturer_map.get(mi_data.Manufacturer);
                    mi_obj.Razor_Id__c =mi_data.razor_id;
                    master_list.add(mi_obj);                  
                }
                list<Master_Item__c>Masteritem_to_be_updated =new list<Master_Item__c>();
                list<Master_Item__c>Masteritem_to_be_failed =new list<Master_Item__c>();
                system.debug('master_list '+master_list);
                if(!master_list.isEmpty()){
                    system.debug('insert hona chhaye');
                    system.debug('master_list '+master_list);
                    for(Master_Item__c mas:master_list){
                        if(mas.Category_Config__c!=null && mas.Manufacturers__c !=null ){
                            if(!Map_Master_item.containskey(mas.Part_Number_Manufacturer__c)){
                            	Masteritem_to_be_updated.add(mas);
                            }else{
                                mas.id=(Map_Master_item.get(mas.Part_Number_Manufacturer__c).id);
                                Masteritem_to_be_updated.add(mas);
                            }
                        }else{
                             Masteritem_to_be_failed.add(mas);       
                        }
                    }
                    List<Database.upsertResult> uResults =new List<Database.upsertResult>();
                    RecursiveTriggerHandler.skip_all_masteritem_trigger =true;
                    uResults.addAll(Database.upsert(Masteritem_to_be_updated,false));
                    set<Id>Set_mast_id =new Set<Id>();
                    for(Database.upsertResult result: uResults){
                        Set_mast_id.add(result.getId());
                    }
                    list<Master_Item__c> master_list_for_return =[Select id,Name,Razor_Id__c From Master_Item__c where id in:Set_mast_id];
                    for(Master_Item__c result:master_list_for_return){
                        map_asset_razor_id.put(result.id,result.Razor_Id__c);
                    }
                    integer i =-1;
                    integer j =-1;
                    list<string> list_mi_name =new list<string>();
                    for(Database.upsertResult result: uResults){
                        j++;
                        if(!result.isSuccess()){
                            sobject obj = Masteritem_to_be_updated[j];
                           list_mi_name.add(map_razor_MI.get((string)obj.get('Razor_Id__c')));
                            system.debug(list_mi_name);
                        }
                    }
                    list<Master_Item__c> master_list_duplicate =[select id,Part_Number_Manufacturer__c from Master_Item__c
                                                                where Part_Number_Manufacturer__c in:list_mi_name];
                    map<string,id> map_razor_id_salesforce_id =new map<string,id>();
                    for(Master_Item__c mas:master_list_duplicate){
                        system.debug(mas);
                        system.debug(map_razor_MI);
                        map_razor_id_salesforce_id.put(map_razor_MI.get(mas.Part_Number_Manufacturer__c),mas.id);
                        system.debug(map_razor_id_salesforce_id);
                        system.debug(map_razor_MI.get(mas.Part_Number_Manufacturer__c));
                    }
                    for(Database.upsertResult result: uResults){
                        i++;
                        MasterItem_details_wrap to_razor_obj =new MasterItem_details_wrap();
                        if (result.isSuccess() && result.isCreated()){
                            to_razor_obj.Record_id=result.Id;
                            
                            to_razor_obj.Object_name='masterItem';
                            
                            to_razor_obj.Razor_id=map_asset_razor_id.containskey(result.Id)?
                                map_asset_razor_id.get(result.getId()):' ';
                            to_razor_obj.Status ='Created';
                        }
                        else if(result.isSuccess() && !result.isCreated()){
                            to_razor_obj.Record_id=result.Id;
                            to_razor_obj.Object_name='masterItem';
                            to_razor_obj.Razor_id=map_asset_razor_id.containskey(result.Id)?
                                map_asset_razor_id.get(result.getId()):' ';
                            to_razor_obj.Status ='Updated';
                        }else{
                            system.debug('list_sObject -- '+Masteritem_to_be_updated.size()+'--  i--' +result);
                            
                            sobject obj = Masteritem_to_be_updated[i];
                            system.debug('obj.getSObjectType()'+obj.getSObjectType());
                            to_razor_obj.Record_id=map_razor_id_salesforce_id.containskey((string)obj.get('Razor_Id__c'))?map_razor_id_salesforce_id.get((string)obj.get('Razor_Id__c')):'';
                            to_razor_obj.Razor_id=(string)obj.get('Razor_Id__c');
                            to_razor_obj.Status ='NA';
                            to_razor_obj.Object_name='masterItem';
                            to_razor_obj.error=result.errors[0].message;
                            
                        }
                        return_to_razor.add(to_razor_obj);
                        }
                    for(Master_Item__c mas:Masteritem_to_be_failed){
                        MasterItem_details_wrap to_razor_obj =new MasterItem_details_wrap();
                        to_razor_obj.Object_name='masterItem';
                        if(Map_Master_item.containskey(mas.Part_Number_Manufacturer__c)){
                            to_razor_obj.Record_id=Map_Master_item.get(mas.Part_Number_Manufacturer__c).id;
                            to_razor_obj.Razor_id=Map_Master_item.get(mas.Part_Number_Manufacturer__c).Razor_Id__c;
                            to_razor_obj.Status ='Updated';
                        }
                
                        if(mas.Category_Config__c==null){
                            to_razor_obj.Razor_id=mas.Razor_Id__c;
                            to_razor_obj.Status ='NA';
                        	to_razor_obj.error='Category not found';
                        }else if(mas.Manufacturers__c==null){
                            to_razor_obj.Razor_id=mas.Razor_Id__c;
                            to_razor_obj.Status ='NA';
                            to_razor_obj.error='Manufacturer not found';
                        }
                        return_to_razor.add(to_razor_obj);
                    }
                        return JSON.serialize(return_to_razor);
                    }
                    return JSON.serialize(return_to_razor);
                    
                } 
            }catch(DmlException e){
                return JSON.serialize(return_to_razor);
            }
            return JSON.serialize(return_to_razor);
            
        }
        public class MasterItem_details_wrap{
            public string Object_name{get; set;}
            public String Record_id{get; set;}
            public String Razor_id{get; set;}
            public String Status{get; set;}
            public String error{get; set;} 
        }
    
     
    @HttpGet
    global static string getItem(){
        list<master_item__c> master_list = new list<master_item__c>();
        list<get_MasterItem_details_wrap> master_wrap_list = new list<get_MasterItem_details_wrap>();
        
        RestRequest req = RestContext.request;
        RestResponse res = new RestResponse();
        RestContext.response = res;
        String dt = req.requestURI.substring(req.requestURI.lastIndexOf('_')+1).replaceAll('T',' ');
        system.debug('dt----'+dt);
        DateTime Start_date_rzr;
        if(!dt.contains('Razor2SFDCMasteritem')){
            Start_date_rzr = DateTime.valueOf(dt);
        }
        String dt1 = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1).replaceAll('T',' ');
        DateTime End_date_rzr = DateTime.valueOf(dt1);
        try{
            set<id> sales_user_id = new set<id>();
          /*
                list<User> user_list = [select id, name,Profile.UserLicense.Name
                                       from user];
                for(User usr:user_list){
                    if(usr.name != 'Razor Site Guest User' && usr.Profile.UserLicense.Name !='Customer Community Plus' && usr.Profile.UserLicense.Name !='Customer Community'){
                    sales_user_id.add(usr.id);
                    }
                }
*/
                if(Start_date_rzr!=null){
                   master_list = [SELECT Id,name,Razor_Id__c,Category_Config__r.name,Default_Disposition__c,Part_Number_Manufacturer__c,Manufacturers__r.name FROM master_item__c where  createddate >:End_date_rzr And createddate<=:Start_date_rzr and MasterItem_to_Razor_not_Restricted__c=true];  
                }else{
                    master_list = [SELECT Id,name,Razor_Id__c,Category_Config__r.name,Default_Disposition__c,Part_Number_Manufacturer__c,Manufacturers__r.name FROM master_item__c where createddate >:End_date_rzr and MasterItem_to_Razor_not_Restricted__c=true]; 
                }
               
            for(master_item__c mi_obj:master_list){
                get_MasterItem_details_wrap wrap_obj = new get_MasterItem_details_wrap();
                wrap_obj.Master_item_name = mi_obj.name;
                wrap_obj.Master_item_id = mi_obj.id;
                wrap_obj.Master_item_razor_id = mi_obj.Razor_Id__c;
                wrap_obj.category_name = mi_obj.Category_Config__r.name;
                wrap_obj.Master_item_disposition = mi_obj.Default_Disposition__c;
                wrap_obj.manufacturer_name = mi_obj.Manufacturers__r.name;
                wrap_obj.Part_number = mi_obj.Part_Number_Manufacturer__c;
                master_wrap_list.add(wrap_obj);
            }
              
            
             return JSON.serialize(master_wrap_list);
      } catch(Exception e){
            System.debug('Error:  ' + e.getMessage());
            return e.getMessage();
        }
    }
    public class get_MasterItem_details_wrap{
        public string Master_item_name{get; set;}
        public String Master_item_id{get; set;}
        public String Master_item_razor_id{get; set;}
        public String category_name{get; set;}
        public String Master_item_disposition{get; set;}
        public String manufacturer_name{get; set;}
        public String Part_number{get; set;} 
    }
 
    }