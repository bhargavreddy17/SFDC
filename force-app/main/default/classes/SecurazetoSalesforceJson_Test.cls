@IsTest
public class SecurazetoSalesforceJson_Test {
	
	static testMethod void testParse() {
		String json = '{'+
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
		'         \"WipeStatus\":\"noterased\",'+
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
        '       }'+
            '       ,{'+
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
        '       }'+
             '       ,{'+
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
            ']'+
		'}';
		SecurazetoSalesforceJson obj = SecurazetoSalesforceJson.parse(json);
		System.assert(obj != null);
	}

}