@isTest
public class assetLocationVerifyMove_Test {
    @isTest
    public static void assetLocation(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Cat_Subcat_Config__c configObj=TestDataFactory.createcategory(true);
        List<Asset__c> assetsList = new List<Asset__c>();
        Location__c location = TestDataFactory_New.createLocation(false, 'Box',false);
        Insert location;
        RecursiveTriggerHandler.isFirstTime = true;
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='DELL'; 
        insert mnf;
        Asset__c asset = TestDataFactory.CreateAsset(True);
        string ast='As';
         test.startTest();
		assetLocationVerifyMove.asset_records(location.id,New list<string>{asset.id});
        assetLocationVerifyMove.update_asset(New list<id>{asset.id},location.id);
       test.stopTest();
    }

}