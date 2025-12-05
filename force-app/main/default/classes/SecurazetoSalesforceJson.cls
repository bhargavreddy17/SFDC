public class SecurazetoSalesforceJson {
	public class DiskDrives {
		public String Model {get;set;} 
		public String SerialNumber {get;set;} 
		public Boolean Magnetic {get;set;} 
		public Long SizeBytes {get;set;} 
		public String SizeGB {get;set;} 
		public String SizeGiB {get;set;} 
		public String Vendor {get;set;} 
		public String BusInfo {get;set;} 
		public String LogicalName {get;set;} 
		public String Size {get;set;} 
		public String Type {get;set;} 
		public Object WipeParams {get;set;} 
		public String WipeResult {get;set;} 
		public String WipeMethod {get;set;} 
		public Object SecurazeSolution {get;set;} 
		public String WipeVerify {get;set;} 
		public Integer WipeProgress {get;set;} 
		public String Sectors {get;set;} 
		public String ReallocatedSectors {get;set;} 
		public String WipeStarted {get;set;} 
		public String WipeStatus {get;set;} 
		public String WipeFinished {get;set;} 
		public String HPA {get;set;} 
		public String DCO {get;set;} 
		public String SMART {get;set;} 
		public String OverallState {get;set;} 
		public Integer PowerOnHours {get;set;} 
		//public Integer ProgramFails {get;set;} 
		public Integer UncorrectableErrors {get;set;} 
		public Object CommandTimeouts {get;set;} 
		public Integer PendingSectors {get;set;} 
		public Integer UncorrectableSectors {get;set;} 
		public Object Presets {get;set;} 
		public String CreatedAt {get;set;} 
		public String LastModifiedAt {get;set;} 
		public Boolean Shredded {get;set;} 
		public Object ShreddedInfo {get;set;} 
		public Boolean Deleted {get;set;}  
		public String DataWipeEmployee {get;set;} 
		public String DataWipeEmployeeEmail {get;set;} 
		public Integer Health {get;set;} 
		public Integer WipeStartedTS {get;set;} 
		public Integer WipeFinishedTS {get;set;} 
		public Integer CreatedAtTS {get;set;} 
		public Integer LastModifiedAtTS {get;set;} 

		public DiskDrives(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Model') {
							Model = parser.getText();
						} else if (text == 'SerialNumber') {
							SerialNumber = parser.getText();
						} else if (text == 'Magnetic') {
							Magnetic = parser.getBooleanValue();
						} else if (text == 'SizeBytes') {
							SizeBytes = parser.getLongValue();
						} else if (text == 'SizeGB') {
							SizeGB = parser.getText();
						} else if (text == 'SizeGiB') {
							SizeGiB = parser.getText();
						} else if (text == 'Vendor') {
							Vendor = parser.getText();
						} else if (text == 'BusInfo') {
							BusInfo = parser.getText();
						} else if (text == 'LogicalName') {
							LogicalName = parser.getText();
						} else if (text == 'Size') {
							Size = parser.getText();
						} else if (text == 'Type') {
							Type = parser.getText();
						} else if (text == 'WipeParams') {
							WipeParams = parser.readValueAs(Object.class);
						} else if (text == 'WipeResult') {
							WipeResult = parser.getText();
						} else if (text == 'WipeMethod') {
							WipeMethod = parser.getText();
						} else if (text == 'SecurazeSolution') {
						//	SecurazeSolution = parser.readValueAs(Object.class);
						} else if (text == 'WipeVerify') {
							WipeVerify = parser.getText();
						} else if (text == 'WipeProgress') {
							WipeProgress = parser.getIntegerValue();
						} else if (text == 'Sectors') {
							Sectors = parser.getText();
						} else if (text == 'ReallocatedSectors') {
							ReallocatedSectors = parser.getText();
						} else if (text == 'WipeStarted') {
							WipeStarted = parser.getText();
						} else if (text == 'WipeStatus') {
							WipeStatus = parser.getText();
						} else if (text == 'WipeFinished') {
							WipeFinished = parser.getText();
						} else if (text == 'HPA') {
							HPA = parser.getText();
						} else if (text == 'DCO') {
							DCO = parser.getText();
						} else if (text == 'SMART') {
							SMART = parser.getText();
						} else if (text == 'OverallState') {
							OverallState = parser.getText();
						} else if (text == 'PowerOnHours') {
							PowerOnHours = parser.getIntegerValue();
						} else if (text == 'ProgramFails') {
							//ProgramFails = parser.getIntegerValue();
						} else if (text == 'UncorrectableErrors') {
							UncorrectableErrors = parser.getIntegerValue();
						} else if (text == 'CommandTimeouts') {
							CommandTimeouts = parser.readValueAs(Object.class);
						} else if (text == 'PendingSectors') {
							PendingSectors = parser.getIntegerValue();
						} else if (text == 'UncorrectableSectors') {
							UncorrectableSectors = parser.getIntegerValue();
						} else if (text == 'Presets') {
							Presets = parser.readValueAs(Object.class);
						} else if (text == 'CreatedAt') {
							CreatedAt = parser.getText();
						} else if (text == 'LastModifiedAt') {
							LastModifiedAt = parser.getText();
						} else if (text == 'Shredded') {
							Shredded = parser.getBooleanValue();
						} else if (text == 'ShreddedInfo') {
							ShreddedInfo = parser.readValueAs(Object.class);
						} else if (text == 'Deleted') {
							Deleted = parser.getBooleanValue();
						} else if (text == 'DataWipeEmployee') {
							DataWipeEmployee = parser.getText();
						} else if (text == 'DataWipeEmployeeEmail') {
							DataWipeEmployeeEmail = parser.getText();
						} else if (text == 'Health') {
							Health = parser.getIntegerValue();
						} else if (text == 'WipeStartedTS') {
							WipeStartedTS = parser.getIntegerValue();
						} else if (text == 'WipeFinishedTS') {
							WipeFinishedTS = parser.getIntegerValue();
						} else if (text == 'CreatedAtTS') {
							CreatedAtTS = parser.getIntegerValue();
						} else if (text == 'LastModifiedAtTS') {
							LastModifiedAtTS = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'DiskDrives consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public String Name {get;set;} 
	public String Vendor {get;set;} 
	public String AssetID {get;set;} 
	public String SerialNumber {get;set;} 
	public String Chassis {get;set;} 
	public String OperatingSystem {get;set;} 
	public String DVD {get;set;} 
	public String RAM {get;set;} 
	public String DisplaySize {get;set;} 
	public String CreatedAt {get;set;} 
	public String InternationalGrading {get;set;} 
	public String TypicalProblems {get;set;} 
	public List<DiskDrives> DiskDrives {get;set;} 
	public List<Processors> Processors {get;set;} 
	public List<Batteries> Batteries {get;set;} 
	public List<Motherboards> Motherboards {get;set;} 
	public List<Motherboards> GPUs {get;set;} 
	public List<Motherboards> NetworkInterfaces {get;set;} 
	public List<Memory> Memory {get;set;} 
	public String LabelComment1 {get;set;} 
	public String LabelComment2 {get;set;} 
	public String LabelComment3 {get;set;} 
	public String LabelComment4 {get;set;} 
	public String InventoryNumber {get;set;} 
	public String DataWipeEmployeeEmail {get;set;} 
	public List<DiagnoseResults> DiagnoseResults {get;set;} 

	public SecurazetoSalesforceJson(JSONParser parser) {
		while (parser.nextToken() != System.JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
					if (text == 'Name') {
						Name = parser.getText();
					} else if (text == 'Vendor') {
						Vendor = parser.getText();
					} else if (text == 'AssetID') {
						AssetID = parser.getText();
					} else if (text == 'SerialNumber') {
						SerialNumber = parser.getText();
					} else if (text == 'Chassis') {
						Chassis = parser.getText();
					} else if (text == 'OperatingSystem') {
						OperatingSystem = parser.getText();
					} else if (text == 'DVD') {
						DVD = parser.getText();
					} else if (text == 'RAM') {
						RAM = parser.getText();
					} else if (text == 'DisplaySize') {
						DisplaySize = parser.getText();
					} else if (text == 'CreatedAt') {
						CreatedAt = parser.getText();
					} else if (text == 'InternationalGrading') {
						InternationalGrading = parser.getText();
					} else if (text == 'TypicalProblems') {
						TypicalProblems = parser.getText();
					} else if (text == 'DiskDrives') {
						DiskDrives = arrayOfDiskDrives(parser);
					} else if (text == 'Processors') {
						Processors = arrayOfProcessors(parser);
					} else if (text == 'Batteries') {
						Batteries = arrayOfBatteries(parser);
					} else if (text == 'Motherboards') {
						Motherboards = arrayOfMotherboards(parser);
					} else if (text == 'GPUs') {
						GPUs = arrayOfMotherboards(parser);
					} else if (text == 'NetworkInterfaces') {
						NetworkInterfaces = arrayOfMotherboards(parser);
					} else if (text == 'Memory') {
						Memory = arrayOfMemory(parser);
					} else if (text == 'LabelComment1') {
						LabelComment1 = parser.getText();
					} else if (text == 'LabelComment2') {
						LabelComment2 = parser.getText();
					} else if (text == 'LabelComment3') {
						LabelComment3 = parser.getText();
					} else if (text == 'LabelComment4') {
						LabelComment4 = parser.getText();
					} else if (text == 'InventoryNumber') {
						InventoryNumber = parser.getText();
					} else if (text == 'DataWipeEmployeeEmail') {
						DataWipeEmployeeEmail = parser.getText();
					} else if (text == 'DiagnoseResults') {
						DiagnoseResults = arrayOfDiagnoseResults(parser);
					} else {
						System.debug(LoggingLevel.WARN, 'JSON2Apex consuming unrecognized property: '+text);
						consumeObject(parser);
					}
				}
			}
		}
	}
	
	public class Memory {
		public String Vendor {get;set;} 
		public String ComponentModel {get;set;} 
		public String SerialNumber {get;set;} 
		public String Description {get;set;} 
		public Integer MemoryComponentID {get;set;} 
		public String Width {get;set;} 
		public String Size {get;set;} 
		public String Slot {get;set;} 
		public String RAMType {get;set;} 
		public String CreatedAt {get;set;} 
		public String LastModifiedAt {get;set;} 
		public Boolean Deleted {get;set;} 
		public Integer ComponentID {get;set;} 
		public Integer CreatedBy {get;set;} 
		public Integer LastModifiedBy {get;set;} 
		public Integer CreatedAtTS {get;set;} 
		public Integer LastModifiedAtTS {get;set;} 

		public Memory(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Vendor') {
							Vendor = parser.getText();
						} else if (text == 'ComponentModel') {
							ComponentModel = parser.getText();
						} else if (text == 'SerialNumber') {
							SerialNumber = parser.getText();
						} else if (text == 'Description') {
							Description = parser.getText();
						} else if (text == 'Width') {
							Width = parser.getText();
						} else if (text == 'Size') {
							Size = parser.getText();
						} else if (text == 'Slot') {
							Slot = parser.getText();
						} else if (text == 'RAMType') {
							RAMType = parser.getText();
						} else if (text == 'CreatedAt') {
							CreatedAt = parser.getText();
						} else if (text == 'LastModifiedAt') {
							LastModifiedAt = parser.getText();
						} else if (text == 'Deleted') {
							Deleted = parser.getBooleanValue();
						} else if (text == 'CreatedAtTS') {
							CreatedAtTS = parser.getIntegerValue();
						} else if (text == 'LastModifiedAtTS') {
							LastModifiedAtTS = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Memory consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Batteries {
		public String Vendor {get;set;} 
		public String ComponentModel {get;set;} 
		public String SerialNumber {get;set;} 
		public String Description {get;set;} 
		public Integer BatteryComponentID {get;set;} 
		public String BatteryHealth {get;set;} 
		public String BatteryCycleCount {get;set;} 
		public String BatteryDesignCapacity {get;set;} 
		public String BatteryFullChargeCapacity {get;set;} 
		public String CreatedAt {get;set;} 
		public String LastModifiedAt {get;set;} 
		public Boolean Deleted {get;set;} 
		public Integer CreatedBy {get;set;} 
		public Integer LastModifiedBy {get;set;} 
		public Integer ComponentID {get;set;} 
		public Integer CreatedAtTS {get;set;} 
		public Integer LastModifiedAtTS {get;set;} 

		public Batteries(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Vendor') {
							Vendor = parser.getText();
						} else if (text == 'ComponentModel') {
							ComponentModel = parser.getText();
						} else if (text == 'SerialNumber') {
							SerialNumber = parser.getText();
						} else if (text == 'Description') {
							Description = parser.getText();
						} else if (text == 'BatteryHealth') {
							BatteryHealth = parser.getText();
						} else if (text == 'BatteryCycleCount') {
							BatteryCycleCount = parser.getText();
						} else if (text == 'BatteryDesignCapacity') {
							BatteryDesignCapacity = parser.getText();
						} else if (text == 'BatteryFullChargeCapacity') {
							BatteryFullChargeCapacity = parser.getText();
						} else if (text == 'CreatedAt') {
							CreatedAt = parser.getText();
						} else if (text == 'LastModifiedAt') {
							LastModifiedAt = parser.getText();
						} else if (text == 'Deleted') {
							Deleted = parser.getBooleanValue();
						} else if (text == 'CreatedAtTS') {
							CreatedAtTS = parser.getIntegerValue();
						} else if (text == 'LastModifiedAtTS') {
							LastModifiedAtTS = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Batteries consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class DiagnoseResults {
		public String Name {get;set;} 
		public String Key {get;set;} 
		public Object Description {get;set;} 
		public String ExecutionType {get;set;} 
		public String Group_Z {get;set;} // in json: Group
		public String Status {get;set;} 
		public Object Result {get;set;} 
		public String Start {get;set;} 
		public String End_Z {get;set;} // in json: End
		public string batteryResult;
        public KeyboardResult keyboardResult;
        public ScreenResult screenResult;
        public string usbResult;
        public string mouseResult;
		public DiagnoseResults(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Name') {
							Name = parser.getText();
						} else if (text == 'Key') {
							Key = parser.getText();
						} else if (text == 'Description') {
							Description = parser.readValueAs(Object.class);
						} else if (text == 'ExecutionType') {
							ExecutionType = parser.getText();
						} else if (text == 'Group') {
							Group_Z = parser.getText();
						} else if (text == 'Status') {
							Status = parser.getText();
						} else if (text == 'Result') {
                        if (Key == 'battery_capacity') {
                            batteryResult = parser.getText();
                        } else if (Key == 'keyboard') {
                            keyboardResult = (KeyboardResult) parser.readValueAs(KeyboardResult.class);
                        } else if (Key == 'screen' || Key == 'webcam') {
                            screenResult = (ScreenResult) parser.readValueAs(ScreenResult.class);
                        } else if (Key == 'usb') {
                            usbResult = parser.getText();
                        } else if (Key == 'mouse') {
                            mouseResult = parser.getText();
                        } else if (text == 'Start') {
							Start = parser.getText();
						} else if (text == 'End') {
							End_Z = parser.getText();
                        }
                        } else {
							System.debug(LoggingLevel.WARN, 'DiagnoseResults consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}        
        public class KeyboardResult {
            public List<String> BrokenKeys;
        }
        
        public class ScreenResult {
            public List<IssueEntry> Issues;
            public List<Object> PixelLocations;
        }
        
        public class IssueEntry {
            public Boolean IssuePresent;
            public String Name;
        }        
	public class Processors {
		public String Vendor {get;set;} 
		public String ComponentModel {get;set;} 
		public String SerialNumber {get;set;} 
		public String Description {get;set;}
		public String BusInfo {get;set;} 
		public String Capacity {get;set;} 
		public String Clock {get;set;} 
		public String Size {get;set;} 
		public String Slot {get;set;} 
		public String Version {get;set;} 
		public String Width {get;set;} 
		public String Generation {get;set;} 
		public String ShortName {get;set;} 
        public String ModelNumber {get;set;}
		public String CreatedAt {get;set;} 
		public String LastModifiedAt {get;set;} 
		public Boolean Deleted {get;set;}
		public Integer LastModifiedBy {get;set;} 
		public Integer CreatedAtTS {get;set;} 
		public Integer LastModifiedAtTS {get;set;} 

		public Processors(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Vendor') {
							Vendor = parser.getText();
						} else if (text == 'ComponentModel') {
							ComponentModel = parser.getText();
						} else if (text == 'SerialNumber') {
							SerialNumber = parser.getText();
						} else if (text == 'Description') {
							Description = parser.getText();
						} else if (text == 'BusInfo') {
							BusInfo = parser.getText();
						} else if (text == 'Capacity') {
							Capacity = parser.getText();
						} else if (text == 'Clock') {
							Clock = parser.getText();
						} else if (text == 'Size') {
							Size = parser.getText();
						} else if (text == 'Slot') {
							Slot = parser.getText();
						} else if (text == 'Version') {
							Version = parser.getText();
						} else if (text == 'Width') {
							Width = parser.getText();
						} else if (text == 'Generation') {
							Generation = parser.getText();
						} else if (text == 'ShortName') {
							ShortName = parser.getText();
						}else if (text == 'ModelNumber') {
							ModelNumber = parser.getText();
						} else if (text == 'CreatedAt') {
							CreatedAt = parser.getText();
						} else if (text == 'LastModifiedAt') {
							LastModifiedAt = parser.getText();
						} else if (text == 'Deleted') {
							Deleted = parser.getBooleanValue();
						} else if (text == 'CreatedAtTS') {
							CreatedAtTS = parser.getIntegerValue();
						} else if (text == 'LastModifiedAtTS') {
							LastModifiedAtTS = parser.getIntegerValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Processors consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Motherboards {
		public String Vendor {get;set;} 
		public String ComponentModel {get;set;} 
		public String SerialNumber {get;set;} 
		public String Description {get;set;} 

		public Motherboards(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'Vendor') {
							Vendor = parser.getText();
						} else if (text == 'ComponentModel') {
							ComponentModel = parser.getText();
						} else if (text == 'SerialNumber') {
							SerialNumber = parser.getText();
						} else if (text == 'Description') {
							Description = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Motherboards consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	
	public static SecurazetoSalesforceJson parse(String json) {
		System.JSONParser parser = System.JSON.createParser(json);
		return new SecurazetoSalesforceJson(parser);
	}
	
	public static void consumeObject(System.JSONParser parser) {
		Integer depth = 0;
		do {
			System.JSONToken curr = parser.getCurrentToken();
			if (curr == System.JSONToken.START_OBJECT || 
				curr == System.JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == System.JSONToken.END_OBJECT ||
				curr == System.JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}
	

    private static List<DiskDrives> arrayOfDiskDrives(System.JSONParser p) {
        List<DiskDrives> res = new List<DiskDrives>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new DiskDrives(p));
        }
        return res;
    }





    private static List<Batteries> arrayOfBatteries(System.JSONParser p) {
        List<Batteries> res = new List<Batteries>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Batteries(p));
        }
        return res;
    }




    private static List<DiagnoseResults> arrayOfDiagnoseResults(System.JSONParser p) {
        List<DiagnoseResults> res = new List<DiagnoseResults>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new DiagnoseResults(p));
        }
        return res;
    }


    private static List<Memory> arrayOfMemory(System.JSONParser p) {
        List<Memory> res = new List<Memory>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Memory(p));
        }
        return res;
    }




    private static List<Motherboards> arrayOfMotherboards(System.JSONParser p) {
        List<Motherboards> res = new List<Motherboards>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Motherboards(p));
        }
        return res;
    }






    private static List<Processors> arrayOfProcessors(System.JSONParser p) {
        List<Processors> res = new List<Processors>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Processors(p));
        }
        return res;
    }



}