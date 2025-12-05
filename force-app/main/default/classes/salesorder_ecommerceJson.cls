public class salesorder_ecommerceJson {  
	public String SFAccountID;
	public Date SalesOrder_Date;
	public String InvoiceNumber;
	public String Stage;
    public string Types;
	public List<Items> Items;
	public class Items {
		public String SFAssetID;
		public decimal SoldPrice;
        public integer Quantity;
	}
    public static salesorder_ecommerceJson parse(String json) {
        return (salesorder_ecommerceJson) System.JSON.deserialize(json, salesorder_ecommerceJson.class);
    }
}