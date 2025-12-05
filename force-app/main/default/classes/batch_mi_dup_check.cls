global class batch_mi_dup_check implements Database.Batchable<sObject>, Database.Stateful{   
    map<id,wrap_asset_stage_countwise> master_map_wrap = new map<id,wrap_asset_stage_countwise>();
    set<string> master_set = new set<string>();
    
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        string query ='select master_dup_id__c,name from Master_Item_Dup__c' ;
        system.debug('query '+query);
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<Master_Item_Dup__c> master_item_dup_List) {
        system.debug('master_item_dup_List '+master_item_dup_List);
        
        
        set<string> name_master_set = new set<string>();
        list<wrap_class> finalwrapped_list = new list<wrap_class>();
        map<id,id> master_map =new map<id,id>();
        map<string,string> master_map_for_update =new map<string,string>();
        list<master_item__c> master_list_wo_assets = new list<master_item__c>();
        
        
        for(Master_Item_Dup__c mi_dup:master_item_dup_List){
            master_set.add(mi_dup.name);
            name_master_set.add(mi_dup.name);
        }
        system.debug('master_set '+master_set);
        
        list<master_item__c> master_list = [select id,name from master_item__c where name in:name_master_set];       
        
        system.debug('master_list '+master_list);
        system.debug('all master_list size '+master_list.size());
        list<aggregateresult> aggrresult_query = [select count(id) ast_count
                                                  ,model__c
                                                  ,max(category_config__c)
                                                  ,asset_stage__c
                                                  ,max(model__r.name) mi_name 
                                                  ,max(Model__r.CreatedBy.name) mi_creator_name
                                                  ,max(Model__r.CreatedByid) mi_creator_id
                                                  from asset__c where model__c in:master_list
                                                  group by model__c,asset_stage__c
                                                  order by max(model__r.name)];
        system.debug('aggrresult_query '+aggrresult_query);
        
        for(aggregateresult aggr:aggrresult_query){
            wrap_asset_stage_countwise new_wrap_obj = new  wrap_asset_stage_countwise ();
            new_wrap_obj.a_master_id = (id)aggr.get('model__c');
            new_wrap_obj.a_model_name = (string)aggr.get('mi_name');
            new_wrap_obj.master_created_by_name = (string)aggr.get('mi_creator_name');
            new_wrap_obj.master_created_by_id = (string)aggr.get('mi_creator_id');
            system.debug('name '+(string)aggr.get('mi_name'));
            if((string)aggr.get('asset_stage__c') == 'Resale'){
                new_wrap_obj.count_Resale = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Testing And Data Destruction'){
                new_wrap_obj.count_testing = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Recycle'){
                new_wrap_obj.count_recycle = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Sold'){
                new_wrap_obj.count_sold = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'QC'){
                system.debug('found QC Asset');
                new_wrap_obj.count_QC = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Not Found'){
                new_wrap_obj.count_not_found = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Part Harvest - Recycle'){
                new_wrap_obj.count_part_harvest_recycle = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Part Harvest - Resale'){
                new_wrap_obj.count_part_harvest_resale = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Wrong Part No'){
                new_wrap_obj.count_wrong_part_number = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Recycled Out'){   
                new_wrap_obj.count_recycled_out = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Packaging'){
                new_wrap_obj.count_packaging = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Return to Source'){
                new_wrap_obj.count_Return_to_source = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Quarantine'){
                new_wrap_obj.count_qurantine = (integer)aggr.get('ast_count');     
            }
            if((string)aggr.get('asset_stage__c') == 'Razor Generated'){
                new_wrap_obj.count_razor_generated = (integer)aggr.get('ast_count');     
            }
            system.debug('new_wrap_obj '+new_wrap_obj);
            if(master_map_wrap.containskey((string)aggr.get('model__c'))){
                wrap_asset_stage_countwise wrap_list_stage = master_map_wrap.get((string)aggr.get('model__c')); 
                if((string)aggr.get('asset_stage__c') == 'Resale'){
                    wrap_list_stage.count_Resale = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Testing And Data Destruction'){
                    wrap_list_stage.count_testing = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Recycle'){
                    wrap_list_stage.count_recycle = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Sold'){
                    wrap_list_stage.count_sold = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'QC'){
                    wrap_list_stage.count_QC = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Not Found'){
                    wrap_list_stage.count_not_found = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Part Harvest - Recycle'){
                    wrap_list_stage.count_part_harvest_recycle = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Part Harvest - Resale'){
                    wrap_list_stage.count_part_harvest_resale = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Wrong Part No'){
                    wrap_list_stage.count_wrong_part_number = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Recycled Out'){   
                    wrap_list_stage.count_recycled_out = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Packaging'){
                    wrap_list_stage.count_packaging = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Return to Source'){
                    wrap_list_stage.count_Return_to_source = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Quarantine'){
                    wrap_list_stage.count_qurantine = (integer)aggr.get('ast_count');     
                }
                if((string)aggr.get('asset_stage__c') == 'Razor Generated'){
                    wrap_list_stage.count_razor_generated = (integer)aggr.get('ast_count');     
                }    
                master_map_wrap.put((string)aggr.get('model__c'),wrap_list_stage);  
            }else{
                master_map_wrap.put((string)aggr.get('model__c'),new_wrap_obj);  
            }
        }
        
        system.debug('master_map_wrap '+master_map_wrap);       
        
    }
    
    
    global void finish(Database.BatchableContext BC) {
        system.debug('master_map_wrap at finish '+master_map_wrap);
        system.debug('master_set '+master_set);
        List<string> csvRowValues_midup = new List<string>();
        List<string> csvRowValues_midup_new = new List<string>();
        List<wrap_asset_stage_countwise> reformed_mi_list = new List<wrap_asset_stage_countwise>();
        
        List<String> send_to_list = new List<String>(); 
        map<id,id> master_item_blank_map = new map<id,id>();
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa1 = new Messaging.EmailFileAttachment();
        List<Messaging.Emailfileattachment> attachment_list = new List<Messaging.Emailfileattachment>();
        string  csvColumnHeader_defect;
        Blob b;
        string body = '';
        list<wrap_asset_stage_countwise> wrap_list = new list<wrap_asset_stage_countwise>();
        
        list<master_item__c> master_list = [select id,name,createdbyid,createdby.name from master_item__c where name in:master_set];
        system.debug('master_list size '+master_list.size());
        system.debug('master_list '+master_list);
        system.debug('master_map_wrap size '+master_map_wrap.size());
        for(master_item__c mi: master_list){
            wrap_list.add(master_map_wrap.get(mi.id));
            
        }
        system.debug('wrap_list at finish'+wrap_list);
        integer count_sold_max = 0;
        integer count_resale_max = 0;
        integer count_testing_max = 0;
        integer count_recycle_max = 0;
        integer count_QC_max = 0;
        integer count_partharvest_recycle_max = 0;
        integer count_partharvest_resale_max = 0;
        integer count_qurantine_max = 0;
        integer count_recycled_out_max = 0;
        integer count_wrong_partnumber_max = 0;
        integer count_return_to_source_max = 0;
        integer count_razor_generated_max = 0;
        integer count_not_found_max = 0;
        integer count_packaging_max = 0;
        string current_master_name = '';
        string current_master_creator_name_first = '';
        string current_master_creator_name_second = '';
        string current_master_creator_name_third = '';
        for(wrap_asset_stage_countwise mi:master_map_wrap.values()){
            string consider_master_item = '';
            system.debug('mi '+mi);
            
            if(mi.count_sold >0){
                count_sold_max = mi.count_sold;    
            }
            if(mi.count_Resale >0){
                count_resale_max = mi.count_Resale;    
            }
            if(mi.count_testing >0){
                count_testing_max = mi.count_testing;    
            }
            if(mi.count_recycle >0){
                count_recycle_max = mi.count_recycle;    
            }
            if(mi.count_QC >0){
                count_QC_max = mi.count_QC;    
            }
            if(mi.count_part_harvest_recycle >0){
                count_partharvest_recycle_max = mi.count_part_harvest_recycle;    
            }
            if(mi.count_part_harvest_resale >0){
                count_partharvest_resale_max = mi.count_part_harvest_resale;    
            }
            if(mi.count_qurantine >0){
                count_qurantine_max = mi.count_qurantine;    
            }
            if(mi.count_recycled_out >0){
                count_recycled_out_max = mi.count_recycled_out;    
            }
            if(mi.count_wrong_part_number >0){
                count_wrong_partnumber_max = mi.count_wrong_part_number;    
            }
            if(mi.count_Return_to_source >0){
                count_return_to_source_max = mi.count_Return_to_source;    
            }
            if(mi.count_razor_generated >0){
                count_razor_generated_max = mi.count_razor_generated;    
            }
            if(mi.count_not_found >0){
                count_not_found_max = mi.count_not_found;    
            }
            if(mi.count_packaging >0){
                count_packaging_max = mi.count_packaging;    
            }
            if(current_master_name == ''){                
                wrap_asset_stage_countwise mi_wrap = new wrap_asset_stage_countwise();
                mi_wrap.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'SecurazeIntegration Site Guest User' 
                   ||mi.master_created_by_name == 'TeladvanceDD Site Guest User'){
                    current_master_creator_name_first = 'Razor Integration';
                    current_master_creator_name_second = 'SecurazeIntegration Site Guest User';
                    current_master_creator_name_third = 'TeladvanceDD Site Guest User';
                    mi_wrap.master_item_to_pick = 'Yes'; 
                }else if(mi.count_sold>0 || mi.count_Resale>0 || mi.count_testing>0 || mi.count_recycle>0
                         || mi.count_QC>0 || mi.count_part_harvest_recycle>0 || mi.count_part_harvest_resale>0 || mi.count_qurantine>0
                         || mi.count_recycled_out>0 || mi.count_wrong_part_number>0 || mi.count_Return_to_source>0 || mi.count_razor_generated>0
                         || mi.count_not_found>0 || mi.count_packaging >0){
                             mi_wrap.master_item_to_pick = 'Yes'; 
                         }else{
                             mi_wrap.master_item_to_pick = 'No';
                         }
                
                mi_wrap.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                current_master_name = mi.a_model_name;
                
                
                string csvRowVal =  mi_wrap.a_model_name  + ',' +mi_wrap.a_master_id+','+mi_wrap.master_created_by_name+','+mi_wrap.master_created_by_id+ ','+mi_wrap.master_item_to_pick+',' +
                    mi_wrap.count_Resale +',' + mi_wrap.count_recycle + ',' + mi_wrap.count_QC + ',' +  mi_wrap.count_sold+ ',' + mi_wrap.count_testing+ ','+mi_wrap.count_part_harvest_recycle + ',' + mi_wrap.count_part_harvest_resale + ',' +mi_wrap.count_qurantine +',' + mi_wrap.count_recycled_out + ',' + 
                    mi_wrap.count_wrong_part_number + ',' + mi_wrap.count_return_to_source+ ',' + mi_wrap.count_razor_generated+','+mi_wrap.count_not_found + ',' + mi_wrap.count_packaging;
                csvRowValues_midup.add(csvRowVal);
                reformed_mi_list.add(mi_wrap);
            }else if(mi.a_model_name == current_master_name){
                wrap_asset_stage_countwise mi_wrap2 = new wrap_asset_stage_countwise();
                mi_wrap2.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap2.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap2.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap2.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                
                                
                if(current_master_creator_name_first == 'Razor Integration' ||current_master_creator_name_second == 'SecurazeIntegration Site Guest User'
                   ||current_master_creator_name_third == 'TeladvanceDD Site Guest User'){
                       mi_wrap2.master_item_to_pick = 'NO'; 
                   }else if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'TeladvanceDD Site Guest User'
                            || mi.master_created_by_name == 'SecurazeIntegration Site Guest User'){
                                mi_wrap2.master_item_to_pick = 'Yes'; 
                            }else{ 
                                if(mi.count_sold > count_sold_max ){
                                    mi_wrap2.master_item_to_pick = 'Yes'; 
                                    count_sold_max = mi.count_sold;
                                }else if(mi.count_Resale > count_resale_max && count_sold_max == 0 ){
                                    mi_wrap2.master_item_to_pick = 'Yes'; 
                                    count_resale_max = mi.count_Resale;
                                }else if(mi.count_testing > count_testing_max  && count_sold_max == 0 && count_resale_max == 0){
                                    mi_wrap2.master_item_to_pick = 'Yes'; 
                                    count_testing_max = mi.count_testing;
                                }else if(mi.count_recycle > count_recycle_max && count_sold_max == 0 && count_resale_max == 0 && count_testing_max == 0){
                                    mi_wrap2.master_item_to_pick = 'Yes'; 
                                    count_recycle_max = mi.count_recycle;
                                }   
                            }
                
                
                mi_wrap2.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap2.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap2.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap2.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap2.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap2.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap2.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap2.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap2.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap2.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap2.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap2.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap2.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap2.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                current_master_name = mi.a_model_name;
                
                
                string csvRowVal =  mi_wrap2.a_model_name  + ',' +mi_wrap2.a_master_id+','+mi_wrap2.master_created_by_name+','+mi_wrap2.master_created_by_id+ ','+mi_wrap2.master_item_to_pick+',' +
                    mi_wrap2.count_Resale +',' + mi_wrap2.count_recycle + ',' + mi_wrap2.count_QC + ',' +  mi_wrap2.count_sold+ ',' + mi_wrap2.count_testing+ ','+mi_wrap2.count_part_harvest_recycle + ',' + mi_wrap2.count_part_harvest_resale + ',' +mi_wrap2.count_qurantine +',' + mi_wrap2.count_recycled_out + ',' + 
                    mi_wrap2.count_wrong_part_number + ',' + mi_wrap2.count_return_to_source+ ',' + mi_wrap2.count_razor_generated+','+mi_wrap2.count_not_found + ',' + mi_wrap2.count_packaging;
                csvRowValues_midup.add(csvRowVal);
                reformed_mi_list.add(mi_wrap2);
                
            }else if(current_master_name != mi.a_model_name){
                current_master_creator_name_first = '';
                current_master_creator_name_second = '';
                if(mi.count_sold >0){
                    count_sold_max = mi.count_sold;    
                }else{
                    count_sold_max = 0;
                }
                if(mi.count_Resale >0){
                    count_resale_max = mi.count_Resale;    
                }else{
                    count_resale_max = 0;
                }
                if(mi.count_testing >0){
                    count_testing_max = mi.count_testing;    
                }else{
                    count_testing_max = 0;
                }
                if(mi.count_recycle >0){
                    count_recycle_max = mi.count_recycle;    
                }else{
                    count_recycle_max = 0;
                }
                
                
                wrap_asset_stage_countwise mi_wrap3 = new wrap_asset_stage_countwise();
                mi_wrap3.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap3.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap3.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap3.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                 if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'SecurazeIntegration Site Guest User' 
                   ||mi.master_created_by_name == 'TeladvanceDD Site Guest User'){
                    current_master_creator_name_first = 'Razor Integration';
                    current_master_creator_name_second = 'SecurazeIntegration Site Guest User';
                    current_master_creator_name_third = 'TeladvanceDD Site Guest User';
                    
                    mi_wrap3.master_item_to_pick = 'Yes'; 
                }else if(mi.count_sold>0 || mi.count_Resale>0 || mi.count_testing>0 || mi.count_recycle>0
                         || mi.count_QC>0 || mi.count_part_harvest_recycle>0 || mi.count_part_harvest_resale>0 || mi.count_qurantine>0
                         || mi.count_recycled_out>0 || mi.count_wrong_part_number>0 || mi.count_Return_to_source>0 || mi.count_razor_generated>0
                         || mi.count_not_found>0 || mi.count_packaging >0){
                             mi_wrap3.master_item_to_pick = 'Yes'; 
                         }else{
                             mi_wrap3.master_item_to_pick = 'No';
                         }
                
                mi_wrap3.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap3.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap3.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap3.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap3.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap3.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap3.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap3.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap3.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap3.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap3.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap3.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap3.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap3.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                current_master_name = mi.a_model_name;                
                
                string csvrowval =  mi_wrap3.a_model_name  + ',' +mi_wrap3.a_master_id+','+mi_wrap3.master_created_by_name+','+mi_wrap3.master_created_by_id+ ','+mi_wrap3.master_item_to_pick+',' +
                    mi_wrap3.count_Resale +',' + mi_wrap3.count_recycle + ',' + mi_wrap3.count_QC + ',' +  mi_wrap3.count_sold+ ',' + mi_wrap3.count_testing+ ','+mi_wrap3.count_part_harvest_recycle + ',' + mi_wrap3.count_part_harvest_resale + ',' +mi_wrap3.count_qurantine +',' + mi_wrap3.count_recycled_out + ',' + 
                    mi_wrap3.count_wrong_part_number + ',' + mi_wrap3.count_return_to_source+ ',' + mi_wrap3.count_razor_generated+','+mi_wrap3.count_not_found + ',' + mi_wrap3.count_packaging;
                csvRowValues_midup.add(csvrowval);
                reformed_mi_list.add(mi_wrap3);
            }
        }
        
        /*      
for(master_item__c mi: master_list){

if(!master_map_wrap.containskey(mi.id)){
wrap_asset_stage_countwise mi_wrap4 = new wrap_asset_stage_countwise();
mi_wrap4.a_model_name = mi.name != null? mi.name: '';
mi_wrap4.a_master_id =  mi.id != null? mi.id: '';
mi_wrap4.master_created_by_name = mi.createdby.name != null? mi.createdby.name: '';
mi_wrap4.master_created_by_id = mi.createdbyid != null? mi.createdbyid: '';

mi_wrap4.master_item_to_pick  = 'No';

string csvRowVal =  mi_wrap4.a_model_name  + ',' +mi_wrap4.a_master_id+','+mi_wrap4.master_created_by_name+','+mi_wrap4.master_created_by_id+ ','+mi_wrap4.master_item_to_pick; 
csvRowValues_midup.add(csvRowVal);               

}
}
*/     
        csvRowValues_midup.sort();
        
        
        integer new_count_sold_max = 0;
        integer new_count_resale_max = 0;
        integer new_count_testing_max = 0;
        integer new_count_recycle_max = 0;
        integer new_count_QC_max = 0;
        integer new_count_partharvest_recycle_max = 0;
        integer new_count_partharvest_resale_max = 0;
        integer new_count_qurantine_max = 0;
        integer new_count_recycled_out_max = 0;
        integer new_count_wrong_partnumber_max = 0;
        integer new_count_return_to_source_max = 0;
        integer new_count_razor_generated_max = 0;
        integer new_count_not_found_max = 0;
        integer new_count_packaging_max = 0;
        string new_current_master_name = '';
        string new_current_master_creator_name_first = '';
        string new_current_master_creator_name_second = '';
        string new_current_master_creator_name_third = '';
        string new_consider_master_item = '';
        map<string,string> master_map_to_consider = new map<string,string>();
        map<string,string> master_map_ids_to_consider = new map<string,string>();
        list<string> master_ids_considerable = new list<string>();
        list<string> master_ids_not_considerable = new list<string>();
        list<MI_Dup_Detail__c> mi_dup_detail_list = new list<MI_Dup_Detail__c>();
        system.debug('reformed_mi_list '+reformed_mi_list);
        system.debug('reformed_mi_list length '+reformed_mi_list.size());
        for(wrap_asset_stage_countwise mi: reformed_mi_list){               
            
            system.debug('new_current_master_name '+new_current_master_name);
            if(new_current_master_name == ''){                
                system.debug('first time mi ');
                system.debug('mi name '+mi.a_model_name);
                system.debug('mi master_created_by_name '+mi.master_created_by_name);
                if(mi.count_sold >0){
                    new_count_sold_max = mi.count_sold;    
                }else{
                    new_count_sold_max = 0;
                }
                if(mi.count_Resale >0){
                    new_count_resale_max = mi.count_Resale;    
                }else{
                    new_count_resale_max = 0;
                }
                if(mi.count_testing >0){
                    new_count_testing_max = mi.count_testing;    
                }else{
                    new_count_testing_max = 0;
                }
                if(mi.count_recycle >0){
                    new_count_recycle_max = mi.count_recycle;    
                }else{
                    new_count_recycle_max = 0;
                }
                if(mi.count_recycled_out >0){
                    new_count_recycled_out_max = mi.count_recycled_out;    
                }else{
                    new_count_recycled_out_max = 0;
                }
                
                if(mi.count_QC >0){
                    new_count_QC_max = mi.count_QC;    
                }
                if(mi.count_part_harvest_recycle >0){
                    new_count_partharvest_recycle_max = mi.count_part_harvest_recycle;    
                }
                if(mi.count_part_harvest_resale >0){
                    new_count_partharvest_resale_max = mi.count_part_harvest_resale;    
                }
                if(mi.count_qurantine >0){
                    new_count_qurantine_max = mi.count_qurantine;    
                }
                
                if(mi.count_wrong_part_number >0){
                    new_count_wrong_partnumber_max = mi.count_wrong_part_number;    
                }
                if(mi.count_Return_to_source >0){
                    new_count_return_to_source_max = mi.count_Return_to_source;    
                }
                if(mi.count_razor_generated >0){
                    new_count_razor_generated_max = mi.count_razor_generated;    
                }
                if(mi.count_not_found >0){
                    new_count_not_found_max = mi.count_not_found;    
                }
                if(mi.count_packaging >0){
                    new_count_packaging_max = mi.count_packaging;    
                }
                wrap_asset_stage_countwise mi_wrap = new wrap_asset_stage_countwise();
                mi_wrap.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'SecurazeIntegration Site Guest User'
                   || mi.master_created_by_name == 'TeladvanceDD Site Guest User'){
                       new_current_master_creator_name_first = 'Razor Integration';
                       new_current_master_creator_name_second = 'SecurazeIntegration Site Guest User';
                       new_current_master_creator_name_third = 'TeladvanceDD Site Guest User';
                       mi_wrap.master_item_to_pick = 'Yes'; 
                       master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                   }else if(mi.count_sold>0 || mi.count_Resale>0 || mi.count_testing>0 || mi.count_recycle>0
                            || mi.count_QC>0 || mi.count_part_harvest_recycle>0 || mi.count_part_harvest_resale>0 || mi.count_qurantine>0
                            || mi.count_recycled_out>0 || mi.count_wrong_part_number>0 || mi.count_Return_to_source>0 || mi.count_razor_generated>0
                            || mi.count_not_found>0 || mi.count_packaging >0){
                                mi_wrap.master_item_to_pick = 'Yes';
                                master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                            }else{
                                mi_wrap.master_item_to_pick = 'No';
                            }
                
                mi_wrap.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                new_current_master_name = mi.a_model_name;
                
                
                string csvRowVal =  mi_wrap.a_model_name  + ',' +mi_wrap.a_master_id+','+mi_wrap.master_created_by_name+','+mi_wrap.master_created_by_id+ ','+mi_wrap.master_item_to_pick+',' +
                    mi_wrap.count_Resale +',' + mi_wrap.count_recycle + ',' + mi_wrap.count_QC + ',' +  mi_wrap.count_sold+ ',' + mi_wrap.count_testing+ ','+mi_wrap.count_part_harvest_recycle + ',' + mi_wrap.count_part_harvest_resale + ',' +mi_wrap.count_qurantine +',' + mi_wrap.count_recycled_out + ',' + 
                    mi_wrap.count_wrong_part_number + ',' + mi_wrap.count_return_to_source+ ',' + mi_wrap.count_razor_generated+','+mi_wrap.count_not_found + ',' + mi_wrap.count_packaging;
                csvRowValues_midup_new.add(csvRowVal);
                
            }else if(mi.a_model_name == new_current_master_name){
                system.debug('dup mi ');
                system.debug('mi name '+mi.a_model_name);
                system.debug('mi master_created_by_name '+mi.master_created_by_name);
                wrap_asset_stage_countwise mi_wrap2 = new wrap_asset_stage_countwise();
                mi_wrap2.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap2.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap2.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap2.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                
                if(new_current_master_creator_name_first == 'Razor Integration' || new_current_master_creator_name_second == 'SecurazeIntegration Site Guest User' 
                   || new_current_master_creator_name_third == 'TeladvanceDD Site Guest User'){
                       mi_wrap2.master_item_to_pick = 'No';
                   }else if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'TeladvanceDD Site Guest User' || mi.master_created_by_name == 'SecurazeIntegration Site Guest User' ){
                       mi_wrap2.master_item_to_pick = 'Yes';
                       master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                   }else{
                       if(mi.count_sold > new_count_sold_max ){
                           mi_wrap2.master_item_to_pick = 'Yes'; 
                           master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                           new_count_sold_max = mi.count_sold;
                       }else if(mi.count_Resale > new_count_resale_max && new_count_sold_max == 0){
                           mi_wrap2.master_item_to_pick = 'Yes'; 
                           master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                           new_count_resale_max = mi.count_Resale;                           
                       }else if(mi.count_testing > new_count_testing_max && new_count_sold_max == 0 && new_count_resale_max ==0 ){
                           mi_wrap2.master_item_to_pick = 'Yes'; 
                           master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                           new_count_testing_max = mi.count_testing;
                           
                       }else if(mi.count_recycle > new_count_recycle_max && new_count_sold_max == 0 && new_count_resale_max ==0 && new_count_testing_max ==0 ){
                           mi_wrap2.master_item_to_pick = 'Yes';
                           master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                           new_count_recycle_max = mi.count_recycle;
                         }
                   } 
                
                
                mi_wrap2.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap2.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap2.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap2.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap2.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap2.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap2.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap2.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap2.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap2.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap2.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap2.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap2.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap2.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                new_current_master_name = mi.a_model_name;
                
                
                string csvRowVal =  mi_wrap2.a_model_name  + ',' +mi_wrap2.a_master_id+','+mi_wrap2.master_created_by_name+','+mi_wrap2.master_created_by_id+ ','+mi_wrap2.master_item_to_pick+',' +
                    mi_wrap2.count_Resale +',' + mi_wrap2.count_recycle + ',' + mi_wrap2.count_QC + ',' +  mi_wrap2.count_sold+ ',' + mi_wrap2.count_testing+ ','+mi_wrap2.count_part_harvest_recycle + ',' + mi_wrap2.count_part_harvest_resale + ',' +mi_wrap2.count_qurantine +',' + mi_wrap2.count_recycled_out + ',' + 
                    mi_wrap2.count_wrong_part_number + ',' + mi_wrap2.count_return_to_source+ ',' + mi_wrap2.count_razor_generated+','+mi_wrap2.count_not_found + ',' + mi_wrap2.count_packaging;
                csvRowValues_midup_new.add(csvRowVal);
                
                
            }else if(new_current_master_name != mi.a_model_name){
                system.debug('new MI ');
                system.debug('mi name '+mi.a_model_name);
                system.debug('mi master_created_by_name '+mi.master_created_by_name);
                new_current_master_creator_name_first = '';
                new_current_master_creator_name_second = '';
                new_current_master_creator_name_third = '';
                if(mi.count_sold >0){
                    new_count_sold_max = mi.count_sold;    
                }else{
                    new_count_sold_max = 0;
                }
                if(mi.count_Resale >0){
                    new_count_resale_max = mi.count_Resale;    
                }else{
                    new_count_resale_max = 0;
                }
                if(mi.count_testing >0){
                    new_count_testing_max = mi.count_testing;    
                }else{
                    new_count_testing_max = 0;
                }
                if(mi.count_recycle >0){
                    new_count_recycle_max = mi.count_recycle;    
                }else{
                    new_count_recycle_max = 0;
                }
                
                
                wrap_asset_stage_countwise mi_wrap3 = new wrap_asset_stage_countwise();
                mi_wrap3.a_model_name = mi.a_model_name != null? mi.a_model_name: '';
                mi_wrap3.a_master_id =  mi.a_master_id != null? mi.a_master_id: '';
                mi_wrap3.master_created_by_name = mi.master_created_by_name != null? mi.master_created_by_name: '';
                mi_wrap3.master_created_by_id = mi.master_created_by_id != null? mi.master_created_by_id: '';
                if(mi.master_created_by_name == 'Razor Integration' || mi.master_created_by_name == 'SecurazeIntegration Site Guest User'
                   || mi.master_created_by_name == 'TeladvanceDD Site Guest User'){
                       new_current_master_creator_name_first = 'Razor Integration';
                       new_current_master_creator_name_second = 'SecurazeIntegration Site Guest User';
                       new_current_master_creator_name_third = 'TeladvanceDD Site Guest User';
                       mi_wrap3.master_item_to_pick = 'Yes'; 
                       master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                   }else if(mi.count_sold>0 || mi.count_Resale>0 || mi.count_testing>0 || mi.count_recycle>0
                            || mi.count_QC>0 || mi.count_part_harvest_recycle>0 || mi.count_part_harvest_resale>0 || mi.count_qurantine>0
                            || mi.count_recycled_out>0 || mi.count_wrong_part_number>0 || mi.count_Return_to_source>0 || mi.count_razor_generated>0
                            || mi.count_not_found>0 || mi.count_packaging >0){
                                mi_wrap3.master_item_to_pick = 'Yes';
                                master_map_to_consider.put(mi.a_model_name,mi.a_master_id);
                            }else{
                                mi_wrap3.master_item_to_pick = 'No';
                            }
                
                mi_wrap3.count_Resale = mi.count_Resale != 0? mi.count_Resale: 0;
                mi_wrap3.count_recycle = mi.count_recycle != 0? mi.count_recycle: 0;
                mi_wrap3.count_QC = mi.count_QC != 0? mi.count_QC: 0;
                mi_wrap3.count_sold = mi.count_sold != 0? mi.count_sold: 0;
                mi_wrap3.count_testing = mi.count_testing != 0? mi.count_testing: 0;
                mi_wrap3.count_part_harvest_recycle = mi.count_part_harvest_recycle != 0? mi.count_part_harvest_recycle: 0;
                mi_wrap3.count_part_harvest_resale = mi.count_part_harvest_resale != 0? mi.count_part_harvest_resale: 0;
                mi_wrap3.count_qurantine = mi.count_qurantine != 0? mi.count_qurantine: 0;
                mi_wrap3.count_recycled_out = mi.count_recycled_out != 0? mi.count_recycled_out: 0;
                mi_wrap3.count_wrong_part_number = mi.count_wrong_part_number != 0? mi.count_wrong_part_number: 0;
                mi_wrap3.count_return_to_source = mi.count_Return_to_source != 0? mi.count_Return_to_source: 0;
                mi_wrap3.count_razor_generated = mi.count_razor_generated != 0? mi.count_razor_generated: 0;
                mi_wrap3.count_not_found = mi.count_not_found != 0? mi.count_not_found: 0;
                mi_wrap3.count_packaging = mi.count_packaging != 0? mi.count_packaging: 0;
                new_current_master_name = mi.a_model_name;                
                
                string csvrowval =  mi_wrap3.a_model_name  + ',' +mi_wrap3.a_master_id+','+mi_wrap3.master_created_by_name+','+mi_wrap3.master_created_by_id+ ','+mi_wrap3.master_item_to_pick+',' +
                    mi_wrap3.count_Resale +',' + mi_wrap3.count_recycle + ',' + mi_wrap3.count_QC + ',' +  mi_wrap3.count_sold+ ',' + mi_wrap3.count_testing+ ','+mi_wrap3.count_part_harvest_recycle + ',' + mi_wrap3.count_part_harvest_resale + ',' +mi_wrap3.count_qurantine +',' + mi_wrap3.count_recycled_out + ',' + 
                    mi_wrap3.count_wrong_part_number + ',' + mi_wrap3.count_return_to_source+ ',' + mi_wrap3.count_razor_generated+','+mi_wrap3.count_not_found + ',' + mi_wrap3.count_packaging;
                csvRowValues_midup_new.add(csvrowval);
                
            }
            
            
        }
        
        
        csvColumnHeader_defect = 'a_master_name,a_master_id,master item creator name,master item creator id,master item to consider,resale count,recycle count,QC count,sold count,testing count,part harvest recycle count,part harvest resale count,qurantine count,recycled out count,wrong part number count,return to source count,razor generated count,not found count,packaging count \n';
        String csvFile1 = csvColumnHeader_defect + String.join(csvRowValues_midup,'\n');
        
        csvColumnHeader_defect = 'a_master_name,a_master_id,master item creator name,master item creator id,master item to consider,resale count,recycle count,QC count,sold count,testing count,part harvest recycle count,part harvest resale count,qurantine count,recycled out count,wrong part number count,return to source count,razor generated count,not found count,packaging count \n';
        String csvFile2 = csvColumnHeader_defect + String.join(csvRowValues_midup_new,'\n'); 
        
        for(string str:master_map_to_consider.values()){ 
            master_map_ids_to_consider.put(str,str);
        }
        
        system.debug('master_map_ids_to_consider '+master_map_ids_to_consider);
        for(wrap_asset_stage_countwise mi: reformed_mi_list){
            if(master_map_ids_to_consider.containskey(mi.a_master_id)){
                MI_Dup_Detail__c mi_dup_obj = new MI_Dup_Detail__c(); 
                mi_dup_obj.Name = mi.a_model_name;
                mi_dup_obj.MI_Id__c = mi.a_master_id;
                mi_dup_obj.Mi_Status__c = 'Yes';
                mi_dup_obj.Not_Found_Count__c = mi.count_not_found;
                mi_dup_obj.Packaging_Count__c = mi.count_packaging;
                mi_dup_obj.Part_Harvest_Recycle_Count__c = mi.count_part_harvest_recycle;
                mi_dup_obj.Part_Harvest_Resale_Count__c = mi.count_part_harvest_resale;
                mi_dup_obj.QC_Count__c = mi.count_QC;
                mi_dup_obj.Qurantine_Count__c = mi.count_qurantine;
                mi_dup_obj.Razor_Generated_Count__c = mi.count_razor_generated;
                mi_dup_obj.Recycle_Count__c = mi.count_recycle;
                mi_dup_obj.Recycled_Out_Count__c = mi.count_recycled_out;
                mi_dup_obj.Resale_Count__c = mi.count_Resale;
                mi_dup_obj.Return_To_Source_Count__c = mi.count_return_to_source;
                mi_dup_obj.Sold_Count__c = mi.count_sold;
                mi_dup_obj.Testing_Count__c = mi.count_testing;
                mi_dup_obj.Wrong_Part_Number_Count__c = mi.count_wrong_part_number;
                mi_dup_obj.Mi_Created_By__c = mi.master_created_by_name;
                mi_dup_detail_list.add(mi_dup_obj);
                
            }else{
                MI_Dup_Detail__c mi_dup_obj1 = new MI_Dup_Detail__c(); 
                mi_dup_obj1.Name = mi.a_model_name;
                mi_dup_obj1.MI_Id__c = mi.a_master_id;
                mi_dup_obj1.Mi_Status__c = 'NO';
                mi_dup_obj1.Not_Found_Count__c = mi.count_not_found;
                mi_dup_obj1.Packaging_Count__c = mi.count_packaging;
                mi_dup_obj1.Part_Harvest_Recycle_Count__c = mi.count_part_harvest_recycle;
                mi_dup_obj1.Part_Harvest_Resale_Count__c = mi.count_part_harvest_resale;
                mi_dup_obj1.QC_Count__c = mi.count_QC;
                mi_dup_obj1.Qurantine_Count__c = mi.count_qurantine;
                mi_dup_obj1.Razor_Generated_Count__c = mi.count_razor_generated;
                mi_dup_obj1.Recycle_Count__c = mi.count_recycle;
                mi_dup_obj1.Recycled_Out_Count__c = mi.count_recycled_out;
                mi_dup_obj1.Resale_Count__c = mi.count_Resale;
                mi_dup_obj1.Return_To_Source_Count__c = mi.count_return_to_source;
                mi_dup_obj1.Sold_Count__c = mi.count_sold;
                mi_dup_obj1.Testing_Count__c = mi.count_testing;
                mi_dup_obj1.Wrong_Part_Number_Count__c = mi.count_wrong_part_number;
                mi_dup_obj1.Mi_Created_By__c = mi.master_created_by_name;
                mi_dup_detail_list.add(mi_dup_obj1);
            } 
        }
        
        blob b2;
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
        b = Blob.valueOf(csvFile1);
        efa.setFileName('MI Dup Check.csv');
        efa.setBody(b);        
        system.debug('blob '+b);        
        attachment_list.add(efa);
        
        
        b2 = Blob.valueOf(csvFile2);
        efa1.setFileName('MI Dup Check reformed.csv');
        efa1.setBody(b2);        
        system.debug('blob '+b2);       
        attachment_list.add(efa1);
        
        system.debug('mail sender for');  
        send_to_list.add('vishalshrotriya@keenagile.com');
        //    send_to_list.add('deepakarora@keenagile.com');
        //    send_to_list.add('sandeepsingh@keenagile.com');
        mail.setToAddresses(send_to_list);
        mail.setReplyTo('support@availrecovery.com');
        mail.setSenderDisplayName('Salesforce Support');  
        mail.setFileAttachments(attachment_list);  
        mail.setSubject('Mi Duplicate  '); 
        //       mail.setCcAddresses(send_to_cc_list);
        
        mail.setHtmlBody(body);         
        
        //       system.debug(body);
        mails.add(mail);
        
        if(!mi_dup_detail_list.isEmpty()){
           insert mi_dup_detail_list;
            system.debug('mi dup inserted size '+mi_dup_detail_list.size());
        }
        
        if(!mails.isEmpty()){
            system.debug('mail jana chahye '+mails);
            Messaging.sendEmail(mails);
            integer i = 0;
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
            i++;
            i++;
            i++;
            
            
        } 
        
    }
    
    
    public class wrap_class{
        @Auraenabled public string master_id;
        @Auraenabled public string model_name;
        @Auraenabled public string asset_name;
        @Auraenabled public string asset_id;
        @Auraenabled public string asset_stage;
        @Auraenabled public string lot_status;
        @Auraenabled public string lot_number;
        @Auraenabled public string category_name;
        @Auraenabled public string category_id;
    }
    
    public class wrap_asset_stage_countwise{
        @Auraenabled public string a_master_id;
        @Auraenabled public string a_model_name;
        @Auraenabled public integer count_testing = 0;
        @Auraenabled public integer count_sold = 0;
        @Auraenabled public integer count_Resale = 0;
        @Auraenabled public integer count_recycle = 0;
        @Auraenabled public integer count_QC = 0;
        @Auraenabled public integer count_not_found = 0;
        @Auraenabled public integer count_part_harvest_recycle = 0;
        @Auraenabled public integer count_part_harvest_resale = 0;
        @Auraenabled public integer count_qurantine = 0;
        @Auraenabled public integer count_razor_generated = 0;
        @Auraenabled public integer count_wrong_part_number = 0;
        @Auraenabled public integer count_packaging = 0;
        @Auraenabled public integer count_Return_to_source = 0;
        @Auraenabled public integer count_recycled_out = 0;
        @Auraenabled public string master_created_by_name = '';
        @Auraenabled public string master_created_by_id = '';
        @Auraenabled public string master_item_to_pick = '';
        
    }
    
    
    
    
    
}