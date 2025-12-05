@istest
public class batch_asset_calc_and_cross_update_test {
@istest
    public static void method1(){
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Test.startTest(); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id );
         Database.executeBatch(new batch_asset_calculation_and_cross_update(),1);
        Test.stopTest();
    }
}