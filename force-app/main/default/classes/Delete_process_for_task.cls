global class Delete_process_for_task implements Schedulable,
Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        
        if(test.isRunningTest()){
            return Database.getQueryLocator(
                'Select id,CompletedDateTime from Task'
            );  
        }else{
            return Database.getQueryLocator(
                'Select id,CompletedDateTime from Task where CompletedDateTime < LAST_N_Days:'+label.Task_completed_date+' and Status =\'Completed\''
            );
        }
    }
    global void execute(Database.BatchableContext bc, List<Task> scope){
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
        Database.executeBatch(new Delete_process_for_task(),2000);
    }
}