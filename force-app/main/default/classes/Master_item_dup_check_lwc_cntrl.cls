public class Master_item_dup_check_lwc_cntrl {
    
    @AuraEnabled
    public static list<wrap_asset_stage_countwise> get_mi_csv(){
        
        set<string> master_set = new set<string>();
        set<string> id_master_set = new set<string>();
        list<wrap_class> finalwrapped_list = new list<wrap_class>();
        map<id,id> master_map =new map<id,id>();
        map<string,string> master_map_for_update =new map<string,string>();
        list<master_item__c> master_list_wo_assets = new list<master_item__c>();
        list<aggregateresult> master_aggregate = [select max(id),name from master_item__c GROUP BY Name  HAVING COUNT(name) > 1];
        system.debug('master_aggregate '+master_aggregate);
        
        for(aggregateresult aggr:master_aggregate){
            system.debug('name '+(string)aggr.get('Name'));
            master_set.add((string)aggr.get('Name'));  
        }
        system.debug('master_set '+master_set);
        
        list<master_item__c> master_list = [select id,name from master_item__c where name in:master_set];
        
        
        system.debug('master_list '+master_list);
        system.debug('all master_list size '+master_list.size());
        list<aggregateresult> aggrresult_query = [select count(id) ast_count
                                                  ,model__c
                                                  ,max(category_config__c)
                                                  ,asset_stage__c
                                                  ,max(model__r.name) mi_name 
                                                  from asset__c where model__c in:master_list
                                                  group by model__c,asset_stage__c];
        system.debug('aggrresult_query '+aggrresult_query);
        map<id,wrap_asset_stage_countwise> master_map_wrap = new map<id,wrap_asset_stage_countwise>();
       
        for(aggregateresult aggr:aggrresult_query){
              wrap_asset_stage_countwise new_wrap_obj = new  wrap_asset_stage_countwise ();
              new_wrap_obj.a_master_id = (string)aggr.get('model__c');
            new_wrap_obj.a_model_name = (string)aggr.get('mi_name');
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
              new_wrap_obj.count_QC = (integer)aggr.get('ast_count');     
            }           
 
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
              master_map_wrap.put((string)aggr.get('model__c'),wrap_list_stage);  
            }else{
              master_map_wrap.put((string)aggr.get('model__c'),new_wrap_obj);  
            }
        }
        for(wrap_asset_stage_countwise key: master_map_wrap.values()){
            system.debug('stage '+key);
            
        }
        return master_map_wrap.values();
 //       system.debug('master_map_wrap '+master_map_wrap);
