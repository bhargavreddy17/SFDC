@IsTest
public class SecurazeToSFDC_test {
	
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
       Manufacturer__c mnf = new Manufacturer__c();
    	mnf.Name='Dell'; 
        insert mnf;
        
        
       Master_Item__c mas = new Master_Item__c();
        mas.Name = 'TestSecuraze';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        insert mas;
       Location__c lcitem = new Location__c();
        lcitem.Name= 'Testsecuraze';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
                                            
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
        insert ass;
        
		 RestRequest req = new RestRequest(); 
         RestResponse res = new RestResponse();
         req.addHeader('httpMethod', 'POST');
         req.requestUri = '/services/apexrest/Securaze2SFDC/';       
         String postData =  '{'+
		'   \"Name\":\"Latitude E5470\",'+
		'   \"Vendor\":\"Dell Inc.\",'+
		'   \"AssetID\":\"none\",'+
		'   \"SerialNumber\":\"375CQC2\",'+
		'   \"Chassis\":\"Laptop\",'+
		'   \"OperatingSystem\":\"W10H\",'+
		'   \"DVD\":\"-\",'+
		'   \"RAM\":\"0 MB +8 GB \",'+
		'   \"DisplaySize\":\"1920x1080\",'+
		'   \"CreatedAt\":\"2021-06-04T18:07:03.000Z\",'+
		'   \"InternationalGrading\":\"A-\",'+
		'   \"TypicalProblems\":\"Admin Locked\",'+
		'   \"DiskDrives\":['+
		'      {'+
		'         \"Model\":\"SK hynix SC308 S\",'+
		'         \"SerialNumber\":\"FS68N492610308H3G\",'+
		'         \"Magnetic\":false,'+
		'         \"StorageComponentID\":189278201,'+
		'         \"BusInfo\":\"\",'+
		'         \"LogicalName\":\"/dev/sda\",'+
		'         \"Size\":\"256060514304\",'+
		'         \"Type\":\"ssd\",'+
		'         \"WipeParams\":null,'+
		'         \"WipeResult\":\"\",'+
		'         \"WipeMethod\":\"securaze_ssd\",'+
		'         \"WipeVerify\":\"none\",'+
		'         \"WipeProgress\":0,'+
		'         \"Sectors\":\"500118192\",'+
		'         \"ReallocatedSectors\":\"0\",'+
		'         \"WipeStarted\":null,'+
		'         \"WipeStatus\":\"erased\",'+
		'         \"WipeFinished\":null,'+
		'         \"HPA\":\"Not erased\",'+
		'         \"DCO\":\"Not erased\",'+
		'         \"OverallState\":\"Failure possible\",'+
		'         \"SMART\":\"Failure possible\",'+
		'         \"PowerOnHours\":4572,'+
		'         \"ProgramFails\":0,'+
		'         \"UncorrectableErrors\":40127,'+
		'         \"CommandTimeouts\":null,'+
		'         \"PendingSectors\":0,'+
		'         \"UncorrectableSectors\":0,'+
		'         \"Presets\":null,'+
		'         \"CreatedAt\":\"2021-06-04T18:07:04.000Z\",'+
		'         \"LastModifiedAt\":\"2021-06-10T17:09:45.000Z\",'+
		'         \"Shredded\":false,'+
		'         \"ShreddedInfo\":null,'+
		'         \"Deleted\":false,'+
		'         \"ComponentID\":189278201,'+
		'         \"DataWipeEmployeeID\":221102487,'+
		'         \"CreatedBy\":221102487,'+
		'         \"LastModifiedBy\":221102487,'+
		'         \"DataWipeEmployee\":\"TestAvail\",'+
		'         \"Health\":100'+
		'      }'+
		'   ],'+
		'   \"Processors\":['+
		'      {'+
		'         \"Vendor\":\"GenuineIntel\",'+
		'         \"ComponentModel\":\"Intel(R) Core(TM) i7-6820HQ CPU @ 2.70GHz\",'+
		'         \"SerialNumber\":\"To Be Filled By O.E.M.\",'+
		'         \"Description\":\"CPU\",'+
		'         \"ProcessorComponentID\":672642427,'+
		'         \"BusInfo\":\"cpu@0\",'+
		'         \"Capacity\":\"3600000000\",'+
		'         \"Clock\":\"3600000000\",'+
		'         \"Size\":\"3345342000\",'+
		'         \"Slot\":\"U3E1\",'+
		'         \"Version\":\"Intel(R) Core(TM) i7-6820HQ CPU @ 2.70GHz\",'+
		'         \"Width\":\"64\",'+
		'         \"Generation\":\"\",'+
		'         \"ShortName\":\"i7-6820HQ\",'+
		'         \"CreatedAt\":\"2021-06-10T16:01:35.000Z\",'+
		'         \"LastModifiedAt\":\"2021-06-10T17:09:45.000Z\",'+
		'         \"Deleted\":false,'+
		'         \"ComponentID\":672642427,'+
		'         \"CreatedBy\":900091238,'+
		'         \"LastModifiedBy\":221102487'+
		'      }'+
		'   ],'+
		'   \"Batteries\":['+
		'      {'+
		'         \"Vendor\":\"LGC-LGC4.20\",'+
		'         \"ComponentModel\":\"DELL HK6DV68\",'+
		'         \"SerialNumber\":\"54345\",'+
		'         \"Description\":\"\",'+
		'         \"BatteryComponentID\":53721058,'+
		'         \"BatteryHealth\":\"79%\",'+
		'         \"BatteryCycleCount\":\"0\",'+
		'         \"BatteryDesignCapacity\":\"8157000\",'+
		'         \"BatteryFullChargeCapacity\":\"6464000\",'+
		'         \"CreatedAt\":\"2021-06-10T16:01:37.000Z\",'+
		'         \"LastModifiedAt\":\"2021-06-10T17:09:47.000Z\",'+
		'         \"Deleted\":false,'+
		'         \"CreatedBy\":900091238,'+
		'         \"LastModifiedBy\":221102487,'+
		'         \"ComponentID\":53721058'+
		'      }'+
		'   ],'+
		'   \"Motherboards\":['+
		'      {'+
		'         \"Vendor\":\"Dell Inc.\",'+
		'         \"ComponentModel\":\"06DNG5\",'+
		'         \"SerialNumber\":\"/375CQC2/CN1296368R005F/\",'+
		'         \"Description\":\"\"'+
		'      }'+
		'   ],'+
		'   \"GPUs\":['+
		'      {'+
		'         \"Vendor\":\"pci 0x8086 Intel Corporation\",'+
		'         \"ComponentModel\":\"Intel HD Graphics 530\",'+
		'         \"SerialNumber\":\"\",'+
		'         \"Description\":\"PCI 02.0: 0300 VGA compatible controller (VGA)\"'+
		'      }'+
		'   ],'+
		'   \"NetworkInterfaces\":['+
		'      {'+
		'         \"Vendor\":\"pci 0x8086 Intel Corporation\",'+
		'         \"ComponentModel\":\"Intel Wireless 8260\",'+
		'         \"SerialNumber\":\"b8:08:cf:3f:7d:e8\",'+
		'         \"Description\":\"PCI 200.0: 0282 WLAN controller\"'+
		'      },'+
		'      {'+
		'         \"Vendor\":\"pci 0x8086 Intel Corporation\",'+
		'         \"ComponentModel\":\"Intel Network controller\",'+
		'         \"SerialNumber\":\"\",'+
		'         \"Description\":\"PCI 100.0: 0280 Network controller\"'+
		'      },'+
		'      {'+
		'         \"Vendor\":\"pci 0x8086 Intel Corporation\",'+
		'         \"ComponentModel\":\"Intel Ethernet Connection (2) I219-LM\",'+
		'         \"SerialNumber\":\"28:f1:0e:47:9f:01\",'+
		'         \"Description\":\"PCI 1f.6: 0200 Ethernet controller\"'+
		'      }'+
		'   ],'+
		'   \"Memory\":['+
		'      {'+
		'         \"Vendor\":\"\",'+
		'         \"ComponentModel\":\"\",'+
		'         \"SerialNumber\":\"\",'+
		'         \"Description\":\"DIMM [empty]\",'+
		'         \"MemoryComponentID\":53584037,'+
		'         \"Width\":\"0\",'+
		'         \"Size\":\"0\",'+
		'         \"Slot\":\"DIMM B\",'+
		'         \"RAMType\":null,'+
		'         \"CreatedAt\":\"2021-06-10T16:01:36.000Z\",'+
		'         \"LastModifiedAt\":\"2021-06-10T17:09:46.000Z\",'+
		'         \"Deleted\":false,'+
		'         \"ComponentID\":53584037,'+
		'         \"CreatedBy\":900091238,'+
		'         \"LastModifiedBy\":221102487'+
		'      },'+
		'      {'+
		'         \"Vendor\":\"Micron\",'+
		'         \"ComponentModel\":\"16ATF1G64HZ-2G1A2\",'+
		'         \"SerialNumber\":\"12161215\",'+
		'         \"Description\":\"SODIMM DDR4 Synchronous 2133 MHz (0.5 ns)\",'+
		'         \"MemoryComponentID\":140783152,'+
		'         \"Width\":\"64\",'+
		'         \"Size\":\"8589934592\",'+
		'         \"Slot\":\"DIMM A\",'+
		'         \"RAMType\":null,'+
		'         \"CreatedAt\":\"2021-06-10T16:01:36.000Z\",'+
		'         \"LastModifiedAt\":\"2021-06-10T17:09:46.000Z\",'+
		'         \"Deleted\":false,'+
		'         \"ComponentID\":140783152,'+
		'         \"CreatedBy\":900091238,'+
		'         \"LastModifiedBy\":221102487'+
		'      }'+
		'   ],'+
        '   \"LabelComment1\":\"8 GB DDR4 / 256 GB SSD / NO ODD\",'+
		'   \"LabelComment2\":\"Intel i7-6820HQ &#124; Intel HD Graphics 530\",'+
		'   \"LabelComment3\":\"CAM &#124; 1920x1080\",'+
		'   \"LabelComment4\":\"\",'+
		'   \"Asset\":\"undefined\",'+             
        '   \"DiagnoseResults\": ['+
        '       {'+
        '           \"Name\": \"Battery capacity\",'+
        '           \"Key\": \"battery_capacity\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"automatic\",'+
        '           \"Group\": \"system\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"Batteries\": ['+
        '                   {'+
        '                       \"BatteryCycles\": 0,'+
        '                       \"Capacity\": 69,'+
        '                       \"DesignCapacity\": 4145000,'+
        '                       \"DesignVoltage\": 15200000,'+
        '                       \"Power\": \"100%\",'+
        '                       \"RawCapacity\": 2885000,'+
        '                       \"RawVoltage\": 15959000,'+
        '                       \"Voltage\": 100'+
        '                   }'+
        '               ],'+
        '               \"BatteryCycleThreshold\": 0,'+
        '               \"CapacityThreshold\": 70,'+
        '               \"VoltageThreshold\": 75'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:28 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Bluetooth\",'+
        '           \"Key\": \"bluetooth\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"automatic\",'+
        '           \"Group\": \"communication\",'+
        '           \"Status\": \"succeeded\",'+
        '           \"Result\": {},'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:30 MST\"'+
        '       },'+
            '       {'+
        '           \"Name\": \"Keyboard\",'+
        '           \"Key\": \"keyboard\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"control\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"BrokenKeys\": [\"Q\", \"W\", \"A\", \"Z\", \"Y\"]'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:58:39 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Memory normal\",'+
        '           \"Key\": \"memory_normal\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"automatic\",'+
        '           \"Group\": \"system\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"FreeMemory\": \"8.3GB\"'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:58:01 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Microphone Quick\",'+
        '           \"Key\": \"microphone_quick\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"sound\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {},'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:58:53 MST\"'+
        '       },'+
             '       {'+
        '           \"Name\": \"Motherboard\",'+
        '           \"Key\": \"motherboard\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"automatic\",'+
        '           \"Group\": \"system\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"CmosBattery\": true,'+
        '               \"CmosBatteryThreshold\": true,'+
        '               \"CmosChecksum\": true,'+
        '               \"CmosChecksumTheshold\": false,'+
        '               \"Dmi\": true,'+
        '               \"DmiThreshold\": false,'+
        '               \"Rtc\": true,'+
        '               \"RtcThreshold\": false,'+
        '               \"Uefi\": true,'+
        '               \"UefiThreshold\": false'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:28 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Mouse\",'+
        '           \"Key\": \"mouse\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"control\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"BottomMove\": true,'+
        '               \"LeftClick\": true,'+
        '               \"LeftMove\": true,'+
        '               \"RightClick\": true,'+
        '               \"RightMove\": true,'+
        '               \"TopMove\": false'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:58:47 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Screen\",'+
        '           \"Key\": \"screen\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"screen\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"Issues\": ['+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Dead Pixels\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Stuck Pixels\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Light Bleeding\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": true,'+
        '                       \"Name\": \"Color Issue\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": true,'+
        '                       \"Name\": \"Other\"'+
        '                   }'+
        '               ],'+
        '               \"PixelLocations\": []'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:58 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Speakers\",'+
        '           \"Key\": \"speakers\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"sound\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {},'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:58:59 MST\"'+
        '       },'+
             '       {'+
        '           \"Name\": \"USB\",'+
        '           \"Key\": \"usb\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"system\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"DefectPortLocations\": [],'+
        '               \"Ports\": ['+
        '                   {'+
        '                       \"Name\": \"USB 1\",'+
        '                       \"Type\": \"USB\",'+
        '                       \"isWorking\": true'+
        '                   }'+
        '               ]'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:52 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Webcam\",'+
        '           \"Key\": \"webcam\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"manual\",'+
        '           \"Group\": \"camera\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {'+
        '               \"Issues\": ['+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"I don\'t see picture\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Picture is blurry\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Picture is noisy\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Colors are unbalanced\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": true,'+
        '                       \"Name\": \"Picture is too dark\"'+
        '                   },'+
        '                   {'+
        '                       \"IssuePresent\": false,'+
        '                       \"Name\": \"Picture is too bright\"'+
        '                   }'+
         '               ]'+
        '           },'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:49 MST\"'+
        '       },'+
        '       {'+
        '           \"Name\": \"Wifi\",'+
        '           \"Key\": \"wifi\",'+
        '           \"Description\": null,'+
        '           \"ExecutionType\": \"automatic\",'+
        '           \"Group\": \"communication\",'+
        '           \"Status\": \"failed\",'+
        '           \"Result\": {},'+
        '           \"Start\": \"2025-02-19 08:57:28 MST\",'+
        '           \"End\": \"2025-02-19 08:57:29 MST\"'+
        '       }'+
        '      ]'+ 
		'}';
        
        // String JsonMsg=JSON.serialize(postData);
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         SecurazeToSFDC.doPost();
        SecurazeToSFDC.test();
         Test.stopTest();
        
	}
}