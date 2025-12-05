@Istest
public class SalesOrderAssetsCntrl_Test {
   /* @isTest static void  getDependentPicklistTest(){
        string ssobject = 'Sales_Order_Item__c';
        string category  = 'Category__c';
        string subcategory = 'Subcategory__c';
        SalesOrderAssetsCntrl.getDependentPicklist(ssobject,category,subcategory);
        
    } */
    @isTest static void  decimalToBinaryTest(){
        integer xy;
        Xy = 125;
        Integer Reminderval = math.mod(xy,2); 
        SalesOrderAssetsCntrl.decimalToBinary(xy);
    }
    @isTest static void  base64ToBitsTest(){
        SalesOrderAssetsCntrl.base64ToBits('validFor');
        SalesOrderAssetsCntrl.base64ToBits('');
        
    }
    
    
    
    
    @isTest static void  getAssetListTest(){
        Sales_Order__c so=TestDataFactory.CreateSalesorder(true);
        integer se;
        SalesOrderAssetsCntrl.getAssetList('de','dee',se,'fr',so.id);
    }
    
    
    @isTest static void  getAssetListTeest(){
    Sales_Order__c so=TestDataFactory.CreateSalesorder(true);
        integer se;
        SalesOrderAssetsCntrl.getAssetList('','',se,'fr',so.id);
    }
    
    @isTEst Static void AddSelectedRecordinSalesOrderItemTest(){
       /* decimal SellingPrice =12.2;
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;

        insert configObj;
        
        
        Location__c lcObj = new Location__c();
        lcObj.Name = 'Test aa';
        lcObj.Type__c = 'Pallet';
        insert lcObj; */
        
       
        
        //DepPickCmpCont.AddSelectedRecordinSalesOrderItem(selectedContacts ,SellingPrice,recordid);
    } 
    
    @isTest static void updateSelectedAsset (){
        if(Test.isRunningTest()){
        List<Id> selectedAssets = new List<Id>();
       
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
            lotObj.isSettled__c=false;
            update lotObj;
       Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
       Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj; 
       Asset__C assetObj = TestDataFactory_New.CreateAsset(true, MasterItemObj.id, lotObj.id, catConfigObj.id);
      
       Sales_Order__c salesOrderObj = TestDataFactory_New.CreateSalesOrder(true, accountObj.id );
       
       List<Id> selectIdList = new List<Id>();
       selectIdList.add(assetObj.id);
       list<asset__c> list_of_asset =new list<asset__c>();
       list_of_asset.add(assetObj);
       set<id> set_of_so_id =new set<id>();
       set_of_so_id.add(salesOrderObj.id); 
       
       Decimal ditem = 2.00;
        
        //SalesOrderAssetsCntrl.updateSelectedAssets(selectIdList, ditem, salesOrderObj.id );
        test.starttest();
        Location__c locationPallet = TestDataFactory_New.createLocation(false, 'Pallet',false);
        locationPallet.name='test for salesorder';    
        insert locationPallet;
            
        Sales_Order__c so=TestDataFactory.CreateSalesorder(true);
        SalesOrderAssetsCntrl.getLocationAssetsList(locationPallet.id, 0,so.id);
        SalesOrderAssetsCntrl.getCategoryAssetsList(catConfigObj.id, 0,so.id);
        SalesOrderAssetsCntrl.updateSelectedAssets(selectIdList ,0.00,so.id);
        Database.executebatch(new batch_salesorder_update_asset(list_of_asset,true,set_of_so_id),  100);
        
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.stoptest();
        
        }
    }
    
    
}