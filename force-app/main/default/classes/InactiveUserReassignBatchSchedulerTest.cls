/*
*********************************************************
Apex Class Name    : InactiveUserReassignBatchSchedulerTest
Created Date       : May 10, 2025
@description       : This class used for InactiveUserReassignBatchSchedulerTest Class.
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   10-05-2025	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
private class InactiveUserReassignBatchSchedulerTest {
    @isTest
    Public static void testBatchExecution(){
        Test.startTest();
        String cronExpression = '0 0 0 1 1 ? 2026'; // Future date
        String jobId = System.schedule('Test Reassign Scheduler', cronExpression, new InactiveUserReassignBatchScheduler());
        InactiveUserReassignBatchScheduler scheduler = new InactiveUserReassignBatchScheduler();
        scheduler.execute(null); // Simulate the scheduled execution
        Test.stopTest();
    }  
}