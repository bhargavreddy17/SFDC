public class Razor_to_SFDC_Masteritem_Parser {
    
    public List<Master_Item> Master_Item;

	public class Master_Item {
		public String Category_config;
		public String Item_Number;
		public String Manufacturer;
		public String Default_Disposition;
        public String razor_id;
	}

	
	public static Razor_to_SFDC_Masteritem_Parser parse(String json) {
		return (Razor_to_SFDC_Masteritem_Parser) System.JSON.deserialize(json, Razor_to_SFDC_Masteritem_Parser.class);
	}

}