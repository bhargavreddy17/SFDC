public class asset_to_razor_parser {
    public List<asset> asset;
    public class asset {
	public String Status;
	public String Record_id;
	public String Razor_id;
	public String Object_name;
	public String error;
    }
	
	public static asset_to_razor_parser parse(String json) {
		return (asset_to_razor_parser) System.JSON.deserialize(json, asset_to_razor_parser.class);
	}
}