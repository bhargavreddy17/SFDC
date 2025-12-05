global class batch_asset_update_by_sopackage implements Database.Batchable<sObject>{
    public boolean skipAssetTrigger = false; 
    public set<id> sopackage_id =new set<id>();
    public set<id> so_id =new set<id>();
    global	batch_asset_update_by_sopackage(set<id>sopackage_id, boolean skipAssetTrigger,set<id>so_id) {
        this.sopackage_id=sopackage_id;
        this.skipAssetTrigger =skipAssetTrigger; 
        this.so_id =so_id;
    }  
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        string query ='select id,SOPackage__c,Sales_Order_Number__c from asset__c where SOPackage__c in :sopackage_id';
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {
        list<Location__c> loc_list=[Select id, Name from Location__c where Name='Sold' or Name ='Recycled Out'];
        map<String,Id> map_loc = new map<String,Id>();
        for(Location__c loc:loc_list){
            map_loc.put(loc.name,loc.id);
        }
        map<id,Sales_Order__c>somap =new map<id,Sales_Order__c>([select id,type__c from Sales_Order__c where id in:so_id]);
        list<asset__c> updatedassetlist=new list<asset__c>();        
        for(asset__c ast:astList){
            asset__c astobj = new asset__c();
            if(somap.get(ast.Sales_Order_Number__c).Type__c == 'Resale'){
                astobj.Location__c = map_loc.get('Sold');
                astobj.Asset_Stage__c = 'Sold';
                astobj.id = ast.id;
                updatedassetlist.add(astobj);
            }else if(somap.get(ast.Sales_Order_Number__c).Type__c == 'Recycle'){
                astobj.Location__c = map_loc.get('Recycled Out');
                system.debug(astobj.Location__c );
                astobj.Asset_Stage__c = 'Sold';
                astobj.id = ast.id;
                updatedassetlist.add(astobj);
            } 
        } 
        RecursiveTriggerHandler.skip_all_asset_trigger = this.skipAssetTrigger;
        if(!updatedassetlist.isEmpty()){
            update updatedassetlist;
        }
    }     
    global void finish(Database.BatchableContext BC) {
        SalesOrderAssetsCntrl.update_salesorder_pending_package_of_asset(so_id);
    }
}