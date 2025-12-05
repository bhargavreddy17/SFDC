@istest
public class check_rectify_ddestruction_gap_test {
    @istest
    public static void test1(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
       List<Asset__c> assetsList = new List<Asset__c>();
        List<Id> lotId = new List<Id>();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Profile p = [select Id from profile where Name = 'System Administrator'];
            
            User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];
            
            RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: 'In-House'];
            
            Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            
            lotObj.Account__c = accountObj.Id;
            lotObj.Contact__c = contactObj.id;
            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accountObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;

            lotObj.isSettled__c = true;
            
            lotObj.Pickup_Address__c = accountAddress.id;
           
                lotObj.Quantity__c = 2;
            
            lotObj.Ship_Address__c = location.id;
                                  
                insert lotObj;
             
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.IsHard_Drive_Size__c = true;
        configObj.IsHard_Drive_Capacity__c = true;
        configObj.IsHard_Drive_Speed__c = true;
        configObj.IsHard_Drive_Type__c = true;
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
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity__c = '512';
            insert mas;
      Location__c lcitem = new Location__c();
        lcitem.Name= 'Test';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.id;
        ass.Lot_No__c = lotObj.id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'Component';
        ass.Category_Config__c=configObj.id;
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Hard Drive';
        ass.Installed_Storage_Capacity_GB__c = 512;
       ass.Location__c=lcitem.id;
        
        Test.startTest(); 
       insert ass;
        Map<string, Integer> DDestruction_map = new Map<string, Integer>();
            DDestruction_map.put((string)('Lot_No__c'),(Integer)(1));
        
         Map<string, Integer> asset_map = new Map<string, Integer>();
            asset_map.put((string)('Lot_No__c'),(Integer)(1));
		lotObj.Lot_Status__c='complete';
        update lotObj;
		list<lot__c> lotlist =new list<lot__c>([select id,Name from Lot__c where id =:lotObj.id]);
        
        system.debug(ass);
        
        send_daily_email sch = new send_daily_email();
		sch.execute(null);
        check_rectify_ddestruction_gap.send_mail(lotlist,DDestruction_map,asset_map);
        check_rectify_ddestruction_gap.testcheck();
        check_data_destruction_cntrl.count_of_assets(lotObj.id);
        check_data_destruction_cntrl.CreateDDRecords(lotObj.id);
        check_data_destruction_cntrl.testcheck();
        Test.stopTest();
    }
}