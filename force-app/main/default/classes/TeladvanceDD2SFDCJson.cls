public class TeladvanceDD2SFDCJson {

public class DiskDrives {
		public String SerialNumber;
		public String WipeStatus;
		public String WipeMethod;
		public String WipeFinished;
		public String DataWipeEmployee;
		public String DataWipeEmployeeEmail;
	}

	public String SFAssetID;
	public String SerialNumber;
    public String ImeiNumber;
    public String Category;
    public String Manufacturer;
    public String Partnumber;
	public Integer Memory;
	public String CPU;
	public Integer Storage;
	public String Defects;
	public String LocationName;
	public String LabelComment1;
	public String LabelComment2;
	public String LabelComment3;
	public String LabelComment4;
	public List<DiskDrives> DiskDrives;
	
	public static TeladvanceDD2SFDCJson parse(String json) {
		return (TeladvanceDD2SFDCJson) System.JSON.deserialize(json, TeladvanceDD2SFDCJson.class);
	}
}