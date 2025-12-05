global class BatchCommisionCalculation implements Schedulable,
    Database.Batchable<sObject> {
	
    global Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator(
            'Select id from Lot__c limit 1'
        );
    }
    global void execute(Database.BatchableContext bc, List<Lot__c> scope){
		
        commisionCalculationService.commisionCalculator(Date.Today().Month(),Date.Today().Year());
        
    }    
    global void finish(Database.BatchableContext bc){

    }
        
        global void execute(SchedulableContext scon) {
            Database.executeBatch(new BatchCommisionCalculation(),10);
        }
}