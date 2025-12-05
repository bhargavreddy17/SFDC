global class batch_SO_update_asset_stage implements Schedulable, Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        string query ='Select id,name,asset_stage__c,sales_order_number__c from asset__c Where sales_order_number__c != null AND Date_Soldd__c != null AND asset_stage__c !=\'Sold\' AND asset_stage__c !=\'Recycled Out\'' ;
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {
        system.debug('astList '+astList);
        system.debug('astList size'+astList.size());
        set<id> sales_order_set = new set<id>();
        list<asset__c>  update_asset_list = new list<asset__c>();
        for(asset__c asst:astList){
            sales_order_set.add(asst.Sales_Order_Number__c);
        }
        
        list<Location__c> loc_list=[Select id, Name from Location__c where Name='Sold' or Name ='Recycled Out'];
        map<String,Id> map_loc = new map<String,Id>();
        for(Location__c loc:loc_list){
            map_loc.put(loc.name,loc.id);
        }
        map<id,sales_order__c> sales_order_map = new map<id,sales_order__c>([select id,name,type__c,SO_Stage__c from sales_order__c where id in:sales_order_set]);
        for(asset__c asst:astList){
            Asset__c ast_obj = new Asset__c();
            ast_obj.id = asst.id; 
            if(sales_order_map.containskey(asst.Sales_Order_Number__c)){
                if(sales_order_map.get(asst.Sales_Order_Number__c).type__c =='Resale'){
                    if(sales_order_map.get(asst.Sales_Order_Number__c).SO_Stage__c == 'New' 
                       || sales_order_map.get(asst.Sales_Order_Number__c).SO_Stage__c == 'Ready For Shipment' 
                       || sales_order_map.get(asst.Sales_Order_Number__c).SO_Stage__c == 'Packaging'){
                           ast_obj.Asset_Stage__c = 'Packaging';  
                       }
                    else{
                        ast_obj.Asset_Stage__c = 'Sold';
                        ast_obj.Location__c = map_loc.get('Sold');
                    }
                } 
                if(sales_order_map.get(asst.Sales_Order_Number__c).type__c =='Recycle'){
                    
                    ast_obj.Asset_Stage__c = 'Recycled Out';
                    ast_obj.Location__c = map_loc.get('Recycled Out');                        
                }
                
            } 
            update_asset_list.add(ast_obj);
        } 
        
        if(!update_asset_list.isEmpty()){
            RecursiveTriggerHandler.skip_all_asset_trigger = true;
            update update_asset_list;
            system.debug('update_asset_list '+update_asset_list);
            system.debug('update_asset_list size'+update_asset_list.size());
        }
    } 
    
    global void finish(Database.BatchableContext BC) {
        
    }
    global void execute(SchedulableContext scon) {
        batch_SO_update_asset_stage be = new batch_SO_update_asset_stage();
        database.executeBatch(be,200); 
    }
}