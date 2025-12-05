@isTest
public class CalculationsofMasterItem_Test {
    @isTest(seeAllData=True)
    Static void method(){
         String CRON_EXP = '0 0 0 15 3 ? *';
         //Sales_Order_Item__c mi = testdatafactory.salesorderitemwithoutPackage(true);
        Test.startTest();
         String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new CalculationsofMasterItem());
        Test.stopTest();
       
    } 
}