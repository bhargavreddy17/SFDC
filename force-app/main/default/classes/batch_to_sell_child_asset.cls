global class batch_to_sell_child_asset implements Schedulable, Database.Batchable<sObject>{    
    
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        string query ='select id,Parent_Asset__c,Parent_Asset__r.Sales_Order_Number__c ,Parent_Asset__r.SOPackage__c,Sales_Order_Number__c,Asset_Stage__c,Parent_Asset__r.Asset_Stage__c from Asset__c where Parent_Asset__c != null and (Sales_Order_Number__c = null OR SOPackage__c = null) AND In_Parent_Asset__c=true And Parent_Asset__r.Sales_Order_Number__c !=null And (Parent_Asset__r.Asset_Stage__c =\'Sold\' or Parent_Asset__r.Asset_Stage__c =\'Recycled Out\'  or Parent_Asset__r.Asset_Stage__c =\'Packaging\')' ;
        
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> new_list_asset) {
        system.debug('astList '+new_list_asset);
        system.debug('astList size'+new_list_asset.size());
        set<id> parent_asset_set = new set<id>();
        for(asset__c ast:new_list_asset){
            parent_asset_set.add(ast.Parent_Asset__c);
        }
        list<Asset__c> assetlists =new list<Asset__c>();
        for(Asset__c current_asset:new_list_asset){
            Asset__c asset = new Asset__c();
            asset.id=current_asset.id;
            asset.Asset_Stage__c=current_asset.Parent_Asset__r.Asset_Stage__c;
            asset.Sales_Order_Number__c = current_asset.Parent_Asset__r.Sales_Order_Number__c;
    //        if(current_asset.Parent_Asset__r.SOPackage__c != null){
               asset.SOPackage__c = current_asset.Parent_Asset__r.SOPackage__c;	  
    //        }
           
            assetlists.add(asset);             
        }
        if(!assetlists.isEmpty()){
            RecursiveTriggerHandler.skip_all_asset_trigger = true;
            update assetlists;
            system.debug('astList size'+assetlists);
            system.debug('astList size'+assetlists.size());
        }
        
        
    } 
    
    global void finish(Database.BatchableContext BC) {
        
    }
    global void execute(SchedulableContext scon) {
        batch_to_sell_child_asset be = new batch_to_sell_child_asset();
        database.executeBatch(be,200);
    }
}