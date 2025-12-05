@isTest
public class TestDataFactory {
    public  static Lot__c CreateLottreceovedstatus(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Quantity__c =2;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        if(doInsert){
            insert lot;
        }
        return lot;
    }
    
    
    public  static Lot__c CreateLot(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        if(doInsert){
            insert lot;
        }
        return lot;
    }
    Public Static Master_item__c createMasterItem(Boolean doInsert){
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5';
        insert cpu;
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category__c = 'PC';
        mas.Sub_Category__c='Desktop';
        mas.Manufacturers__c = mnf.id;
        mas.CPU_Modellookup__c=cpu.id;
        
        if(doInsert){
            insert mas;
        }
        
        
        return mas;
    }
    Public static Sales_Order__c CreateSalesorder(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Sales_Order__c Soo = New Sales_Order__c();
        soo.Account__c = acc.id;
        Soo.SODate__c = System.today();
        if(DoInsert){
            insert Soo;
        }
        return soo;
    }
    Public Static Asset__C CreateAsset(Boolean Doinsert){
        
        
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
        mas.Hard_Drive_Capacity__c = '100';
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

        //ass.Generate_SKU__c =true;
        //
       
        
        if(Doinsert){
            RecursiveTriggerHandler.isFirstTime = true;
            insert ass;
        }
        
        return ass;
    }
    // Inserting Category Config
    public static Cat_Subcat_Config__c createcategory(Boolean Doinsert){
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name = 'Component - Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
         if(Doinsert){
            RecursiveTriggerHandler.isFirstTime = true;
            insert configObj;
        }
       
        return configObj; 
    }
    
    Public Static Asset__C CreateAssetHardDrive(Boolean Doinsert, String AssetStage, boolean docreatelocation, id configObjid){
        
      /*  
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name = 'Component - Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        
        insert configObj; */
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1001';
        insert cpu;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1 KA';
        mas.Category_Config__c = configObjid;
        mas.Category__c = 'Component';
        mas.Sub_Category__c = 'Hard Drive';
        mas.Manufacturers__c =mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Recycle';
        mas.Hard_Drive_Capacity__c = '100';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.CPU_Modellookup__c=cpu.id;
        mas.Hard_Drive_Speed__c='210';
        insert mas;
        
        Account acc = new Account();
        acc.Name = 'Test KA'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing Add1 KA';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
        
        
        Contact con = new Contact();
        con.LastName = 'Testing Contact KA';
        con.AccountId = acc.Id;
        insert con;
        
        Location__c lc = new Location__c();
        lc.Name = 'SFDC KA';
        lc.Type__c='Warehouse';
        lc.Default_Shipping__c=true;
        if(docreatelocation){
        insert lc;
         }
        
        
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
        insert lot;
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test KA';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.Disposition__c = AssetStage;
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'Component';
        ass.Serial_Number__c = 'HDD-1122';
        ass.Asset_Stage__c = AssetStage;
        ass.Sub_Category__c = 'Hard Drive';
        ass.Location__c = lcitem.Id;
        

        //ass.Generate_SKU__c =true;
        //
       
        
        if(Doinsert){
            RecursiveTriggerHandler.isFirstTime = true;
            insert ass;
        }
        
        return ass;
    }
    
