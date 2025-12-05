@isTest
public class sales_order_package_cntrl_test {
   @isTest 
    public static void sales_order_package(){
       
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        List<Asset__c> assetsList = new List<Asset__c>();
        List<Id> lotId = new List<Id>();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        contactobj.Email='test@abc.com';
        update contactObj;
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Test.startTest(); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id,catConfigObj.id );
        
        Sales_Order__c so = new Sales_Order__c();
        so.Account__c = acc.id;
        so.Type__c = 'Resale';
        so.SODate__c = system.today();
        insert so;
        set<id> set_of_so_id =new set<id>();
        set_of_so_id.add(so.id);
        SO_Package__c sop = new SO_Package__c();
        sop.Sales_Order__c = so.id;
        sop.Name = 'xyz';
        insert sop;
        set<id> set_of_sop_id =new set<id>();
        set_of_sop_id.add(sop.id);
        assetObj.Asset_Stage__c='Resale';
        update assetObj;
        assetObj.Sales_Order_Number__c=so.id;
        assetObj.SOPackage__c=sop.id;
        update assetObj;
         sop.Package_Length__c = 11;
        sop.Package_Height__c = 11;
        sop.Package_Width__c  = 11;
        sop.Package_Stage__c ='Shipped';
        update sop;
      //  sales_order_package_controller.test(); 
        
        Database.executebatch(new batch_asset_update_by_sopackage(set_of_sop_id,true,set_of_so_id), 200);
        test.stopTest();
    }

}