public class razor_to_sfdc_salesorder_JSON {
    public class Salesorder {
        public String razor_salesorder;
        public String salesorder_stage;
        public String account_name;
        public String account_Id;
        public String contact_name;
        public String salesorder_type;
        public List<Sfdc_package> sfdc_package;
        public List<Sfdc_asset> sfdc_asset;
    }
    
    public List<Salesorder> salesorder;
    
    public class Sfdc_asset {
        public String razor_ID;
        public String salesorder_no;
        public String package_no;
        public String sold_price;
    }
    
    public class Sfdc_package {
        public String package_number;
    }
    
    
    public static razor_to_sfdc_salesorder_JSON parse(String json) {
        return (razor_to_sfdc_salesorder_JSON) System.JSON.deserialize(json, razor_to_sfdc_salesorder_JSON.class);
    }
}