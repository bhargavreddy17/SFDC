@isTest
public class AssetNextStepUpdateCntrl_Test {
    @isTest
    static void testNextStep(){
        Test.startTest();
        Asset__c Asset;
        AssetNextStepUpdateCntrl.initializeScreen('recordId');
        
        Test.stopTest();
    }
    
}