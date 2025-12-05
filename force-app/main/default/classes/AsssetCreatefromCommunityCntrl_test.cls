@isTest
public class AsssetCreatefromCommunityCntrl_test {

     

	@isTest
    static void createRecordTest(){
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator()); 
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        configObj.Bulk_Add__c = true;
        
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
        acc.CustomerPortalAccess__c = false;
        insert acc;
        
        Account_Address__c	accadd = new Account_Address__c	();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
        
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        con.Customer_Portal_Access__c = false;
        insert con;
        
        LastNumber__c LNumber = new LastNumber__c();
        LNumber.Type__c = 'Bulk Asset';
        LNumber.LastNumber__c = 500;
        insert LNumber;
        
        
        Profile p = [select Id from profile where Name = 'System Administrator'];        
        User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
        RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true and Name = 'In-house' limit 1];
        
        Location__c lc = new Location__c();
        lc.Name = 'SFDC';
        lc.Type__c='Warehouse';
        lc.Default_Shipping__c=true;
        
        insert lc;
        
        Lot__c lot = new Lot__c();
        lot.RecordTypeId = rtypes.Id;
        //lot.RecordTypeId = '0122E000001A1pnQAC';        
        lot.Sales_Rep__c = userInfo1.id;       //lot.Sales_Rep__c = '0052E00000KtfFVQAZ';      
        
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
        lot.Lot_Status__c = 'Received';
        lot.Quantity__c=1;
        update lot;
        Lot_Package__c  lpp = new Lot_Package__c ();
        lpp.Lot__c=lot.id;
        insert lpp;
        
        Asset__c asset = new Asset__c();       
       Asset__C assetObj = TestDataFactory_New.CreateAsset(true, mas.id, lot.id,configObj.id );
        
        Test.startTest();
       
        
        
        
 
        AsssetCreatefromCommunityCntrl.updtSerialNumber('test', 'tete' );
        
        AsssetCreatefromCommunityCntrl.findsubCatconfig(mas.Id);
        
       AsssetCreatefromCommunityCntrl.ParentAssetDetail(assetObj.id);
        AsssetCreatefromCommunityCntrl.findLotfromLotPackage(lpp.id);
        AsssetCreatefromCommunityCntrl.selectedRecordIdofLot(lot.id);
        
         list<string> assetstri = new list<string>();
        AsssetCreatefromCommunityCntrl.updateLotPackageStatus(lpp.id);
        AsssetCreatefromCommunityCntrl.getRandomNumber();
        AsssetCreatefromCommunityCntrl.getPickListOptions();
        AsssetCreatefromCommunityCntrl.getIndustry();
        AsssetCreatefromCommunityCntrl.findAll(assetstri);
        
        // AsssetCreatefromCommunityCntrl.getCategoryDefectOptions(asset.CategoryConfigId__c);
        AsssetCreatefromCommunityCntrl.getWFHPackageAssets(lpp.id);
        
         WFHRequest__c wfhReq = new WFHRequest__c();
        wfhReq.Lot__c = lot.id;
        wfhReq.Account__c = lot.Account__c;
        wfhReq.EmployeeEmail__c = 'asdf@sdfsdf.com';
        wfhReq.EmployeeName__c = 'gasdhg';        
		insert  wfhReq;  
        
        WFHRequestAsset__c wfhReqAsset = new WFHRequestAsset__c();
        wfhReqAsset.Model__c = 'dfsdfsd';
        wfhReqAsset.Product_Type__c = 'Laptop Computer';
        wfhReqAsset.SerialNumber__c = 'asdas213234';
        wfhReqAsset.WFH_Request__c = wfhreq.id;
        insert wfhReqAsset;
        
        AsssetCreatefromCommunityCntrl.UpdWFHAsset(asset.id, wfhreqasset.id);
        
        AsssetCreatefromCommunityCntrl.findMasterItemAttribute(mas.id);
        AsssetCreatefromCommunityCntrl.isSerialNumberExist(asset.Model__c ,asset.Location__c,asset.Serial_Number__c);
        
         AsssetCreatefromCommunityCntrl.decimalToBinary(12);
        AsssetCreatefromCommunityCntrl.base64ToBits('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits1('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits2('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits3('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits4('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits5('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits6('validFor');
        AsssetCreatefromCommunityCntrl.base64ToBits7('validFor'); 
       //  AsssetCreatefromCommunityCntrl.getPicklistValues('Asset__c','Name');
        AsssetCreatefromCommunityCntrl.getDependentPicklist('Asset__c', 'Asset_Stage__c', 'Next_Step__c');
        
        
        
        Test.stopTest();
        
    }    
    
   
    
    
    
    
}