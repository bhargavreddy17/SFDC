@RestResource(urlMapping='/Hard_drive_erasure/*') 
global class Hard_drive_erasure_cntrl {
    
    @HttpPost
    global static string doPost(){
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        system.debug('requestString '+requestString);
        string result ='';
        if(requestString!=null && requestString.length() <10000000){
            Hard_drive_erasure_cntrl_parser Asset_detail= Hard_drive_erasure_cntrl_parser.parse(requestString);
            set<String> Asset_serialnumber_set =new set<String>();
            set<id> set_asset_id = new set<id>();
            set<id> set_asset_id_to_update = new set<id>();
            map<String,string> Asset_map =new map<String,string>(); 
            map<String,string> erasure_status_map =new map<String,string>(); 
            map<String,string> erasure_date_map =new map<String,string>();
            map<id,asset__c> asset_old_map = new map<id,asset__c>();
            list<asset__c> asset_new_list = new list<asset__c>();
            list<Asset_Data_Destruction__c> data_destruction_list_insert = new list<Asset_Data_Destruction__c>();
            list<Asset_Data_Destruction__c> data_destruction_list_update = new list<Asset_Data_Destruction__c>();
            list<wrapped_result> wrapper_result_list = new list<wrapped_result>();
            list<asset__c> updated_astlist = new list<asset__c>();
            map<id,id> data_destruction_map =new map<id,id>();
            map<string,string> serial_number_map =new map<string,string>();
            string erasure_status = '';
            datetime erasure_date ;
            datetime final_erasure_date;
            for(Hard_drive_erasure_cntrl_parser.Asset json_obj :Asset_detail.Asset){
                Asset_serialnumber_set.add(json_obj.Serial_Number);
                erasure_status_map.put(json_obj.Serial_Number,json_obj.Erasure_status);
                erasure_date_map.put(json_obj.Serial_Number+json_obj.Erasure_status,json_obj.Erasure_date);     
                
            }
            system.debug('Asset_serialnumber_set '+Asset_serialnumber_set);
            system.debug('erasure_date_map '+erasure_date_map);
            system.debug('erasure_status_map '+erasure_status_map);
            list<Asset__c> asset_list = [select id,name,lot_no__c,serial_number__c,ownerid,Category_Config__r.name from asset__c where serial_number__c in :Asset_serialnumber_set];
            for(asset__c ast:asset_list){
                serial_number_map.put(ast.serial_number__c,ast.serial_number__c);
                set_asset_id.add(ast.id);
            }

            system.debug('set_asset_id '+set_asset_id);
            
            list<Asset_Data_Destruction__c> data_des_obj = [select id,name,Asset__c from Asset_Data_Destruction__c where Asset__c in :set_asset_id];
            for(Asset_Data_Destruction__c asdd:data_des_obj){
                data_destruction_map.put(asdd.Asset__c,asdd.Asset__c);
            }
            
            if(!asset_list.isEmpty()){
                for(asset__c ast:asset_list){
                    
                    wrapped_result wrap_obj = new wrapped_result();  
                    
                    if(ast.Category_Config__r.name != 'Component - Hard Drive'){
                        
                        wrap_obj.Asset_id = ast.id;
                        wrap_obj.Erasure_status = '';
                        wrap_obj.Erasure_method = '';
                        wrap_obj.HDD_serial_number = ast.serial_number__c;
                        wrap_obj.Status = 'NOT PROCESSED';
                        wrap_obj.Failure_reason = 'Current Serial Number does not belongs to Hard Drive';
                        wrapper_result_list.add(wrap_obj);
        
                        
                    }else{
                        if(data_destruction_map.containskey(ast.id)){
                            wrap_obj.Asset_id = ast.id;
                            wrap_obj.Erasure_status = '';
                            wrap_obj.Erasure_method = '';
                            wrap_obj.HDD_serial_number = ast.serial_number__c;
                            wrap_obj.Status = 'NOT PROCESSED';
                            wrap_obj.Failure_reason = 'Current Serial Number Hard Drive already has a Data Destruction ';
                            wrapper_result_list.add(wrap_obj);
                            
                        }else{
                            if(erasure_status_map.get(ast.serial_number__c) == 'Failure'){
                                Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
                                Asdd.Asset__c=ast.Id;
                                Asdd.Erasure_Status__c='Success';
                                Asdd.Erasure_Method__c = 'Destroyed';
                                Asdd.HDDSerialNo__c=ast.serial_number__c;
                                Asdd.Erasure_Date__c= Datetime.parse(erasure_date_map.get(ast.serial_number__c+erasure_status_map.get(ast.serial_number__c)));               
                                Asdd.Lot_No__c=ast.Lot_No__c;
                                Asdd.Destruction__c = 'Shred';
                                Asdd.Tested_By__c=Label.Hard_Drive_Tested_By;
                                Asdd.Created_Source__c = 'Dot Net Drive Erasure';
                                data_destruction_list_insert.add(asdd);
                  
                            }else if(erasure_status_map.get(ast.serial_number__c) == 'Success'){
                                Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
                                Asdd.Asset__c=ast.Id;
                                Asdd.Erasure_Status__c='Success';
                                Asdd.Erasure_Method__c = 'NIST 800-88 Clear';
                                Asdd.HDDSerialNo__c=ast.serial_number__c;
                                Asdd.Erasure_Date__c= Datetime.parse(erasure_date_map.get(ast.serial_number__c+erasure_status_map.get(ast.serial_number__c)));               
                                Asdd.Lot_No__c=ast.Lot_No__c;
                                Asdd.Tested_By__c=Label.Hard_Drive_Tested_By;
                                Asdd.Created_Source__c = 'Dot Net Drive Erasure';
                                data_destruction_list_insert.add(asdd);
                            }
                          }
                        }                   
                }
                
            }
            
            for(Hard_drive_erasure_cntrl_parser.Asset json_obj :Asset_detail.Asset){
                wrapped_result wrap_obj = new wrapped_result();
                if(!serial_number_map.containskey(json_obj.Serial_Number)){
                        wrap_obj.Asset_id = '';
                        wrap_obj.Erasure_status = '';
                        wrap_obj.Erasure_method = '';
                        wrap_obj.HDD_serial_number = json_obj.Serial_Number;
                        wrap_obj.Status = 'NOT PROCESSED';
                        wrap_obj.Failure_reason = 'There is no asset with this serial number';
                        wrapper_result_list.add(wrap_obj);
                }
                   
                
            }
            
            if(!data_destruction_list_insert.isEmpty()){
                RecursiveTriggerHandler.skip_all_asset_trigger =true;
                insert data_destruction_list_insert;
                
                list<Asset_Data_Destruction__c> new_data_destruction_list = [select id,Asset__c,name,
                                                                             Erasure_Status__c,Erasure_Method__c,
                                                                             HDDSerialNo__c from Asset_Data_Destruction__c where id in:data_destruction_list_insert];
                for(Asset_Data_Destruction__c asdd :new_data_destruction_list){
                    set_asset_id_to_update.add(asdd.Asset__c); 
                    
                   Asset_Data_Destruction__c asdd_obj = new Asset_Data_Destruction__c();
                    asdd_obj.id = asdd.id;
                    asdd_obj.Erasure_Date__c = Datetime.parse(erasure_date_map.get(asdd.HDDSerialNo__c+erasure_status_map.get(asdd.HDDSerialNo__c)));
                    data_destruction_list_update.add(asdd_obj);
                    
                    wrapped_result wrap_obj = new wrapped_result(); 
                    wrap_obj.Asset_id = asdd.Asset__c;
                    wrap_obj.Erasure_status = asdd.Erasure_Status__c;
                    wrap_obj.Erasure_method = asdd.Erasure_Method__c;
                    wrap_obj.HDD_serial_number = asdd.HDDSerialNo__c;
                    wrap_obj.Status = 'SUCCESS';
                    wrap_obj.Failure_reason = '';
                    wrapper_result_list.add(wrap_obj);
                }
                
                list<string> defect_list = new list<string>();
                map<id,string> asset_defect_map = new map<id,string>();
                string asset = '';
                list<asset__c> astlist_to_be_updated = [select id,name,serial_number__c,defects__c,Category_Config__c from asset__c where id in:set_asset_id_to_update];
                
                
                for(asset__c ast:astlist_to_be_updated){
                    asset__c astobj = new asset__c();
                    astobj.id = ast.id;
                    astobj.In_Parent_Asset__c = false;
                    if(erasure_status_map.get(ast.serial_number__c) == 'Failure'){
                      astobj.Asset_Stage__c = 'Recycle';
                        if(ast.defects__c == null){
                         astobj.Defects__c = 'Failed Wipe';      
                        }else{
                         astobj.Defects__c = ast.Defects__c+';Failed Wipe';   
                        }
                       
                      asset_old_map.put(ast.id,ast);  
                    }else if(erasure_status_map.get(ast.serial_number__c) == 'Success'){
                      astobj.Asset_Stage__c = 'Resale';  
                    }
                    
                    updated_astlist.add(astobj);
                }
                
                if(!updated_astlist.isEmpty()){
                   RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update updated_astlist; 
                   asset_new_list = [select id,name,serial_number__c,defects__c,Category_Config__c from asset__c where id in:updated_astlist];
                   asset_trigger_cntrl_switch.create_asset_defect(asset_new_list,asset_old_map,'Update');
                }
                if(!data_destruction_list_update.isEmpty()){
                   RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update data_destruction_list_update; 
                }
            }
            return JSON.serialize(wrapper_result_list);
        }
        return 'NO JSON Found';
    }
    
    public class wrapped_result{
        public String Asset_id{get; set;}
        public String Erasure_status{get; set;}
        public String Erasure_method{get; set;}
        public String HDD_serial_number{get; set;}
        public String Status{get; set;}
        public String Failure_reason{get; set;}
        
    }
}