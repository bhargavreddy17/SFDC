global class Asset_Sold_Update_By_Salesorder implements Database.Batchable<sObject>{
    public list<Asset__c> listofAssetUpdate = new list<Asset__c>();
    public boolean skipAssetTrigger = false;
	global	Asset_Sold_Update_By_Salesorder(list<Asset__c> listofAssetUpdate, boolean skipAssetTrigger) {
		this.listofAssetUpdate = listofAssetUpdate;
        this.skipAssetTrigger =skipAssetTrigger;
}
    global list<Asset__c> start(Database.BatchableContext BC) {      
        return listofAssetUpdate;
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {        
        commisionCalculationService.skipAssetTrigger = this.skipAssetTrigger;
        update astList;
		system.debug('in batch so asset');        
    }     
    global void finish(Database.BatchableContext BC) {
    }
}