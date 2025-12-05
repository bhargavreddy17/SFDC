@istest
public class SalesOrderPackageCntrl_Test {
    
    @isTest static void  CheckSerialNoExistTest(){
    /*    Sales_Order_Item__c SOI = TestDataFActory.CreateSalesOrderItem(True);
        string serialnumber= SOI.Serial_Number__c;
        Id recordid = SOI.Sales_Order__r.Id;
       // CreateSoPackageController.CheckSerialNoExist(serialnumber,recordid ); */
    }
    
    @isTest static void AddSOIteminSoPackagetest(){
        Id RecordId;
        List<String> selectedContacts = New  List<String>();
        string idd;
        list<string> stlist = new list<string>();
        stlist.add('test');
        
        
       // CreateSoPackageController.AddSOIteminSoPackage(recordId,'SerialNumber','SOPackageID');
      //  CreateSoPackageController.GetSOItemList(RecordId);
       // CreateSoPackageController.GetSOItemsList(recordId, 'SOPackageID');
     //   createSopackageController.UpdateSOPackageField(selectedContacts,idd);
     //   CreateSoPackageController.addLocationItems(recordId,'SerialNumber','SOPackageID');
     //   CreateSoPackageController.GetLocationItemsList(recordId,'SOPackageID');
        
        
    }
    @istest static void method3(){
        SO_Package__c so = testdatafactory.CreateSOPackage(false);
       // CreateSoPackageController.createRecord(So,so.Sales_Order__c);
    }
    @istest static void method4(){
        Id recordId;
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
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        insert mas;
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;


        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
         Location__c location = new Location__c();
         location.Name = 'Test1';  
         location.Type__c = 'Warehouse';
         location.Default_Shipping__c  = true;
         insert location;
        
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
        insert lot;
        

        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Desktop';
        ass.Location__c = location.id;
        insert ass;

        Sales_Order__c Soo = New Sales_Order__c();
        Soo.SODate__c = System.today();
        
        soo.Account__c = acc.Id;
        insert Soo;

        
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
         insert SOI;        
        List<String> SOIList = new List<String>();
        SOIList.add(SOI.ID);
        
       Location__c lcObj = new Location__c();
        lcObj.Name = 'Test aa';
        lcObj.Type__c = 'Pallet';
        insert lcObj; 
            
       // CreateSoPackageController.AddSOIteminSoPackage(recordId, ass.Serial_Number__c ,SOI.SO_Package__c);
        SalesOrderPackageCntrl.getSOPackageList(SOP.Id);
        SalesOrderPackageCntrl.getSOPackage(SOP.Id);
        SalesOrderPackageCntrl.GetSOItemList(SOI.Id);
        //SalesOrderPackageCntrl.createRecord(SOP, Soo.Id);
        SalesOrderPackageCntrl.UpdateSOPackageField(SOIList , SOP.Id);
        SalesOrderPackageCntrl.verifySerialNo(ass.Serial_Number__c, Soo.Id);
        SalesOrderPackageCntrl.updateAssetWithPackage(SOI.ID, 'sdfsdfsd', SOP.Id);
        SalesOrderPackageCntrl.AddSOIteminSoPackage(SOI.ID, ass.Serial_Number__c, SOP.Id);
        SalesOrderPackageCntrl.addLocationAssets(SOI.ID, lcObj.id, SOP.Id);
        SalesOrderPackageCntrl.GetSOAssetsList(Soo.ID,  SOP.Id);
        SalesOrderPackageCntrl.GetLocationItemsList(Soo.ID,  SOP.Id);
        SalesOrderPackageCntrl.testcheck();
        SalesOrderPackageCntrl.getSOPackageListsize(Soo.Id);
        
        
        
        
        
        
      //  CreateSoPackageController.AddSOIteminSoPackage(null, null ,null);
       // CreateSoPackageController.CheckSerialNoExist(Soo.ID, SOI.Serial_Number__c);
       
        
    }
    
}