public class helix_salesorder_parser {

	public List<Sales_Order> Sales_Order_list {get;set;} 

	public helix_salesorder_parser(JSONParser parser) {
		while (parser.nextToken() != System.JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
					if (text == 'Sales_Order') {
						Sales_Order_list = arrayOfSales_Order(parser);
					} else {
						System.debug(LoggingLevel.WARN, 'JSON2Apex consuming unrecognized property: '+text);
						consumeObject(parser);
					}
				}
			}
		}
	}
	
	public class Sales_Order {
		public String SF_Account {get;set;} 
		public String Invoice {get;set;} 
		public string Serial_Number {get;set;} 
        public string Asset_id {get;set;} 
		public Decimal Price {get;set;} 
		public Decimal Tax {get;set;} 

		public Sales_Order(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'SF_Account') {
							SF_Account = parser.getText();
						} else if (text == 'Invoice') {
							Invoice = parser.getText();
						} else if (text == 'Serial_Number') {
							Serial_Number = parser.getText();
						} else if (text == 'Asset_id') {
							Asset_id = parser.getText();
						} else if (text == 'Price') {
							Price = parser.getDecimalValue();
						} else if (text == 'Tax') {
							Tax = parser.getDecimalValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Sales Order consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	
	public static helix_salesorder_parser parse(String json) {
		System.JSONParser parser = System.JSON.createParser(json);
		return new helix_salesorder_parser(parser);
	}
	
	public static void consumeObject(System.JSONParser parser) {
		Integer depth = 0;
		do {
			System.JSONToken curr = parser.getCurrentToken();
			if (curr == System.JSONToken.START_OBJECT || 
				curr == System.JSONToken.START_ARRAY) {
				depth++;
			} else if (curr == System.JSONToken.END_OBJECT ||
				curr == System.JSONToken.END_ARRAY) {
				depth--;
			}
		} while (depth > 0 && parser.nextToken() != null);
	}
	

    private static List<Sales_Order> arrayOfSales_Order(System.JSONParser p) {
        List<Sales_Order> res = new List<Sales_Order>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Sales_Order(p));
        }
        return res;
    }
}