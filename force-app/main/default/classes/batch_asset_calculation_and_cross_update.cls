global class batch_asset_calculation_and_cross_update implements
	Database.Batchable<sObject>{
		 global Database.QueryLocator start(Database.BatchableContext bc) {

        	return Database.getQueryLocator(
            'Select id from Asset__c where DummyDate__c = null ORDER BY CreatedDate DESC limit '+label.batch_calc_records_limit
       		 );
   		 }
        global void execute(Database.BatchableContext bc, List<Asset__c> scope){
            List<Asset__c> asset_list= new List<Asset__c>();
            for(Asset__c asset_obj:scope){
                Asset__c asset = new Asset__c();
                asset.id=asset_obj.id;
                asset.DummyDate__c=system.now();
                asset_list.add(asset);
            }
            update asset_list;
        }
        global void finish(Database.BatchableContext bc){
			
    }
}