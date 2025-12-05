public class brokerbincontroller_json {

	public String code;
	public String message;
	public Request request;
	

	public class Request {
		public String guid;
		public String partsno;
		public String mfg;
		public String cond;
		public Integer qty;
		public String price;
		public String description;
		public String status;
		public String clei;
	}

	
	public static Brokerbincontroller_json parse(String json) {
		return (Brokerbincontroller_json) System.JSON.deserialize(json, Brokerbincontroller_json.class);
	}
}