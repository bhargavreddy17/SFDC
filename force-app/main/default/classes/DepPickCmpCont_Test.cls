@Istest
public class DepPickCmpCont_Test {
    @isTest static void  getDependentPicklistTest(){
        string ssobject = 'Sales_Order_Item__c';
        string category  = 'Category__c';
        string subcategory = 'Subcategory__c';
        DepPickCmpCont.getDependentPicklist(ssobject,category,subcategory);
        
    }
    @isTest static void  decimalToBinaryTest(){
        integer xy;
        Xy = 125;
        Integer Reminderval = math.mod(xy,2); 
        DepPickCmpCont.decimalToBinary(xy);
    }
    @isTest static void  base64ToBitsTest(){
        DepPickCmpCont.base64ToBits('validFor');
        DepPickCmpCont.base64ToBits('');
    }
    
    
    
    
    @isTest static void  getAssetListTest(){
        integer se;
        DepPickCmpCont.getAssetList('de','dee',se,'fr');
    }
    
    
    @isTest static void  getAssetListTeest(){
        integer se;
        DepPickCmpCont.getAssetList('','',se,'fr');
    }
    
    @isTEst Static void AddSelectedRecordinSalesOrderItemTest(){
        decimal SellingPrice =12.2;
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
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;


        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        
        
        Profile p = [select Id from profile where Name = 'System Administrator'];        
        User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
        RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true and Name = 'In-house' limit 1];
        
        Lot__c lot = new Lot__c();
        lot.RecordTypeId = rtypes.Id;               
        lot.Sales_Rep__c = userInfo1.id;
        
         Location__c location = new Location__c();
         location.Name = 'Test1';  
         location.Type__c = 'Warehouse';
         location.Default_Shipping__c  = true;
         insert location;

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

        list<ID> selectedContacts = new list<ID>();
        ID lotid;
        

        
       
        integer a ;
        a = 123;
        
        /*Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category__c = 'PC';
        mas.Manufacturer__c = 'HP';
        insert mas; */
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.Category__c = 'PC';
        ass.Serial_Number__c = '12345';
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Desktop';
        ass.R2_Status__c = 'R2 Ready For Repair	';
        ass.Location__c = location.id;
        insert ass;
        selectedContacts.add(ass.Id);
        
        
        Sales_Order__c So = New Sales_Order__c();
        So.SODate__c = System.today();
        so.Account__c =  acc.id;
        insert So;
        Id  recordid = So.ID;
        
        Sales_Order_Item__c SOI = new Sales_Order_Item__c();
        SOI.Sales_Order__c= recordid;
        SOI.Item__c = ass.Id;
        SOI.Lot_Number__c= Lot.Id;
        SOI.Price__c = SellingPrice;
        SOI.Quantity__c = 123;
        insert SOI;
        
        ass.Allocated__c= true;
        ass.Sales_Order_Number__c= So.ID;
        update ass;
        
        
        DepPickCmpCont.AddSelectedRecordinSalesOrderItem(selectedContacts ,SellingPrice,recordid);
    }
    
    
}