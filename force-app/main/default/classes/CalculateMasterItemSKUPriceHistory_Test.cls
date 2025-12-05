@isTest
public class CalculateMasterItemSKUPriceHistory_Test {
    @isTest(seeAllData=true)
    Static void method(){
         String CRON_EXP = '0 0 0 15 3 ? *';
         //Sales_Order_Item__c mi = testdatafactory.salesorderitemwithoutPackage(true);
        Test.startTest();
        
         String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new CalculateMasterItemSKUPriceHistory());
        Test.stopTest();
       
    } 

}