    Public Static Asset__C CreateAssetHardDrivewWithParent(Boolean Doinsert, 
                                                           String AssetStage, 
                                                           boolean docreatelocation, 
                                                           Id Parent, 
                                                           id configObjid){
        
   /*    
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name = 'Component - Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        
        upsert configObj;  */
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='IBM'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1002';
        insert cpu;
                                                               
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1 KAa';
        mas.Category_Config__c = configObjid;
        mas.Category__c = 'Component';
        mas.Sub_Category__c = 'Hard Drive';
        mas.Manufacturers__c =mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefghi';
        mas.Default_Disposition__c = 'Recycle';
        mas.Hard_Drive_Capacity__c = '100';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Speed__c='210';                                                     
        mas.CPU_Modellookup__c=cpu.id;
        insert mas;
        
        Account acc = new Account();
        acc.Name = 'Test1 KAa'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing1 Add1 KAa';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
        
        
        Contact con = new Contact();
        con.LastName = 'Testing1 Contact KAa';
        con.AccountId = acc.Id;
        insert con;
        
        Location__c lc = new Location__c();
        lc.Name = 'SFDC1 KAa';
        lc.Type__c='Warehouse';
        lc.Default_Shipping__c=true;
        if(docreatelocation){
        insert lc;
         }
        
        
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
        insert lot;
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test KAa';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        Asset__c ass1 = new Asset__c();
        ass1.Condition__c ='New';
        ass1.Parent_Asset__c=Parent;
        ass1.Model__c = mas.Id;
        ass1.Lot_No__c = lot.Id;
        ass1.Disposition__c = AssetStage;
        ass1.R2_Status__c='R2 Ready For Repair';
        ass1.Category__c = 'Component';
        ass1.Serial_Number__c = 'HDD-112233';
        ass1.AutoGenSerialNo__c = true;
        ass1.Asset_Stage__c = AssetStage;
        ass1.Sub_Category__c = 'Hard Drive';
        ass1.Category_Config__c=configObjid;
        ass1.Location__c = lcitem.Id;
        ass1.In_Parent_Asset__c=true;
        
        //ass1.Category_Name__c = 'Component - Hard Drive';                                                
                                                               
                                                              
        

        //ass.Generate_SKU__c =true;
        //
       
        
        if(Doinsert){
            RecursiveTriggerHandler.isFirstTime = true;
            insert ass1;
        }
        
        return ass1;
    }
    
    
    Public Static Sales_Order_Item__c CreateSalesOrderItem(Boolean Doinsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        Sales_Order__c Soo = New Sales_Order__c();
        Soo.SODate__c = System.today();
        soo.Account__c = acc.Id;
        insert Soo;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
         CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1003';
        insert cpu;
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category__c = 'PC';
        mas.Manufacturers__c = mnf.id;
        mas.CPU_Modellookup__c=cpu.id;
        insert mas;
        
        
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        insert lot;
        
         Location__c lc = new Location__c();
        lc.Name = 'SFDC';
        lc.Type__c='Warehouse';
        lc.Default_Shipping__c=true;
        insert lc;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Desktop';
        ass.Location__c = lc.id;
        insert ass;
        SO_Package__c SOP = New SO_Package__c();
        SOP.name = 'Abs';
        SOP.Sales_Order__c=Soo.ID;
        insert SOP;
        
        Sales_Order_Item__c SOI = new Sales_Order_Item__c();
        SOI.Sales_Order__c= Soo.ID;
        SOI.Item__c = ass.Id;
        SOI.Lot_Number__c= Lot.Id;
        SOI.Price__c = 123;
        SOI.Quantity__c = 123;
        SOI.SO_Package__c =SOP.ID;
        
        if(Doinsert){
            insert SOI;
        }
        
        return SOI;
    }
    /**
Public Static Lot_Settlement__c CreateLotSettlement(Boolean DoInsert){
Account acc = new Account();
acc.Name = 'TestDean';
acc.Type = 'Upstream Customer';
insert acc;
Contact con = new Contact();
con.LastName = 'Testing';
con.AccountId = acc.Id;
insert con;

Lot__c lot = new Lot__c();
lot.Account__c = acc.Id;
lot.Contact__c = con.Id;
lot.Lot_Status__c = 'Pending';
lot.Pickup_Date__c = system.today();
lot.Priority__c = 'High';
insert lot;

Lot_Settlement__c lc= new Lot_Settlement__c();
lc.Lot__c = lot.Id;
lc.Settlement_Date__c = system.today();
if(DoInsert){
insert lc;   
}
return lc;
}
**/
    Public Static SO_Package__c CreateSOPackage(Boolean DoInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        Sales_Order__c Soo = New Sales_Order__c();
        Soo.SODate__c = System.today();
        soo.Account__c = acc.Id;
        insert Soo;
        
        SO_Package__c SOP = new SO_Package__c();
        SOP.name = 'Abs';
        SOP.Sales_Order__c = soo.Id;
        if(DoInsert){
            insert SOP;   
        }
        return SOP;
        
    }
    public static Sales_Order_Item__c salesorderitemwithoutPackage(Boolean Doinsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        acc.Shipping_Vendor__c= true;
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con; 
        
        Sales_Order__c Soo = New Sales_Order__c();
        Soo.SODate__c = System.today();
        soo.Account__c=acc.id;
        insert Soo;
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
         CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1004';
        insert cpu;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.Id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Capacity__c = '100';
        mas.CPU_Modellookup__c=cpu.id;
        insert mas;  
         Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
         Location__c locObj = new Location__c();
        locObj.Name = 'Location';
        locObj.Type__c='Warehouse'; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj.Default_Shipping__c=true;
        insert locObj;
        
        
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
                                 and Name = 'In-house'];
            
            Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            
            lotObj.Account__c = acc.Id;
            lotObj.Contact__c = con.id;
            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = acc.Id;
            lotObj.Actual_Shipping_Charges__c = 2;

