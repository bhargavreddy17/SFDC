public class create_asset_types_lwc_cntrl {
    
    @AuraEnabled
    public static string create_record(string category_id   
                                     ,string stage 
                                     ,string cpu_model
                                     ,string cpu_gen
                                     ,boolean default_type
                                     ,list<string> manufacture_list){
        system.debug('cpu_model '+cpu_model);
        system.debug('cpu_gen '+cpu_gen);
        system.debug('category_id '+category_id);
        system.debug('manufacture_list '+manufacture_list);
        string asst_typ_id = '';
        list<Asset_Type_Manufacturer__c> asset_line_item_list = new list<Asset_Type_Manufacturer__c>();
        list<Asset_Type_Model__c> asset_model_list = new list<Asset_Type_Model__c>();                                 
        
        
        Asset_Types__c asset_type_obj = new Asset_Types__c();
        if(category_id != ''){
            asset_type_obj.Category_Config__c =  category_id;  
        }
        if(cpu_model != null){
            asset_type_obj.CPU_Model_Series__c = cpu_model;
        }
        if(stage != null){
            asset_type_obj.Stage__c = stage; 
        }
        if(default_type != null){
            asset_type_obj.Default__c = default_type;  
        }
        if(cpu_gen != null){
            asset_type_obj.CPU_Generation_Series__c = cpu_gen;
        }
        
        insert asset_type_obj;
         asst_typ_id = asset_type_obj.id;                                  
        
       set<id> manu_set = new set<id>();     
        set<id> model_set = new set<id>();  
                                         
       if(!manufacture_list.isEmpty()){
                                             
           for(string str:manufacture_list){
                Id recordId = Str;
               if(recordId.getSObjectType().getDescribe().getName() == 'Manufacturer__c'){
                   manu_set.add(str);
               }else if(recordId.getSObjectType().getDescribe().getName() == 'Master_item__c'){
                  model_set.add(str); 
               } 
           }
        system.debug('manu_set '+manu_set);
           system.debug('model_set '+model_set);
        Asset_Types__c asset_type_created_obj = [select id,name from Asset_Types__c where id =:asset_type_obj.id];
      
        list<manufacturer__c> manufacture_queried_list = [select id,name from manufacturer__c where id in:manu_set];
           list<Master_item__c> model_queried_list = [select id,name from Master_item__c where id in:model_set];
        if(!manufacture_queried_list.isEmpty()){
            for(manufacturer__c manu:manufacture_queried_list){
                Asset_Type_Manufacturer__c ast_manu_obj = new Asset_Type_Manufacturer__c();
                ast_manu_obj.Manufacturer__c = manu.id;
                ast_manu_obj.Asset_Types__c = asset_type_created_obj.id;
                ast_manu_obj.Name = asset_type_created_obj.name+'-'+ manu.name;
                asset_line_item_list.add(ast_manu_obj);
                system.debug('asset_line_item_list '+asset_line_item_list);
            } 
        }
           
           if(!model_queried_list.isEmpty()){
               for(Master_item__c manu:model_queried_list){
                   Asset_Type_Model__c ast_model_obj = new Asset_Type_Model__c();
                   ast_model_obj.Master_Item__c = manu.id;
                   ast_model_obj.Asset_Types__c = asset_type_created_obj.id;
                   ast_model_obj.Name = asset_type_created_obj.name+'-'+ manu.name;
                   asset_model_list.add(ast_model_obj);
               } 
           }   
                                         
         if(!asset_line_item_list.isEmpty()){
           insert asset_line_item_list; 
         } 
           if(!asset_model_list.isEmpty()){
           insert asset_model_list; 
         } 
  
   //        return '';
       }

         system.debug(' at 806 '+asst_typ_id );
         return asst_typ_id;
                                        
    }
    
}