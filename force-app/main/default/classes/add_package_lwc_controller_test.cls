@isTest
public class add_package_lwc_controller_test {
  @isTest 
    public static void add_package_test_method(){
        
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
        Location__c location1 = TestDataFactory_New.createLocation(false,'Box',false);
        Insert location1;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        Test.startTest(); 
  //      Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id,catConfigObj.id );
       
   //     location.Type__c = 'Box';
   //     update location;
   //     
        asset_types__c default_asset_typ = new  asset_types__c();
        default_asset_typ.Default__c =true;
        insert default_asset_typ;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = MasterItemObj.id;
        ass.Lot_No__c = lotObj.id;
        ass.Category_Config__c=catConfigObj.id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = '223344';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=location1.id;
        insert ass;      
        
        Sales_Order__c so = new Sales_Order__c();
        so.Account__c = acc.id;
        so.Type__c = 'Resale';
        so.SODate__c = system.today();
        insert so;
        
         
        
        SO_Package__c sop = new SO_Package__c();
        sop.Sales_Order__c = so.id;
        sop.Name = 'xyz';
        insert sop;
        
        sop.Package_Stage__c = 'shipped';
        update sop;
        
        ass.Sales_Order_Number__c = so.id;
        ass.SOPackage__c = sop.id;
        update ass;
        
        list<string> product_list = new list<string>();
        
        add_package_lwc_controller.get_SO_package(so.id);
        add_package_lwc_controller.getSOPackageListsize(so.id);
        add_package_lwc_controller.getSOPackage(sop.id);
  //      add_package_lwc_controller.createRecord(sop,so.id);
        add_package_lwc_controller.GetSOItemList(so.id);
        add_package_lwc_controller.create_package('xyz',1,2,3,4,so.id,product_list);
        add_package_lwc_controller.verifySerialNo('12345',so.id);
        add_package_lwc_controller.updateAssetWithPackage(so.id,'223344',sop.id);
        add_package_lwc_controller.get_Salesorder_details(so.id);
        add_package_lwc_controller.update_package_details(sop.id,4,3,2,1);
        add_package_lwc_controller.GetSOAssetsList(so.id,sop.id);
        add_package_lwc_controller.get_pkged_asset_count(so.id,location.id,sop.id);
        add_package_lwc_controller.GetLocationItemsList(so.id,sop.id);
        add_package_lwc_controller.add_parent_and_child_Location_Asset(so.id,location.id,sop.id);
        add_package_lwc_controller.add_parent_location_assets(so.id,location.id,sop.id);
        add_package_lwc_controller.check_child_location(location.id);
   //     add_package_lwc_controller.addLocationAssets(so.id,location.id,sop.id);
        add_package_lwc_controller.testcheck();
        add_package_lwc_controller.get_categories_list(so.id);
    }
}