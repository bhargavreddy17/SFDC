//Emp 1100
@istest
public class AssetAttributeController_Test {
    
    @istest static void method1(){

        
        Test.startTest();
        List<Asset__c> assetsList = new List<Asset__c>();
        Asset__c asset = TestDataFactory.CreateAsset(True);
        AssetAttributeController.getInitData(asset.Id);
        Test.stopTest();
    }
    
}