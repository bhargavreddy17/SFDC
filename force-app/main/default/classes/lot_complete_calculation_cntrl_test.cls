@istest
public class lot_complete_calculation_cntrl_test {
    @istest
    public static void consolidation(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
          Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1000';
        insert cpu;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.Id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Capacity_GB__c = 100;
        mas.CPU_Modellookup__c=cpu.id;
        insert mas;
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
        
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        Location__c lc = new Location__c();
        lc.Name = 'SFDC';
        lc.Type__c='Warehouse';
        lc.Default_Shipping__c=true;
        
        insert lc;
        
        
        Profile p = [select Id from profile where Name = 'System Administrator'];        
        User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
        RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true and Name = 'In-house' limit 1];
        
        Lot__c lot = new Lot__c();
        lot.RecordTypeId = rtypes.Id;
        //lot.RecordTypeId = '0122E000001A1pnQAC';        
        lot.Sales_Rep__c = userInfo1.id;
        
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        lot.Estimated_No_of_Assets__c = 2;
        lot.Lot_Value__c = 1000;
        lot.Estimated_Shipping_Charges__c =100;
        lot.Pickup_Address__c = accadd.id;
        lot.Ship_Address__c = lc.id;
        lot.Actual_Price_to_Downstream__c=10;
        lot.Revenue__c=2;
        insert lot;
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Location__c = lcitem.Id;
		insert ass;
        //ass.Generate_SKU__c =true;
        //
        list<lot__c> lotlist =new list<lot__c>();
        lotlist.add(lot);
        lot_complete_calculation_cntrl.check_lot_data_archive(lot.id);
        lot_complete_calculation_cntrl.Lot_calculations(lotlist,lot.id,true);
    }
}