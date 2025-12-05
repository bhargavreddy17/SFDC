public class master_item_edit_lwc_cntrl {
    
    @AuraEnabled    
    public static wrap_data get_category_attributes(Id master_id, list<string> category_id){
        list<Master_Item__c> MasteritemList = New list<Master_Item__c>();
        Master_Item__c Master_obj =[Select Id , Name ,Category_Config__c
                                    from Master_Item__c where Id =:master_id]; 
        system.debug('MSrec');
        system.debug('category_id '+category_id);
        string label_value = label.Default_asset_stage;
        wrap_data wrap_obj = new wrap_data();
        if(category_id.size() == 0){
            system.debug('blank category');
            Cat_Subcat_Config__c Catobj =[Select Id , Name , Category__c ,Subcategory__c,
                                          IsCPU_Model__c,IsMemory_Capacity__c ,
                                          IsHard_Drive_Capacity__c,IsMemory_Speed__c,
                                          IsHard_Drive_Speed__c,IsMemory_Type__c,
                                          IsHard_Drive_Type__c,
                                          IsScreen_Size__c,IsSODIMM__c                  
                                          from Cat_Subcat_Config__c 
                                          where id =:Master_obj.Category_Config__c];
            
            wrap_obj.category_detail = Catobj;
            wrap_obj.label_list = label_value.split(','); 
            return wrap_obj;
        }else{
            set<id> category_set = new set<id>();
            for(string str:category_id){
                category_set.add(str);
            }
            Cat_Subcat_Config__c Catobj =[Select Id , Name , Category__c ,Subcategory__c,
                                          IsCPU_Model__c,IsMemory_Capacity__c ,
                                          IsHard_Drive_Capacity__c,IsMemory_Speed__c,
                                          IsHard_Drive_Speed__c,IsMemory_Type__c,
                                          IsHard_Drive_Type__c,
                                          IsScreen_Size__c,IsSODIMM__c                  
                                          from Cat_Subcat_Config__c 
                                          where id in:category_set];
            wrap_obj.category_detail = Catobj;
            wrap_obj.label_list = label_value.split(','); 
            return wrap_obj; 
        }
        
    }
    
    
    
    public class wrap_data{
        @AuraEnabled public Cat_Subcat_Config__c category_detail {get; set;}
        @AuraEnabled public list<String> label_list {get; set;}
        
    } 
    
    @AuraEnabled    
    public static list<asset__c> get_assets(Id master_id){
        
        list<asset__c> assetlist = [select id,name,asset_stage__c from asset__c where model__c =:master_id ]; 
        return assetlist;
    }
    
    @AuraEnabled
    public static string update_assets(id master_id,
                                     string default_disposition,
                                     list<string> category_id,
                                     list<string> stage_array
                                    ){
                                        
                                        list<aggregateresult> asset_aggregate = new list<aggregateresult>();                                 
                                  
                
                                        system.debug('asset_aggregate '+asset_aggregate);
                                        
                                        
                                        decimal asset_count;
                                        system.debug('master_id '+master_id+'stage_array '+stage_array);
                                        string query ='select count(id) asset_count from asset__c where model__c =:master_id AND Asset_stage__c in:stage_array ';
                                        system.debug('query made '+query);
                                        system.debug('query'+Database.query(query));
                                        
                                        for(aggregateresult aggr:Database.query(query)){
                                            asset_count = (decimal)aggr.get('asset_count'); 
                                            
                                        }
                                        system.debug('asset_count '+asset_count);
                                        if(asset_count == 0){
                                            return 'not started';   
                                        }
                                        Database.executebatch(new batch_update_assets_of_master_item(master_id,default_disposition,category_id,stage_array,asset_count), 200);    
                                        return 'started';
                                    }
    
    
    
    @AuraEnabled
    public static list<wrap_asset_stage_data> getPickListValuesIntoList(){
       List<String> pickListValuesList= new List<String>();
        string label_value = label.Default_asset_stage;
        pickListValuesList = label_value.split(',');
        map<string,string> lable_map = new map<string,string>();
        for(string str: pickListValuesList){
            lable_map.put(str,str);
        }
         list<wrap_asset_stage_data> wrap_list = new list<wrap_asset_stage_data>();
		Schema.DescribeFieldResult fieldResult = Asset__c.asset_stage__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for( Schema.PicklistEntry pickListVal : ple){
            wrap_asset_stage_data wrap_obj = new wrap_asset_stage_data();
            wrap_obj.Asset_stage = pickListVal.getLabel();
            if(lable_map.containskey(pickListVal.getLabel())){
              wrap_obj.default_checked = true;  
            }else{
              wrap_obj.default_checked = false;  
            }
			wrap_list.add(wrap_obj);
		}     
		return wrap_list;
    }
    
    public class wrap_asset_stage_data{
        @AuraEnabled public string Asset_stage {get; set;}
        @AuraEnabled public boolean default_checked {get; set;}
        
    }
    
}