            lotObj.isSettled__c = true;
            
            lotObj.Pickup_Address__c = accadd.id;
           
                lotObj.Quantity__c = 2;
            
            lotObj.Ship_Address__c = locObj.id;
            insert lotObj;
            
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lotObj.Id;
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As123';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Desktop';
        ass.Sales_Order_Number__c = Soo.Id;
        insert ass;
        
        
        
        SO_Package__c SOP = New SO_Package__c();
        SOP.name = 'Abs';
        SOP.Sales_Order__c=Soo.ID;
        insert SOP;
        
        Sales_Order_Item__c SOI = new Sales_Order_Item__c();
        SOI.Sales_Order__c= Soo.ID;
        SOI.Item__c = ass.Id;
        SOI.Lot_Number__c= lotObj.Id;
        SOI.Price__c = 123;
        SOI.Quantity__c = 123;
        //   SOI.SO_Package__c =SOP.ID;
        
        if(Doinsert){
            insert SOI;
        }
        
        return SOI;
    }
    public static Location__c CreateLocation(Boolean Doinsert){
        list<Location__c>  localist = new list<Location__c>();
        Location__c lc = new Location__c();
        lc.Name = 'SFDC';
        lc.Type__c='Box';
        lc.Default_Shipping__c=true;
        
        if(Doinsert){
            Insert lc;
        }
        return lc;
        
    }
    public static Lot_Financial__c lotfinancialitemwithitem(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Buyout_Offer__c =123;
        lot.Total_Acquisition_Cost__c=234;
        //lot.New_Settlement_Amount__c = 1;
        lot.Actual_Shipping_Charges__c = 1;
        lot.Actual_Price_to_Downstream__c = 1;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Package_Type__c='Pallet';
        lot.Priority__c = 'High';
        insert lot;
        system.debug('lot---->>>'+lot.id);
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lot.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = lot.Id;
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
        Insert LFI;
        return LF;  
    }
    public static Lot_Financial__c lotfinancialitemwithzero(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Buyout_Offer__c =0;
        lot.Total_Acquisition_Cost__c=0;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Package_Type__c='Pallet';
        lot.Priority__c = 'High';
        insert lot;
        system.debug('lot---->>>'+lot.id);
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lot.Pickup_Date__c;
        Lf.Lot_No__c = lot.Id;
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
        Insert LFI;
        return LF;  
    }
    
    //========================================================================
    public static
        Lot__c
        LotFinancialTestData
        (Decimal BuyoutAmt, 
         Decimal ShipAmount, 
         Decimal DownstreamAmount, 
         Boolean iswithUpstreamLF,
         Boolean iswithDownStreamLF,
         Boolean iswithShippingLF,
         String lotRecordType
        ){
           
            Profile p = [select Id from profile where Name = 'System Administrator'];        
            User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
            RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true 
                                 and Name =: lotRecordType limit 1];
            
            Account acc = new Account();
            acc.Name = 'TestDean';
            acc.Type = 'Upstream';
            insert acc;
            Contact con = new Contact();
            con.LastName = 'Testing';
            con.AccountId = acc.Id;
            insert con;
            Lot__c lot = new Lot__c();

            lot.RecordTypeId = rtypes.Id;
            lot.Sales_Rep__c = userInfo1.id;

            lot.Account__c = acc.Id;
            lot.Contact__c = con.Id;
            lot.Buyout_Offer__c = BuyoutAmt;
            lot.Total_Acquisition_Cost__c=234;
            //lot.New_Settlement_Amount__c = 1;
            lot.Actual_Shipping_Charges__c = ShipAmount;
            lot.Actual_Price_to_Downstream__c = DownstreamAmount;
            lot.Lot_Status__c = 'Pending';
            lot.Pickup_Date__c = system.today();
            lot.Package_Type__c='Pallet';
            lot.Priority__c = 'High';
            insert lot;
            system.debug('lot---->>>'+lot.id);
            
            If(iswithUpstreamLF)   {                                                    
                Lot_Financial__c LF =New Lot_Financial__c	();
                Lf.Type__c='Purchase Order';
                LF.LF_Date__c = lot.Pickup_Date__c;
                LF.Is_Posted__c =true;
                Lf.Lot_No__c = lot.Id;
                Lf.LotAdjustmentTo__c = 'Upstream';
                insert LF;
                Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
                LFI.Lot_Financial__c = LF.Id;
                LFI.Quantity__c = 123;
                LFI.Lot_Services__c='Lot Commercial';
                LFI.Quantity__c = 1;   
                LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
                Insert LFI;
            }
            If(iswithUpstreamLF)   {                                                    
                Lot_Financial__c LF =New Lot_Financial__c	();
                Lf.Type__c='Purchase Order';
                LF.LF_Date__c = lot.Pickup_Date__c;
                LF.Is_Posted__c =true;
                Lf.Lot_No__c = lot.Id;
                Lf.LotAdjustmentTo__c = 'Downstream';
                insert LF;
                Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
                LFI.Lot_Financial__c = LF.Id;
                LFI.Quantity__c = 123;
                LFI.Lot_Services__c='Lot Commercial';
                LFI.Quantity__c = 1;   
                LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
                Insert LFI;
            }

            If(iswithUpstreamLF)   {                                                    
                Lot_Financial__c LF =New Lot_Financial__c	();
                Lf.Type__c='Purchase Order';
                LF.LF_Date__c = lot.Pickup_Date__c;
                LF.Is_Posted__c =true;
                Lf.Lot_No__c = lot.Id;
                Lf.LotAdjustmentTo__c = 'Shipping Vendor';
                insert LF;
                Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
                LFI.Lot_Financial__c = LF.Id;
                LFI.Quantity__c = 123;
                LFI.Lot_Services__c='Lot Commercial';
                LFI.Quantity__c = 1;   
                LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
                Insert LFI;
            }
            
            
            return lot;  
        }
    public static Lot_Financial__c lotfinancialitemwithzero1(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Buyout_Offer__c =0;
        lot.Total_Acquisition_Cost__c=0;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Package_Type__c='Pallet';
        lot.Priority__c = 'High';
        insert lot;
        system.debug('lot---->>>'+lot.id);
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lot.Pickup_Date__c;
        Lf.Lot_No__c = lot.Id;
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
        Insert LFI;
        return LF;  
    }
    
    //========================================================================
    
    
    
    
    
    public static Lot_Financial__c lotfinancialitemwithitem1(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Buyout_Offer__c = -123;
        lot.Total_Acquisition_Cost__c= 234;
        //lot.New_Settlement_Amount__c = 1;
        lot.Actual_Shipping_Charges__c = 1;
        lot.Actual_Price_to_Downstream__c = -1;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Package_Type__c='Pallet';
        lot.Priority__c = 'High';
        insert lot;
        system.debug('lot---->>>'+lot.id);
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lot.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = lot.Id;
        Lf.LotAdjustmentTo__c = 'Up';
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
        Insert LFI;
        return LF;  
    }
    
    
    Public static opportunity CreateOpportunity(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstreams';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        opportunity opp = New opportunity();
        opp.AccountId =Acc.id;
        opp.Primary_Contact__c =con.id;
        opp.StageName='Proposal';
        opp.CloseDate =system.today();
        return opp;
    }
    public static Lot_Financial__c CreateLotFinancialWithItem(Boolean doInsert
                                                                  , Account objAccount
                                                                  , Contact objContact
                                                                  , Lot__c LotObj){
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = LotObj.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = LotObj.Id;
        LF.Account__c = objAccount.Id;
                                                                   
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 123;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Quantity__c = 1;   
        LFI.Unit_Price__c =LotObj.New_Settlement_Amount__c;
        Insert LFI;
        return LF;  
    }

    
    Public static Lot_Package__c CreateLotPackage(Boolean doInsert){
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        insert lot;
        Lot_Package__c LP = New Lot_Package__c();
        Lp.Status__c = 'Pending';
        LP.Lot__c = lot.Id;
        if(doInsert){
            insert LP;
        }
        return LP;   
    }    
}