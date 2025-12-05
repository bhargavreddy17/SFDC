@isTest
public class MasterItemSkuHandlerTest {
     
    @isTest static void handleMasterSkuTest(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        masterItemSKUController.beforeinsertMethod();
        masterItemSKUController.afterinsertMethod();
        masterItemSKUController.beforeUpdateMethod();
        
          Location__c location = new Location__c();
         location.Name = 'Test1';  
         location.Type__c = 'Warehouse';
         location.Default_Shipping__c  = true;
         insert location;
         
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Assigned__c = true;
        //configObj.IsSKUAffecting_Caddy__c = true;
        configObj.IsSKUAffecting_Licenses__c = true;
        configObj.IsSKUAffecting_HandSet__c = true;
        configObj.IsSKUAffecting_Stand__c = true;
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='DELL'; 
        insert mnf;
        
        Master_Item__c masterItem = new Master_Item__c();
        masterItem.Name = 'Test1';
        masterItem.Part_Number_Manufacturer__c='test1';
        masterItem.Category__c = 'PC';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Category_Config__c = configObj.Id;
        insert masterItem;
         
        Account accountObj = new Account();
        accountObj.Name = 'TestDean'; 
        accountObj.Type = 'Upstream';
        insert accountObj;
        
        Contact contactObj = new Contact();
        contactObj.LastName = 'Testing';
        contactObj.AccountId = accountObj.Id;
        insert contactObj;
        
        Lot__c lot = new Lot__c();
        lot.Account__c = accountObj.Id;
        lot.Contact__c = contactObj.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        insert lot;
        
        CPU_Model__c cpumodel =new CPU_Model__c();
        cpumodel.Name='i5-9400F';
        insert cpumodel;
        
        Asset__c assetObj = new Asset__c();
        assetObj.Lot_No__c = lot.Id;
        assetObj.Condition__c ='New';
        assetObj.Model__c = masterItem.Id;
        assetObj.Category__c = 'PC';
        assetObj.Serial_Number__c = 'As12';
        assetObj.Asset_Stage__c = 'Resale';
        assetObj.Sub_Category__c = 'Desktop';
        assetObj.Generate_SKU__c =true;
        assetObj.Installed_Storage_Capacity_GB__c = 20;
        assetObj.CPU_Model__c = cpumodel.id;
        assetObj.Location__c = location.id;
        insert assetObj;
        
        list<Master_Item_SKU__c> allMasterItemListToSend= new list<Master_Item_SKU__c>();
        
        Master_Item_SKU__c skuItem = new Master_Item_SKU__c();
        skuItem.Master_Item__c = masterItem.Id;
        skuItem.isSyncToMagento__c = false;
        skuItem.NoofResaleAssets__c = 20;
        insert skuItem;
        
        skuItem.isSyncToMagento__c = true;  
        skuItem.Weight__c = 1;
        skuItem.SKU__c = 'asdasdas';
        update skuItem;    
        
      //  allMasterItemListToSend.add(skuItem);
        
       
        masterItemSKUController.product prdct = new masterItemSKUController.product();
        prdct.sku = 'asdasd';
        prdct.name = 'asdasd';
        prdct.attribute_set_id = 12312312;
        prdct.price = 12;
        prdct.status = 123;
        prdct.visibility = 10;
        prdct.type_id = 'sdfs';
        prdct.weight = '';
        
        masterItemSKUController.Custom_attributes cstattr = new masterItemSKUController.Custom_attributes();
        cstattr.attribute_code = 'sdfsdf';
        cstattr.value = 'sdasdas';
        
        masterItemSKUController.Stock_item stkitem = new masterItemSKUController.Stock_item();
        stkitem.is_in_stock = true;
        stkitem.qty = 'asdas';
        
        masterItemSKUController.Category_links cktlinks = new masterItemSKUController.Category_links();
        cktlinks.category_id = 'asdas';
        cktlinks.position = 12;
        
        masterItemSKUController.Extension_attributes extn_attr = new masterItemSKUController.Extension_attributes();
        
      // masterItemSKUController asd = new masterItemSKUController();
           
        Integration_Fields__mdt mditems = new Integration_Fields__mdt();
        mditems.Object_Name__c = 'Master_Item_SKU__c';
        mditems.Label = 'MagentoIntegration';
        //insert mditems; 
        
        
        
        MasterItemSkuHandler.handleMasterSku(new List<Asset__c>{assetObj});
        MasterItemSkuHandler.createMasterSKUData(assetObj);
    }
    
}