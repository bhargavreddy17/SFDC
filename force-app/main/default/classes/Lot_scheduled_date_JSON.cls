public class Lot_scheduled_date_JSON {
  
    public List<lots> lots;
    public class lots {
		public String lot_Name;
		public string Schedule_date;
	}	
	public static Lot_scheduled_date_JSON parse(String json) {
		return (Lot_scheduled_date_JSON) System.JSON.deserialize(json, Lot_scheduled_date_JSON.class);
	}
}