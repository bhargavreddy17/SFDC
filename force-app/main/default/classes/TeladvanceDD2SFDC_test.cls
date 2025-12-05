@isTest
public class TeladvanceDD2SFDC_test {
    
    static testMethod void testParse() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
         Account accObj = new Account();
        accObj.Name = 'Test Account securaze';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;     
        insert accObj;
       Location__c locObj = new Location__c();
        locObj.Name = 'Location Securaze';
        locObj.Type__c='Warehouse'; 
        locObj.Default_Shipping__c=true;
        insert locObj;
       Contact conObj = new Contact();
        conObj.LastName = 'LastName Securaze';
        conObj.AccountId = accObj.id;
        insert conObj;
       Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Account Address Securaze';
        accadd.Account__c = accObj.id;
        accadd.Type__c = 'Pickup'; //'Pickup', 'Shipping', 'Billing'
        insert accadd;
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
                                 and Name =: 'In-house'];
        Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            lotObj.Account__c = accObj.Id;
            lotObj.Contact__c = conObj.Id;            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.isSettled__c = true;            
            lotObj.Pickup_Address__c = accadd.id;
            lotObj.Processing_Center__c = 'Texas';
            lotObj.Quantity__c = 2; 
            lotObj.Ship_Address__c = locObj.Id;
  			insert lotObj;
       Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;   
        insert configObj;
        system.debug('configObj '+configObj.Category__c+' - '+configObj.Subcategory__c);
        string category_name = configObj.Category__c+' - '+configObj.Subcategory__c;
       Manufacturer__c mnf = new Manufacturer__c();
    	mnf.Name='Dell'; 
        insert mnf;
        
        
       Master_Item__c mas = new Master_Item__c();
        mas.Name = 'TestSecuraze';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'TestSecuraze';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity__c = '512';
        mas.Memory_Capacity__c = '32';
        RecursiveTriggerHandler.skip_all_masteritem_trigger = true;
        insert mas;
        
       Location__c lcitem = new Location__c();
        lcitem.Name= 'Testsecuraze';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
       Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.id;
        ass.Lot_No__c = lotObj.id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = '375CQC2';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id; 
        ass.trsfrToAZ__c = false;
        RecursiveTriggerHandler.skip_all_asset_trigger = true;
        insert ass;
        
		 RestRequest req = new RestRequest(); 
         RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'POST');
         req.requestUri = '/services/apexrest/TeladvanceDD2SFDC/';       
         String postData = 	'{'+
		'  "SFAssetID": "'+ass.id+'",'+
		'  "SerialNumber": "5CG6181Y94",'+
        '  "ImeiNumber": "5CG6181Y94",'+
        '  "Category": "Detachable",'+  
        '  "Manufacturer": "Testone",'+   
        '  "Partnumber": "'+mas.Name+'",'+
		'  "Memory": 4,'+
		'  "CPU": "I7-4600U",'+
		'  "Storage": 256,'+
		'  "Defects": "Display: Pixels Dead",'+
		'  "LocationName": "Box 3-AZ",'+
		'  "LabelComment1": "",'+
		'  "LabelComment2": "",'+
		'  "LabelComment3": "",'+
		'  "LabelComment4": "",'+
		'  "DiskDrives": ['+
		'    {'+
		'      "SerialNumber": "S1N8NYAH317797",'+
		'      "WipeStatus": "Failure",'+
		'      "WipeMethod": "",'+
		'      "WipeFinished": "2022-01-31T21:01:49.955Z",'+
		'      "DataWipeEmployee": null,'+
		'      "DataWipeEmployeeEmail": "mailto:april@availrecovery.com"'+
		'    }'+
		'  ]'+
		'}'+
		'';
        // String JsonMsg=JSON.serialize(postData);
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         TeladvanceDD2SFDC.doPost();
        string error_string = '';
        TeladvanceDD2SFDC.mailSent(error_string,error_string);
        TeladvanceDD2SFDC.test();
         Test.stopTest();
	}

}