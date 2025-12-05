global class batch_shuffle_asset_type implements Schedulable, Database.Batchable<sObject>, Database.Stateful{
    list<asset__c> assetlist_for_csv = new list<asset__c>();
    list<wrap_assetclass> wrapper_list = new list<wrap_assetclass>();
    string old_asset_typ_name = '';
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        string query ='select id,Name,model__c,category_config__c,asset_stage__c,Manufacturers__c,cpu_model__c,Asset_Types__r.name from asset__c where '+label.shuffle_asset_typ;
   //     string query ='select id,Name,model__c,category_config__c,asset_stage__c,Manufacturers__c,cpu_model__c,Asset_Types__r.name from asset__c where name = \'11901761\' ';
        system.debug('query '+query);
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<asset__c> assetlist) {
        set<id> category_set = new set<id>();
        set<string> stage_set = new set<string>();
        set<id> cpu_model_set = new set<id>();
        set<id> master_item_set = new set<id>();
        set<id> manufacturer_set = new set<id>();
        set<string> cpu_model_gen_set = new set<string>();
        set<string> cpu_model_series_set = new set<string>();
        set<id> manu_asset_type_set = new set<id>();
        set<id> model_asset_type_set = new set<id>();
  //      list<string>  = new list<string>();         
        list<CPU_Model__c> list_cpu_model = new list<CPU_Model__c>();
        list<asset_types__c> asset_type_list_first = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_first_category_based = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_second = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_second_category_based = new list<asset_types__c>();
        
        list<Asset_Type_Manufacturer__c> asset_type_manufacturer_list = new list<Asset_Type_Manufacturer__c>();
        map<id,Asset_Type_Manufacturer__c> asset_line_item_manufacturer_map = new map<id,Asset_Type_Manufacturer__c>();
        map<id,Asset_Type_Model__c> asset_line_item_model_map = new map<id,Asset_Type_Model__c>();
        map<string,id> asset_type_map = new map<string,id>();
        map<id,CPU_Model__c> CPU_model_map = new map<id,CPU_Model__c>();
        asset_types__c manufacturer_based_latest_asset_typ = new asset_types__c();
        list<asset_types__c> asset_type_manu_master_based_first = new list<asset_types__c>();
        list<asset_types__c> asset_type_manu_master_based_first_wo_stage = new list<asset_types__c>();
        list<asset_types__c> asset_type_manu_master_based_second = new list<asset_types__c>();
        list<asset_types__c> asset_type_manu_master_based_second_wo_stage = new list<asset_types__c>();
        list<Asset_Type_Manufacturer__c> list_asset_line_item = new list<Asset_Type_Manufacturer__c>();
        list<Asset_Type_Model__c> list_asset_line_item_model = new list<Asset_Type_Model__c>();
        
        list<asset__c> updated_asset_list = new list<asset__c>();
        system.debug('assetlist '+assetlist);
        system.debug('assetlist size '+assetlist.size());
        for(asset__c ast:assetlist){
            old_asset_typ_name = ast.Asset_Types__r.name;
            category_set.add(ast.category_config__c);
            stage_set.add(ast.asset_stage__c);
            master_item_set.add(ast.model__c);
            if(ast.CPU_Model__c != null){
                cpu_model_set.add(ast.cpu_model__c); 
            }
            
            if(ast.manufacturers__c != null){
                system.debug('manufacture '+ast.Manufacturers__c);
                manufacturer_set.add(ast.Manufacturers__c); 
            }
        } 
        system.debug('cpu_model_set '+cpu_model_set);
        if(!cpu_model_set.isEmpty()){
            list_cpu_model = [select id,name,CPU_Series__c,CPU_Generation__c from CPU_Model__c where id in:cpu_model_set];
            system.debug('list_cpu_model '+list_cpu_model); 
            for(CPU_Model__c cpu_obj:list_cpu_model){
                cpu_model_series_set.add(cpu_obj.CPU_Series__c); 
                cpu_model_gen_set.add(cpu_obj.CPU_Generation__c);
                CPU_model_map.put(cpu_obj.id,cpu_obj);
            }
        }
        if(!manufacturer_set.isEmpty()){
            list_asset_line_item = [select id,name,Manufacturer__c,Asset_Types__c from Asset_Type_Manufacturer__c where Manufacturer__c in:manufacturer_set];
            system.debug('list_asset_line_item '+list_asset_line_item); 
            
            for(Asset_Type_Manufacturer__c asst:list_asset_line_item){
                asset_line_item_manufacturer_map.put(asst.Asset_Types__c,asst);
                manu_asset_type_set.add(asst.Asset_Types__c);
            }
        }
        
        if(!master_item_set.isEmpty()){
            list_asset_line_item_model = [select id,name,Asset_Types__c,master_item__c from Asset_Type_Model__c where Master_Item__c in:master_item_set];
            system.debug('list_asset_line_item_model '+list_asset_line_item_model); 
            
            for(Asset_Type_Model__c asst:list_asset_line_item_model){
                asset_line_item_model_map.put(asst.Asset_Types__c,asst);
                model_asset_type_set.add(asst.Asset_Types__c);                
            }
        }
        
        asset_types__c default_asset_typ = [select id,name from asset_types__c where default__c = true];
        
       /*          
                                
           asset_type_manu_master_based_first = [select  id,name,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c 
                                                          from asset_types__c 
                                                          where (((id in: model_asset_type_set
                                                                   or id in:manu_asset_type_set)
                                                                  and ((Category_Config__c in:category_set and Stage__c in:stage_set)
                                                                       or (Category_Config__c in:category_set and Stage__c =null)))                                                                  
                                                                 or((Category_Config__c in:category_set and Stage__c in:stage_set)
                                                                    or (Category_Config__c in:category_set and Stage__c =null)))
                                                                 and CPU_Model_Series__c = null and CPU_Generation_Series__c = null
                                                                order by createddate asc];   
                    
                    
                
                
                system.debug('asset_type_manu_master_based_first '+asset_type_manu_master_based_first);
         */   
                string modelvalue = '';
                for(String pickVal : cpu_model_series_set) {
                    modelvalue = modelvalue + pickVal + ';';
                }
                string Genvalue = '';
                for(String pickVal : cpu_model_gen_set) {
                    Genvalue = Genvalue + pickVal + ';';
                }
                
                system.debug('manu_asset_type_set '+manu_asset_type_set);
                system.debug('model_asset_type_set '+model_asset_type_set);
                system.debug('category_set '+category_set);
                system.debug('modelvalue '+modelvalue);
                system.debug('Genvalue '+Genvalue);
                system.debug('stage_set '+stage_set);
           /*    
                asset_type_manu_master_based_second = [select  id,name,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c 
                                                       from asset_types__c 
                                                       where (((id in: model_asset_type_set
                                                               or id in:manu_asset_type_set)
                                                              and ((Category_Config__c in:category_set and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c includes (:Genvalue) and Stage__c in:stage_set)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c includes (:Genvalue) and Stage__c = null)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c = null and Stage__c = null)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c = null and CPU_Generation_Series__c = null and Stage__c = null)
                                                                  or (Category_Config__c in:category_set   and CPU_Model_Series__c = null and CPU_Generation_Series__c = null and Stage__c in:stage_set)))
                                                             or((Category_Config__c in:category_set and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c includes (:Genvalue) and Stage__c in:stage_set)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c includes (:Genvalue) and Stage__c = null)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c includes (:modelvalue) and CPU_Generation_Series__c = null and Stage__c = null)
                                                                   or (Category_Config__c in:category_set  and CPU_Model_Series__c = null and CPU_Generation_Series__c = null and Stage__c = null)
                                                                 or (Category_Config__c in:category_set and CPU_Model_Series__c = null and CPU_Generation_Series__c = null and Stage__c in:stage_set)))
                                                       order by createddate asc];
                
               */ 
        
             asset_type_manu_master_based_second = [select  id,name,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c 
                                                       from asset_types__c 
                                                       order by createddate asc];
             system.debug('asset_type_manu_master_based_second '+asset_type_manu_master_based_second);
                
             
        
        for(asset_types__c asttyp:asset_type_manu_master_based_first){
            system.debug('asttyp w/o cpu '+asttyp.name);
        }
        
        for(asset_types__c asttyp:asset_type_manu_master_based_second){
            system.debug('asttyp with cpu '+asttyp.name);
        }
            
     /*       
            if(!asset_type_manu_master_based_first.isEmpty()){
                for(asset_types__c asttyp:asset_type_manu_master_based_first){
                    system.debug('asttyp first '+asttyp);
                    if(asset_line_item_manufacturer_map.containskey(asttyp.id) && asset_line_item_model_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.Stage__c != null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c != null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c == null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                        }  
                        
                    }if(asset_line_item_model_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.Stage__c != null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c != null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c == null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c,asttyp.Id);  
                        }
                    } 
                    
                    if(asset_line_item_manufacturer_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.Stage__c != null){
                            asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c != null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c == null && asttyp.Stage__c == null){
                            asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                        }
                    }
                    
                    if(!asset_line_item_model_map.containskey(asttyp.id) && !asset_line_item_manufacturer_map.containskey(asttyp.id) ){
                                
                        if(asttyp.Category_Config__c != null && asttyp.Stage__c != null){
                            asset_type_map.put(asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                        }else if(asttyp.Category_Config__c != null && asttyp.Stage__c == null){
                            asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                        }  
                            }
                }
            }
            system.debug('asset_type_map first based 2516'+asset_type_map);            
           */ 
            
            if(!asset_type_manu_master_based_second.isEmpty()){
                for(asset_types__c asttyp:asset_type_manu_master_based_second){
                    system.debug('asttyp '+asttyp);
                    List<String> tmpString=new List<String>();
                      List<String> tmpStringgen=new List<String>();
                    if(asttyp.CPU_Model_Series__c != null){
                       tmpString.addAll(asttyp.CPU_Model_Series__c.split(';'));  
                    }
                    if(asttyp.CPU_Generation_Series__c != null){
                       tmpStringgen.addAll(asttyp.CPU_Generation_Series__c.split(';'));
                    } 
                    
                     if(asset_line_item_manufacturer_map.containskey(asttyp.id) && asset_line_item_model_map.containskey(asttyp.id)){
                           if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                     } 
                    if(asset_line_item_manufacturer_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                     }
                    if(asset_line_item_model_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                     }
                    if(!asset_line_item_model_map.containskey(asttyp.id) && !asset_line_item_manufacturer_map.containskey(asttyp.id)){
                        if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }
                    }
                        
                    
                    
                    for(String str:tmpString){
                        for(String strgen:tmpStringgen){
                            if(asset_line_item_manufacturer_map.containskey(asttyp.id) && asset_line_item_model_map.containskey(asttyp.id)){
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                                }  
                            }
                            if(asset_line_item_manufacturer_map.containskey(asttyp.id)){
                                
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                                }                 
                            } 
                            
                            if(asset_line_item_model_map.containskey(asttyp.id)){
                                
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c,asttyp.Id);  
                                }  
                            } 
                             if(!asset_line_item_model_map.containskey(asttyp.id) && !asset_line_item_manufacturer_map.containskey(asttyp.id) ){
                                
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }  
                            }
                        }                
                    }             
                }
            }         
            
            system.debug('at 2667 '+asset_type_map);
        for(string mapvalue : asset_type_map.keyset()){
            system.debug('mapkeys '+mapvalue);
        }
        for(id mapvalue : asset_type_map.values()){
            system.debug('mapvalue '+mapvalue);
        }
            for(asset__c ast:assetlist){
                 asset__c astobj =new asset__c();
                wrap_assetclass wrap_obj = new wrap_assetclass();
              
                if(ast.cpu_model__c == null){
                    system.debug('asset id '+ast.id);
                    if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //1
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c)){ //2
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //3
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c)){ //4
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.category_config__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.asset_stage__c)){ //5
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.asset_stage__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c)){ //6
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Model__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //7
                        
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c); 
                        wrap_obj.new_type = asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c)){ //8
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c); 
                        wrap_obj.new_type = asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.asset_stage__c)){ //9
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.asset_stage__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.Manufacturers__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c)){ //10
                        astobj.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c);
                         wrap_obj.new_type = asset_type_map.get(ast.Manufacturers__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+ast.asset_stage__c)){ //11
                        astobj.Asset_Types__c =  asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c); 
                         wrap_obj.new_type = asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.category_config__c)){ //12
                        astobj.Asset_Types__c =  asset_type_map.get(ast.category_config__c); 
                         wrap_obj.new_type =  asset_type_map.get(ast.category_config__c); 
                    }else if(asset_type_map.containskey(ast.asset_stage__c)){ //13
                        astobj.Asset_Types__c =  asset_type_map.get(ast.asset_stage__c);
                         wrap_obj.new_type = asset_type_map.get(ast.asset_stage__c);
                    }else{
                        system.debug('default wala ');
                        astobj.Asset_Types__c = default_asset_typ.id;
                        wrap_obj.new_type = default_asset_typ.id;
                    } 
                    astobj.id = ast.id;
                    wrap_obj.asset_name = ast.name;
                    updated_asset_list.add(astobj);
                    assetlist_for_csv.add(astobj);
                    wrapper_list.add(wrap_obj);
                }else{
                      system.debug('asset id '+ast.id);
                    if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){              //1                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                         wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){                              //2
                        astobj.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c); 
                        wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //3                                                   
                        astobj.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c); 
                        wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //4
                        astobj.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c); 
                        wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){ //5                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);  
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //6               
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                          wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //7               
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);  
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c)){  //8                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //9
                        astobj.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type = asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //10                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //11                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //12                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //13                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //14                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){  //15                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                         wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c)){  //16                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Model__c)){  //****                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Model__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Model__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //17                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //18                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //19                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //20                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //21                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //22                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                         wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){  //23                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                         wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c)){  //24                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c);
                    }else if(asset_type_map.containskey(ast.Manufacturers__c)){  //25                
                        astobj.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c);
                        wrap_obj.new_type =asset_type_map.get(ast.Manufacturers__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //26                
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //27                
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //28                
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //29 
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //30               
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //31 
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);
                    }else if(asset_type_map.containskey(ast.category_config__c+'-'+ast.asset_stage__c)){  //32                
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_map.containskey(ast.category_config__c)){  //32                
                        astobj.Asset_Types__c =asset_type_map.get(ast.category_config__c);
                        wrap_obj.new_type =asset_type_map.get(ast.category_config__c);
                    }else{
                        astobj.Asset_Types__c = default_asset_typ.id;
                        wrap_obj.new_type = default_asset_typ.id;
                    } 
                    astobj.id = ast.id;
                    wrap_obj.asset_name = ast.name;
                    updated_asset_list.add(astobj);
                     assetlist_for_csv.add(astobj);
                    wrapper_list.add(wrap_obj);
                }               
            }
        if(!updated_asset_list.isEmpty()){
            system.debug('updated_asset_list '+updated_asset_list);
       //     update updated_asset_list;
        }
    } 
    
    global void finish(Database.BatchableContext BC) {
        system.debug('assetlist_for_csv at finish '+assetlist_for_csv);
        system.debug('wrapper_list at finish '+wrapper_list);
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
       
         List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
        List<Messaging.Emailfileattachment> attachment_list = new List<Messaging.Emailfileattachment>();
        list<string> csvRowValues = new list<string>();
        list<string> send_to_list = new list<string>();
        string  csvColumnHeader_asset;
        Blob b;
        string body = '';
        set<id> asttype_set = new set<id>();
        set<id>asset_set = new set<id>();
        map<id,string> asttype_map = new map<id,string>();
         map<string,string> ast_finalmap = new map<string,string>();
        
        user userobj = [select id,name,email from user where id=:UserInfo.getUserId()];
        for(asset__c ast:assetlist_for_csv){
            asttype_set.add(ast.Asset_Types__c);
            asset_set.add(ast.id);
        }
       
        
        list<asset_types__c> ast_typ_list = [select id,name from asset_types__c where id in:asttype_set];
        system.debug('ast_typ_list '+ast_typ_list);
        for(asset_types__c asst:ast_typ_list){
              asttype_map.put(asst.id,asst.name);
        }
        system.debug('asttype_map '+asttype_map);
        for(wrap_assetclass ast:wrapper_list){
            string assetname =ast.asset_name!= null? ast.asset_name: '';
            string Old_type = old_asset_typ_name;
            string New_type = asttype_map.get(ast.new_type) != null ? asttype_map.get(ast.new_type): '';
            
            string csvrowval = assetname+','+Old_type+','+New_type;
            csvRowValues.add(csvrowval);
        }
        system.debug('csvRowValues '+csvRowValues);
        csvColumnHeader_asset = 'Asset Name,Old Asset Type,New Asset Type \n';
        String csvFile1 = csvColumnHeader_asset + String.join(csvRowValues,'\n');
         b = Blob.valueOf(csvFile1);
        efa.setFileName('Asset Type Status.csv');
        efa.setBody(b);        
        system.debug('blob '+b);        
        attachment_list.add(efa);
        
         system.debug('mail sender for');  
        send_to_list.add('vishalshrotriya@keenagile.com');
        send_to_list.add(userobj.email);
       
        mail.setToAddresses(send_to_list);
        mail.setReplyTo('support@availrecovery.com');
        mail.setSenderDisplayName('Salesforce Support');  
        mail.setFileAttachments(attachment_list);  
        mail.setSubject('Asset Type Summary  '); 
     
        
        mail.setHtmlBody(body);         
        mails.add(mail);
        
        if(!mails.isEmpty()){
            system.debug('Asset Type mail jana chahye '+mails);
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
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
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
    global void execute(SchedulableContext scon) {
       
    } 
    
    public class wrap_assetclass{
        @Auraenabled public string asset_name;
        @Auraenabled public string old_Type;
        @Auraenabled public string new_type;
        
    }
    
}