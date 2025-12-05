public class custom_quote_parser {

	public Decimal unitPriceManual;
	public String Id;

	
	public static List<custom_quote_parser> parse(String json) {
		return (List<custom_quote_parser>) System.JSON.deserialize(json, List<custom_quote_parser>.class);
	}
}