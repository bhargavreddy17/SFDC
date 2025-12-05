public class razor_to_SFDC_data_destruction_parsor {

    public List<Data_Destruction> Data_Destruction;

	public class Data_Destruction {
		public String Asset;
		public String Erasure_Status;
		public String HDDSerialNo;
		public string Erasure_Date;
		public String Erasure_Method;
		public String Lot_No;
		public String Erasure_Source;
		public String Tested_By;
	}

	
	public static razor_to_SFDC_data_destruction_parsor parse(String json) {
		return (razor_to_SFDC_data_destruction_parsor) System.JSON.deserialize(json, razor_to_SFDC_data_destruction_parsor.class);
	}
}