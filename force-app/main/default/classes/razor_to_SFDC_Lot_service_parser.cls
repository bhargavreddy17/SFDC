public class razor_to_SFDC_Lot_service_parser {
    
    public List<Lot_Service> Lot_Service;

	public class Lot_Service {
		public String Lot_Number;
        public String Lot_service_razor_id;
		public String Service_Type;
		public Decimal Quantity;
		public Decimal Unit_Price;
		public String Description;
	}

	
	public static razor_to_SFDC_Lot_service_parser parse(String json) {
		return (razor_to_SFDC_Lot_service_parser) System.JSON.deserialize(json, razor_to_SFDC_Lot_service_parser.class);
	}


}