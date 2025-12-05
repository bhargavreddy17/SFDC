@isTest
public class Asset_Return_Lwc_cntrl_test {
    @isTest
    public static void test_method(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        
        Lot__c lotObj2 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , null, accountAddress.Id, true);
        test.startTest();
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        Asset__c assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id,lotObj2.id,catConfigObj.id); 
        string searchId = assetObj.id;
        date recev_date;
        string Idtype1 = 'Asset';
        string Idtype2 = 'Sales Order';
        test.stopTest();
        asset_return__c ast_ret =new  asset_return__c();
        ast_ret.Account__c =accountObj.id;
        ast_ret.Received_Date_Returns__c =date.today();
        ast_ret.Reason__c ='Unknown';
        insert ast_ret;
        
        string asset_ret_id = ast_ret.id;
        list<id> assset_id_list = new list<id>();
        list<asset__c> astlist = [select id from asset__c limit 10];
        for(asset__c ast:astlist){
            assset_id_list.add(ast.id);
        }
        Asset_Return_Lwc_cntrl.Update_assetes(asset_ret_id,assset_id_list,searchId,Idtype1);
        Asset_Return_Lwc_cntrl.Asset_To_Lwc(searchId,Idtype1);
        create_asset_return_lwc_cntrl.create_asset_return(accountObj.id,recev_date,Idtype1);
        create_asset_return_lwc_cntrl.Asset_To_Lwc(searchId,Idtype1);
        create_asset_return_lwc_cntrl.Asset_To_Lwc(searchId,Idtype2);
        create_asset_return_lwc_cntrl.Update_assetes(asset_ret_id,assset_id_list,searchId,Idtype1);
        create_asset_return_lwc_cntrl.Update_assetes(asset_ret_id,assset_id_list,searchId,Idtype2);
        asset_return_asset_update_cntrl.fetch_asset(asset_ret_id);
        asset_return_asset_update_cntrl.fetch_updated_asset(asset_ret_id);
    }
    
}