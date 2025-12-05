@istest
public class batch_SO_update_asset_stage_test {
 @istest
    public static void method1(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accountObj.id);
        
        Cat_Subcat_Config__c configObj  = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name = 'Component - Hard Drive';
        insert configObj;
        
        
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'Component';
        mas.Sub_Category__c = 'Hard Drive';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh111';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        mas.Screen_Size__c = '32';
        mas.so_avg_price__c = 500;
        mas.quotehistoryavgprice__c = 500;
        mas.Estimated_Weight__c = 20; 
        insert mas;        
        Test.startTest(); 
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, Mas.id, lotObj2.id ,configObj.id);
   //     Asset__C assetObj1 = TestDataFactory_New.CreateAsset(true, Mas.id, lotObj2.id ,configObj.id);
        assetObj.Spec_Summary_Text__c = '32 2056 Flash';
        assetObj.Sales_Order_Number__c=SOObj.id;
    //    assetObj.Asset_Stage__c = 'Sold';
        update assetObj;
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test 1';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = Mas.Id;
        ass.Lot_No__c = lotObj2.id;
        ass.Category_Config__c=configObj.id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As123';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Sales_Order_Number__c = null;      
        ass.Defects__c = null;
        ass.Asset_Tags__c = 'abcdefghijklmmn'; 
        ass.Next_Step__c = 'Resale';
        ass.Installed_Memory_GB__c=12;
        ass.Stand__c=true;
        ass.Handset__c=true;
        ass.Caddy__c=true;
        ass.Service_Applied__c=true;
        ass.Service_Assigned__c='1';
        ass.Licenses__c='yes';
        ass.Parent_Asset__c = assetObj.id;
        ass.In_Parent_Asset__c = true;
        insert ass;
        
        batch_SO_update_asset_stage testsche = new batch_SO_update_asset_stage();
		String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, testsche );
        
//        Database.executeBatch(new batch_SO_update_asset_stage(),1);
        Test.stopTest();
    }
}