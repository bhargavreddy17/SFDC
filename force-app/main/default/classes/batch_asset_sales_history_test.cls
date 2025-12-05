@isTest
public class batch_asset_sales_history_test {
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
        assetObj.Spec_Summary_Text__c = '32 2056 Flash';
        assetObj.Sales_Order_Number__c=SOObj.id;
        update assetObj;
        system.debug('mas '+mas.Spec_Summary__c);
        system.debug('asset details '+assetObj.Spec_Summary_Text__c);
        system.debug('asset date'+assetObj.Date_Soldd__c);
        Database.executeBatch(new batch_assets_sales_history(),1);
        Test.stopTest();
    }
}