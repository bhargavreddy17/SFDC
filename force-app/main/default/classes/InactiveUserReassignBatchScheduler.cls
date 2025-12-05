/*
*********************************************************
Apex Class Name    : InactiveUserReassignBatchScheduler
Created Date       : May 10, 2025
@description       : This class used to schedule the InactiveUserReassignBatch Class.
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   10-05-2025	Pradeep Barla							Initial Version
*********************************************************
*/
public class InactiveUserReassignBatchScheduler implements Schedulable {
    
    public void execute(SchedulableContext sc){
        Database.executeBatch(new InactiveUserReassignBatch('Account'));
    }
}