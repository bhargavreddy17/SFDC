@istest
public class HelperCheckDefaultShippingAonLoc_Test {
    @istest static void ShowError(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        list<Location__c> loclist = New list<Location__c>();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accountObj.id);
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
        Location__c loc = testdatafactory.CreateLocation(true);
        loclist.add(loc);
        
        HelperCheckDefaultShippingAonLoc.ShowError(loclist);
        loc.Type__c = 'Warehouse';
        update loc;
        
        Lot__c lotObj = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObj, contactObj.Id
                                          , loc.id, accountAddress.Id, true);
        lotobj.Processing_Center__c = 'texas';
    //    update lotobj;
        Test.startTest();
        
        asset_types__c ast_typ_obj = new asset_types__c();
        ast_typ_obj.Default__c = true;
        insert ast_typ_obj;
        Asset__c assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id,lotObj.id,catConfigObj.id); 
        
        loc.Type__c = 'Box';
        loc.Category_Config__c = catConfigObj.id;
        loc.Asset_Types__c = ast_typ_obj.id;
        update loc;
        
        Location__c lc = new Location__c();
        lc.Name = 'SFDC_1';
        lc.Type__c='Pallet';
        Insert lc;
        loc.Parent_Location__c = lc.id;
        loc.Sales_Order__c = SOObj.id;
        assetObj.Location__c = loc.id;
        update assetObj;
        update loc;
        lc.Type__c='warehouse';
        update lc;
        loc.Type__c = 'lane';
        update loc;
        loc.Type__c = 'station';
        update loc;
        loc.Type__c = 'shelf';
        update loc;
        lc.Type__c = 'lane';
        update loc;
        loc.Type__c = 'pallet';
        update loc;
        HelperCheckDefaultShippingAonLoc.test_method();
        Test.stopTest();        
        
    }
}