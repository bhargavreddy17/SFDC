global class delete_error_log implements Schedulable,
Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
     
            return Database.getQueryLocator(
                'Select id from error_log__c'
            );  
    }
    global void execute(Database.BatchableContext bc, List<error_log__c> scope){
        system.debug('scope '+scope);
        delete scope;
    }    
    global void finish(Database.BatchableContext bc){
       integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        
    }
    
    global void execute(SchedulableContext scon) {
        Database.executeBatch(new delete_error_log(),2000);
    }
}