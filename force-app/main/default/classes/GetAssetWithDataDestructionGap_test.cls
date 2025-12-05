@istest
public class GetAssetWithDataDestructionGap_test {
@istest(SeeAllData=true)
    public static void getassetwithdd(){
        Test.startTest();
    /*     Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        lotobj.Lot_Status__c='Complete';
        update lotobj;
        system.debug('lotObj'+lotObj); */
        
        GetAssetWithDataDestructionGap.count_of_assets();
        Test.stopTest();
    }
}