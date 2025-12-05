global class batch_salesorder_update_asset implements Database.Batchable<sObject>{
    public list<Asset__c> listofAssetUpdate = new list<Asset__c>();
    public boolean skipAssetTrigger = false;
    public set<id> set_salesorder_id =new set<id>();
    global	batch_salesorder_update_asset(list<Asset__c> listofAssetUpdate, boolean skipAssetTrigger,set<id> set_salesorder_id) {
        this.listofAssetUpdate = listofAssetUpdate;
        this.skipAssetTrigger =skipAssetTrigger;
        this.set_salesorder_id=set_salesorder_id;
    }
    global list<Asset__c> start(Database.BatchableContext BC) {      
        return listofAssetUpdate;
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {        
        RecursiveTriggerHandler.skip_all_asset_trigger = this.skipAssetTrigger;
        update astList;       
    }     
    global void finish(Database.BatchableContext BC) { 
        SalesOrderAssetsCntrl.update_salesorder_total_sold_value(set_salesorder_id);
        SalesOrderAssetsCntrl.update_salesorder_pending_package_of_asset(set_salesorder_id);
    }
}