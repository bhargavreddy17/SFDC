public class razor_to_SFDC_Parser {
    public List<Lots> lots;
	public class Lots {
		public String sfdc_lot_number;
		public String sfdc_lot_id;
		public String lot_status;
        public string Razor_inbound_order;
		public List<Sfdc_lot_package> sfdc_lot_package;
		public List<Sfdc_asset> sfdc_asset;
    }
	public class Sfdc_lot_package {
		public String razor_lot_ID;
        public String lp_status;
        public string razor_weight;
	}
	public class Sfdc_asset {
		public String razor_lot_ID;
		public String razor_ID;
		public String razor_lot_no;
		public String stage;
		public String part_number;
        public String manufacturer;
		public String serial_number;
		public String defects;
        public string sfdc_itemid;
	}
    public static razor_to_SFDC_Parser parse(String json) {
        return (razor_to_SFDC_Parser) System.JSON.deserialize(json, razor_to_SFDC_Parser.class);
    }
}