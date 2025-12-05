@istest
public class salesorder_asset_detail_lwc_cntrl_test {
    @istest
    public static void test_method(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
 //       Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
        Asset__c assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id,lotObj.id,catConfigObj.id); 
        Sales_Order__c SOObj = new Sales_Order__c();
        SOObj.Account__c = accountObj.id;
        SOObj.so_stage__c='new';
        insert SOObj;
         system.debug('SOObj 1'+SOObj);
      
        
        SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
      
        assetObj.Sales_Order_Number__c = SOObj.id;
        assetObj.SOPackage__c = sop.id;
        update assetObj;
        SOObj.SO_Stage__c= 'Packaging';
        update SOObj;
        system.debug('SOObj 3'+SOObj);
        salesorder_asset_detail_lwc_cntrl.asset_details(SOObj.id);
        
    }

}