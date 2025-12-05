public class Asset_type_trigger_cntrl {
    
    public static void beforeInsert(list<Asset_Types__c> new_list_asset_type, list<Asset_Types__c> old_list_asset_type
                                    , map<id,Asset_Types__c> new_map_asset_type, map<id,Asset_Types__c> old_map_asset_type)
    {
         check_for_default(new_list_asset_type);
         default_type_validation(new_list_asset_type);
    }
    
    public static void beforeupdate(list<Asset_Types__c> new_list_asset_type, list<Asset_Types__c> old_list_asset_type
                                    , map<id,Asset_Types__c> new_map_asset_type, map<id,Asset_Types__c> old_map_asset_type)
    {
        
          default_type_validation(new_list_asset_type);
    }
    
    public static void beforedelete(list<Asset_Types__c> new_list_asset_type, list<Asset_Types__c> old_list_asset_type
                                    , map<id,Asset_Types__c> new_map_asset_type, map<id,Asset_Types__c> old_map_asset_type)
    {
        
    }
    
    public static void afterInsert(list<Asset_Types__c> new_list_asset_type, list<Asset_Types__c> old_list_asset_type
                                   , map<id,Asset_Types__c> new_map_asset_type, map<id,Asset_Types__c> old_map_asset_type)
    {
       
    }
    
    public static void afterUpdate(list<Asset_Types__c> new_list_asset_type, list<Asset_Types__c> old_list_asset_type
                                   , map<id,Asset_Types__c> new_map_asset_type, map<id,Asset_Types__c> old_map_asset_type)
    {
        
    }
    
    
    public static void check_for_default(list<Asset_Types__c> new_list_asset_type){
         try{
        set<id> asset_type_set = new set<id>();
        list<Asset_Types__c> asset_type_list = new list<Asset_Types__c>();
        for(Asset_Types__c ast_typ:new_list_asset_type){
            if(ast_typ.default__c == true){
                asset_type_set.add(ast_typ.Id);
            }
        }
        
        if(!asset_type_set.isEmpty()){
           asset_type_list =[select id from Asset_Types__c where default__c = true 
                                                  AND id not in:asset_type_set];
        }
        
        if(!asset_type_list.isEmpty()){
            for(Asset_Types__c ast:new_list_asset_type){
                ast.adderror('Default Asset Type already exists');
            }
        }
         }
        catch(Exception ex)
        {
                        
        }
        
    }
    
    public static void default_type_validation(list<Asset_Types__c> new_list_asset_type){
        for(Asset_Types__c ast_typ:new_list_asset_type){
            if(ast_typ.default__c == true){
                if(ast_typ.Category_Config__c != null 
                   || ast_typ.stage__c != null 
                   || ast_typ.CPU_Generation_Series__c != null 
                   || ast_typ.CPU_Model_Series__c != null){
                   ast_typ.adderror('Default Asset Type should have all field values as blank');  
                }
            }
        }
    }
    
    

}