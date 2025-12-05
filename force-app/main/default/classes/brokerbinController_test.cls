@istest(SeeAllData=False)
public class brokerbinController_test {
@istest
    public static void testbrokerbin(){
        Test.startTest();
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
        mas.Name = 'DELL ABCDEFGH';
        mas.Category_Config__c = configObj.Id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Capacity__c = '100';
        mas.Push_To_Brokerbin__c=true;
        mas.CPU_Modellookup__c=cpu.id;
        mas.Brokerbin_GUId__c='';
        insert mas;
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        skipTriggers.skipAccountTriggerFromBrokerbin=true;
        insert acc;
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
        
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        con.email='test1@abc.com';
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
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Laptop';
        ass.Location__c = lcitem.Id;
		insert ass;
         Asset__c ass1 = new Asset__c();
        ass1.Condition__c ='Used';
        ass1.Model__c = mas.Id;
        ass1.Lot_No__c = lot.Id;
        ass1.Disposition__c = 'Test and Data Destruction';
        ass1.R2_Status__c='R2 Ready For Repair';
        ass1.Category__c = 'PC';
        ass1.Serial_Number__c = 'As123';
        ass1.Asset_Stage__c = 'Resale';
        ass1.Sub_Category__c = 'Laptop';
        ass1.Location__c = lcitem.Id;
		insert ass1;
        brokerbinController.brokerbinController();
        List<brokerbinController.deleteproduct> dltsrtprdcts =new List<brokerbinController.deleteproduct>();
       // brokerbinController.get_product_list();
		brokerbinController.delete_product_list(dltsrtprdcts);
    }
    @istest
    public static void test2() {
	Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());        
        List<brokerbinController.insertproduct> insrtprdcts =new List<brokerbinController.insertproduct>();
		brokerbinController.insertproduct insp =new brokerbinController.insertproduct();
        insp.partsno ='DELL ABCDEFGH';
        insp.mfg ='DELL';
        insp.cond ='Used';
        insp.description ='DELL ABCDEFGH';
        insp.price =10;
        insp.qty =1;
        insp.status ='2';
        insp.clei ='Null';
        insrtprdcts.add(insp);
        List<brokerbinController.updateproduct> unsrtprdcts =new List<brokerbinController.updateproduct>();
		brokerbinController.updateproduct upsp =new brokerbinController.updateproduct();
        upsp.guid='';
        upsp.partsno ='DELL ABCDEFGH';
        upsp.mfg ='DELL';
        upsp.cond ='Used';
        upsp.description ='DELL ABCDEFGH';
        upsp.price =10;
        upsp.qty =1;
        upsp.status ='2';
        upsp.clei ='';
        unsrtprdcts.add(upsp);
        system.debug('unsrtprdcts'+unsrtprdcts);
        system.debug('insrtprdcts'+insrtprdcts); 
        string test;
        brokerbinController.insert_products(insrtprdcts,test);
        brokerbinController.update_products(unsrtprdcts,test);
		
	}
     @istest
    public static void test3() {
	Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        brokerbinController.get_product_list();
        brokerbinController.brokertest();
    }
   }