/*        integer asset_count = 0;
        string Mi_name = '';
        for(aggregateresult aggr:aggrresult_query){
            //     system.debug( (string)aggr.get('model__r.name'));
            system.debug( (string)aggr.get('mi_name'));
            if(Mi_name == ''){
                if(asset_count < (integer)aggr.get('ast_count')){
                    asset_count = (integer)aggr.get('ast_count');
                    Mi_name = (string)aggr.get('mi_name');
                    system.debug('first time');
                    master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));
                }  
            }else if( Mi_name == (string)aggr.get('mi_name')){
                if(asset_count < (integer)aggr.get('ast_count')){
                    asset_count = (integer)aggr.get('ast_count');
                    Mi_name = (string)aggr.get('mi_name');
                    system.debug('first time with same MI');
                    master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));    
                }
                
            }else if(Mi_name != (string)aggr.get('mi_name')){
                asset_count = (integer)aggr.get('ast_count');
                Mi_name = (string)aggr.get('mi_name');
                system.debug('first time with different MI');
                master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));    
            }            
        }
        
        system.debug('master_map_for_update '+master_map_for_update);
        
        list<asset__c> astlist = [select id,name,Category_Config__c,Category_Config__r.name,model__c,model__r.name,asset_stage__c,lot_no__c,lot_no__r.Lot_Status__c,lot_no__r.Lot_Status_RO__c from asset__c where model__c in:master_list];
        system.debug('astlist '+astlist);
        system.debug('astlist size '+astlist.size());
        for(asset__c ast:astlist){
            system.debug('mi '+ast.model__c);
            master_map.put(ast.model__c,ast.model__c);
            wrap_class wrap_obj = new wrap_class();
            wrap_obj.master_id = ast.model__c;
            wrap_obj.model_name = ast.model__r.name;
            wrap_obj.asset_id = ast.id;
            wrap_obj.asset_stage = ast.asset_stage__c;
            wrap_obj.asset_name = ast.name;
            wrap_obj.lot_status = ast.lot_no__r.Lot_Status__c;
            wrap_obj.lot_number = ast.lot_no__c;
            wrap_obj.category_name = ast.Category_Config__r.name;
                finalwrapped_list.add(wrap_obj);
        }
        
        for(master_item__c mi: master_list ){
            if(!master_map.containskey(mi.id)){
                master_list_wo_assets.add(mi); 
                wrap_class wrap_obj = new wrap_class();
                wrap_obj.master_id = mi.id;
                wrap_obj.model_name = mi.name;
                wrap_obj.asset_id = '';
                wrap_obj.asset_stage = '';
                wrap_obj.asset_name = '';
                wrap_obj.lot_status = ''; 
                wrap_obj.lot_number = '';
                wrap_obj.category_name = '';
                finalwrapped_list.add(wrap_obj);
            }
        }
        system.debug('master_list_wo_assets '+master_list_wo_assets);
        system.debug('master_list_wo_assets size '+master_list_wo_assets.size());
        system.debug('finalwrapped_list '+finalwrapped_list);
        system.debug('finalwrapped_list size '+finalwrapped_list.size());
        
        return finalwrapped_list; */
        
        
        
        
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
      
    }
    
    @AuraEnabled
    public static list<wrap_class> get_mi_simple_csv(){
     
      set<string> master_set = new set<string>();
        set<string> id_master_set = new set<string>();
        list<wrap_class> finalwrapped_list = new list<wrap_class>();
        map<id,id> master_map =new map<id,id>();
        map<string,string> master_map_for_update =new map<string,string>();
        list<master_item__c> master_list_wo_assets = new list<master_item__c>();
        list<aggregateresult> master_aggregate = [select max(id),name from master_item__c GROUP BY Name  HAVING COUNT(name) > 1];
        system.debug('master_aggregate '+master_aggregate);
        
        for(aggregateresult aggr:master_aggregate){
            system.debug('name '+(string)aggr.get('Name'));
            master_set.add((string)aggr.get('Name'));  
        }
        system.debug('master_set '+master_set);
        
        list<master_item__c> master_list = [select id,name from master_item__c where name in:master_set];
        
        
        system.debug('master_list '+master_list);
        system.debug('all master_list size '+master_list.size());
        list<aggregateresult> aggrresult_query = [select count(id) ast_count
                                                  ,model__c
                                                  ,max(category_config__c)
                                                  ,max(model__r.name) mi_name 
                                                  from asset__c where model__c in:master_list
                                                  group by model__c];
        system.debug('aggrresult_query '+aggrresult_query);
        integer asset_count = 0;
        string Mi_name = '';
        for(aggregateresult aggr:aggrresult_query){
            //     system.debug( (string)aggr.get('model__r.name'));
            system.debug( (string)aggr.get('mi_name'));
            if(Mi_name == ''){
                if(asset_count < (integer)aggr.get('ast_count')){
                    asset_count = (integer)aggr.get('ast_count');
                    Mi_name = (string)aggr.get('mi_name');
                    system.debug('first time');
                    master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));
                }  
            }else if( Mi_name == (string)aggr.get('mi_name')){
                if(asset_count < (integer)aggr.get('ast_count')){
                    asset_count = (integer)aggr.get('ast_count');
                    Mi_name = (string)aggr.get('mi_name');
                    system.debug('first time with same MI');
                    master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));    
                }
                
            }else if(Mi_name != (string)aggr.get('mi_name')){
                asset_count = (integer)aggr.get('ast_count');
                Mi_name = (string)aggr.get('mi_name');
                system.debug('first time with different MI');
                master_map_for_update.put((string)aggr.get('mi_name'),(string)aggr.get('model__c'));    
            }            
        }
        
        system.debug('master_map_for_update '+master_map_for_update);
        
        list<asset__c> astlist = [select id,name,Category_Config__c,Category_Config__r.name,model__c,model__r.name,asset_stage__c,lot_no__c,lot_no__r.Lot_Status__c,lot_no__r.Lot_Status_RO__c from asset__c where model__c in:master_list];
        system.debug('astlist '+astlist);
        system.debug('astlist size '+astlist.size());
        for(asset__c ast:astlist){
            system.debug('mi '+ast.model__c);
            master_map.put(ast.model__c,ast.model__c);
            wrap_class wrap_obj = new wrap_class();
            wrap_obj.master_id = ast.model__c;
            wrap_obj.model_name = ast.model__r.name;
            wrap_obj.asset_id = ast.id;
            wrap_obj.asset_stage = ast.asset_stage__c;
            wrap_obj.asset_name = ast.name;
            wrap_obj.lot_status = ast.lot_no__r.Lot_Status__c;
            wrap_obj.lot_number = ast.lot_no__c;
            wrap_obj.category_name = ast.Category_Config__r.name;
            wrap_obj.category_id = ast.Category_Config__c;
                finalwrapped_list.add(wrap_obj);
        }
        
        for(master_item__c mi: master_list ){
            if(!master_map.containskey(mi.id)){
                master_list_wo_assets.add(mi); 
                wrap_class wrap_obj = new wrap_class();
                wrap_obj.master_id = mi.id;
                wrap_obj.model_name = mi.name;
                wrap_obj.asset_id = '';
                wrap_obj.asset_stage = '';
                wrap_obj.asset_name = '';
                wrap_obj.lot_status = ''; 
                wrap_obj.lot_number = '';
                wrap_obj.category_name = '';
                finalwrapped_list.add(wrap_obj);
            }
        }
        system.debug('master_list_wo_assets '+master_list_wo_assets);
        system.debug('master_list_wo_assets size '+master_list_wo_assets.size());
        system.debug('finalwrapped_list '+finalwrapped_list);
        system.debug('finalwrapped_list size '+finalwrapped_list.size());
        
        return finalwrapped_list; 
    }
    
}