public class asset_to_razor_parser_salesorder {
public List<asset> asset;
    public class asset {
		public string Object_name;
        public String Record_id;
        public String salesorder_id;
        public String salesorder_package_id;
        public String Razor_id;
        public String Status;
        public String error;
    }
	
	public static asset_to_razor_parser_salesorder parse(String json) {
		return (asset_to_razor_parser_salesorder) System.JSON.deserialize(json, asset_to_razor_parser_salesorder.class);
	}
}