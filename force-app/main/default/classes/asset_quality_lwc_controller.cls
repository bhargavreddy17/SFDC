public class asset_quality_lwc_controller {
    
    @AuraEnabled
    public static list<Asset_Wrapper> get_asset_list_based_on_location(id loc_id){
        list<Asset_Wrapper> asst_Wrapper_list =new list<Asset_Wrapper>();
        list<asset__c> astlist = [select id,name,model__r.name,Model__r.Memory_Capacity__c
                                  ,Installed_Storage_Capacity_GB__c,serial_number__c,
                                  condition__c,Asset_Stage__c from asset__c where location__c =:loc_id];
        for(asset__c asst: astlist){
            Asset_Wrapper wrap_obj = new Asset_Wrapper();
            wrap_obj.Id = asst.id;
            wrap_obj.asset_name = asst.name;
            wrap_obj.asset_stage = asst.Asset_Stage__c;
            wrap_obj.asset_storage = asst.Installed_Storage_Capacity_GB__c;
            wrap_obj.asset_part_number = asst.model__r.name;
            wrap_obj.asset_condition = asst.condition__c;
            wrap_obj.asset_serial_number = asst.serial_number__c;
            wrap_obj.asset_memory_capacity = asst.Model__r.Memory_Capacity__c;
            asst_Wrapper_list.add(wrap_obj);
        } 
        return asst_Wrapper_list;
    }
    
    @AuraEnabled
    public static list<Asset_Wrapper> get_asset_based_on_asset_id(id asset_id){
        list<Asset_Wrapper> asst_Wrapper_list =new list<Asset_Wrapper>();
        list<asset__c> astlist = [select id,name,model__r.name,Model__r.Memory_Capacity__c
                                  ,Installed_Storage_Capacity_GB__c,serial_number__c,
                                  condition__c,Asset_Stage__c from asset__c where id =:asset_id];
        
        for(asset__c asst: astlist){
            Asset_Wrapper wrap_obj = new Asset_Wrapper();
            wrap_obj.Id = asst.id;
            wrap_obj.asset_name = asst.name;
            wrap_obj.asset_stage = asst.Asset_Stage__c;
            wrap_obj.asset_storage = asst.Installed_Storage_Capacity_GB__c;
            wrap_obj.asset_part_number = asst.model__r.name;
            wrap_obj.asset_condition = asst.condition__c;
            wrap_obj.asset_serial_number = asst.serial_number__c;
            wrap_obj.asset_memory_capacity = asst.Model__r.Memory_Capacity__c;
            asst_Wrapper_list.add(wrap_obj);
        } 
        return asst_Wrapper_list;
    }
    
    public class Asset_Wrapper {
        
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public String asset_name;
        @AuraEnabled
        public String asset_stage;
        @AuraEnabled
        public String asset_part_number;
        @AuraEnabled
        public decimal asset_storage;
        @AuraEnabled
        public String asset_condition;
        @AuraEnabled
        public String asset_serial_number;
        @AuraEnabled
        public String asset_memory_capacity;
    }
    
    @AuraEnabled
    public static list<Asset_Wrapper> get_default_asset(id asset_id){
        id user_id = UserInfo.getUserId();
        list<asset__c> astlist = new list<asset__c>();
        list<Asset_Wrapper> asst_Wrapper_list =new list<Asset_Wrapper>();
        
        user user_obj = [SELECT Id,state FROM User where id=:user_id];
        if(user_obj.state =='Arizona'){
            system.debug('arizona');  
            astlist = [select id,name,model__r.name,Model__r.Memory_Capacity__c
                       ,Installed_Storage_Capacity_GB__c,serial_number__c,
                       condition__c,Asset_Stage__c 
                       from asset__c 
                       where Asset_Stage__c ='QC'
                       AND Processing_Center__c = 'Arizona'];   
        }else if(user_obj.state =='Texas'){
            system.debug('texas');
            astlist = [select id,name,model__r.name,Model__r.Memory_Capacity__c
                       ,Installed_Storage_Capacity_GB__c,serial_number__c,
                       condition__c,Asset_Stage__c 
                       from asset__c 
                       where Asset_Stage__c ='QC'
                       AND Processing_Center__c = 'Texas']; 
        } 
        for(asset__c asst: astlist){
            Asset_Wrapper wrap_obj = new Asset_Wrapper();
            wrap_obj.Id = asst.id;
            wrap_obj.asset_name = asst.name;
            wrap_obj.asset_stage = asst.Asset_Stage__c;
            wrap_obj.asset_storage = asst.Installed_Storage_Capacity_GB__c;
            wrap_obj.asset_part_number = asst.model__r.name;
            wrap_obj.asset_condition = asst.condition__c;
            wrap_obj.asset_serial_number = asst.serial_number__c;
            wrap_obj.asset_memory_capacity = asst.Model__r.Memory_Capacity__c;
            asst_Wrapper_list.add(wrap_obj);
        }
        
        return asst_Wrapper_list;  
        
    }
    
}