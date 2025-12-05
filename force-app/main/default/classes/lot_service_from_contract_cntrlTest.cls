@istest
public class lot_service_from_contract_cntrlTest {
    @istest
    public static void test_method(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
          Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
         Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      ,location.Id, accountAddress.Id, true);
        lotObj.Lot_Status__c ='Complete';
        lotObj.isSettled__c = false;
        lotObj.Customer_Expectation__c ='Revenue Share / FMV';
        update lotObj;
        
        Lot__c lotObj1 = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      ,location.Id, accountAddress.Id, true);
        lotObj1.Lot_Status__c ='Complete';
        lotObj1.isSettled__c = false;
        lotObj1.Calculate_Settlement_By__c ='Tiered FMV Formula';
        update lotObj1;
        
        Lot__c lotObj2 = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      ,location.Id, accountAddress.Id, true);
        lotObj2.Lot_Status__c ='Complete';
        lotObj2.isSettled__c = false;
        lotObj2.Calculate_Settlement_By__c ='50% Rev Share';
        update lotObj2;
        
        
        
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        contract__c part_number_conobj = new contract__c();
        part_number_conobj.Account__c = accountObj.id;
        part_number_conobj.Contract_Type__c = 'Part Number Value';
        part_number_conobj.Master_Item__c = MasterItemObj.id;
        part_number_conobj.Unit_Price__c = 10;
        insert part_number_conobj;
        
        contract__c category_config_conobj = new contract__c();
        category_config_conobj.Account__c = accountObj.id;
        category_config_conobj.Contract_Type__c = 'Category Config';
        category_config_conobj.Category_Config__c = catConfigObj.id;
        category_config_conobj.Unit_Price__c = 10;
        insert category_config_conobj;
        
        contract__c logistics_conobj = new contract__c();
        logistics_conobj.Account__c = accountObj.id;
        logistics_conobj.Contract_Type__c = 'Logistics';
        logistics_conobj.Logistics_Charge_Parameter__c = 'Flat Rate';
        logistics_conobj.Unit_Price__c = 10;
        insert logistics_conobj;
        
        contract__c data_destruction_conobj = new contract__c();
        data_destruction_conobj.Account__c = accountObj.id;
        data_destruction_conobj.Contract_Type__c = 'Data Destruction';   
        data_destruction_conobj.Unit_Price__c = 10;
        insert data_destruction_conobj;
        
        contract__c Revenue_share_conobj = new contract__c();
        Revenue_share_conobj.Account__c = accountObj.id;
        Revenue_share_conobj.Contract_Type__c = 'Revenue Share';
        Revenue_share_conobj.Calculate_Settlement_by__c = '60% Rev Share';
        insert Revenue_share_conobj;
        
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name = 'Component - Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1 KA';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'Component';
        mas.Sub_Category__c = 'Hard Drive';
        mas.Manufacturers__c =mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Recycle';
        mas.Hard_Drive_Capacity__c = '100';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Speed__c='210';
        insert mas;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lotObj.Id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As120018';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Location__c = location.Id;
        ass.FMV_for_Settlement__c = 10;
        insert ass;
        
        Asset__c ass1 = new Asset__c();
        ass1.Condition__c ='New';
        ass1.Model__c = mas.Id;
        ass1.Lot_No__c = lotObj1.Id;
        ass1.Disposition__c = 'Test and Data Destruction';
        ass1.R2_Status__c='R2 Ready For Repair';
        ass1.Category__c = 'PC';
        ass1.Serial_Number__c = 'As120019';
        ass1.Asset_Stage__c = 'Testing And Data Destruction';
        ass1.Sub_Category__c = 'Laptop';
        ass1.Location__c = location.Id;
        ass1.FMV_for_Settlement__c = 10;
        insert ass1;
        
        Asset__c ass2 = new Asset__c();
        ass2.Condition__c ='New';
        ass2.Model__c = mas.Id;
        ass2.Lot_No__c = lotObj2.Id;
        ass2.Disposition__c = 'Test and Data Destruction';
        ass2.R2_Status__c='R2 Ready For Repair';
        ass2.Category__c = 'PC';
        ass2.Serial_Number__c = 'As120020';
        ass2.Asset_Stage__c = 'Testing And Data Destruction';
        ass2.Sub_Category__c = 'Laptop';
        ass2.Location__c = location.Id;
        ass2.FMV_for_Settlement__c = 10;
        insert ass2;
        
        Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                                           Asdd1.Asset__c=ass.id;
                                           Asdd1.Erasure_Status__c='Success';
                                           
                                           Asdd1.HDDSerialNo__c=ass.Serial_Number__c;
                                           
                                           
                                           Asdd1.Erasure_Date__c=system.now();
                                           Asdd1.Erasure_Method__c='NIST 800-88 Clear';
                                           Asdd1.Lot_No__c=ass.Lot_No__c;
                                           Asdd1.Erasure_Source__c='Securaze PXE';
                                           insert Asdd1;
                                           
       // lot_service_from_contract_controller.LotServiceContract(lotObj.id);
        lot_service_from_contract_controller.LotServiceContract(lotObj1.id,'dontavoid');
        lot_service_from_contract_controller.method1();
        
    }

}