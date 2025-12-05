@isTest
public class asset_new_location_test {
@isTest
    public static void asset_new(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Cat_Subcat_Config__c configObj=TestDataFactory.createcategory(true);
        List<Asset__c> assetsList = new List<Asset__c>();
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',false);
        Insert location;
        RecursiveTriggerHandler.isFirstTime = true;
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='DELL'; 
        insert mnf;
        Asset__c asset = TestDataFactory.CreateAsset(True);
        string ast='As';
         test.startTest();
        asset_new_location.get_asset(ast);
        asset_new_location.findloc(ast);
        asset_new_location.update_asset(New list<Asset__c>{asset},location.id);
       test.stopTest();
    }
}