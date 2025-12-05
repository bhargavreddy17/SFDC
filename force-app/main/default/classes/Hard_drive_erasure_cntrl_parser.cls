public class Hard_drive_erasure_cntrl_parser {

	public List<Asset> Asset;

	public class Asset {
		public String Serial_Number;
		public String Erasure_status;
        public String Erasure_date; 
	}

	
	public static Hard_drive_erasure_cntrl_parser parse(String json) {
		return (Hard_drive_erasure_cntrl_parser) System.JSON.deserialize(json, Hard_drive_erasure_cntrl_parser.class);
	}
}