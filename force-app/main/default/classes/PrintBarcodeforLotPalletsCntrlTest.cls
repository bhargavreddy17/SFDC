@isTest
private class PrintBarcodeforLotPalletsCntrlTest {
    
    @isTest
    static void printBarcodeTest(){
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        
        Lot__c lot = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        Lot_Package__c lotObj = TestDataFactory_New.CreateLotPackage(true,lot.id);
        
        ApexPages.currentPage().getParameters().put('assetIds', lotObj.Lot__c);
        
        Test.StartTest(); 
        ApexPages.StandardController sc = new ApexPages.StandardController(lotObj);
        
        PrintBarcodeforLotPalletsCntrl testAccPlan = new PrintBarcodeforLotPalletsCntrl(sc);
        Test.StopTest();
    }
    
}