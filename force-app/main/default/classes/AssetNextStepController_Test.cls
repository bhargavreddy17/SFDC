// EMP 1100
@istest
public class AssetNextStepController_Test {
    @istest static void method1(){
        Asset__c Asset;
       AssetNextStepController.initializeScreen('recordId');
        AssetNextStepController.getAssetInfo('recordId');
        AssetNextStepController.updateAssetDetails(Asset);
    }
}