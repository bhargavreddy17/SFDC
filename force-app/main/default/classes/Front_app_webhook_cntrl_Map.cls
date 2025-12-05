public class Front_app_webhook_cntrl_Map {
	public class Related {
		public String inboxes {get;set;} 
		public String conversations {get;set;} 
		public Related(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'inboxes') {
							inboxes = parser.getText();
						} else if (text == 'conversations') {
							conversations = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Related consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}	
	public List<Results> x_results {get;set;} // in json: _results
	public Front_app_webhook_cntrl_Map(JSONParser parser) {
		while (parser.nextToken() != System.JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
					if (text == '_results') {
						x_results = arrayOfResults(parser);
					} else {
						System.debug(LoggingLevel.WARN, 'JSON2Apex consuming unrecognized property: '+text);
						consumeObject(parser);
					}
				}
			}
		}
	}	
	public class Results {
		public Links x_links {get;set;} // in json: _links
		public String id {get;set;} 
		public String email {get;set;} 
		public String username {get;set;} 
		public String first_name {get;set;} 
		public String last_name {get;set;} 
		public Boolean is_admin {get;set;} 
		public Boolean is_available {get;set;} 
		public Boolean is_blocked {get;set;} 
		public Custom_fields custom_fields {get;set;} 
		public Results(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links(parser);
						} else if (text == 'id') {
							id = parser.getText();
						} else if (text == 'email') {
							email = parser.getText();
						} else if (text == 'username') {
							username = parser.getText();
						} else if (text == 'first_name') {
							first_name = parser.getText();
						} else if (text == 'last_name') {
							last_name = parser.getText();
						} else if (text == 'is_admin') {
							is_admin = parser.getBooleanValue();
						} else if (text == 'is_available') {
							is_available = parser.getBooleanValue();
						} else if (text == 'is_blocked') {
							is_blocked = parser.getBooleanValue();
						} else if (text == 'custom_fields') {
							custom_fields = new Custom_fields(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Results consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}	
	public class Custom_fields {
		public Custom_fields(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						{
							System.debug(LoggingLevel.WARN, 'Custom_fields consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}	
	public class Links {
		public String self {get;set;} 
		public Related related {get;set;} 
		public Links(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}	
	public static Front_app_webhook_cntrl_Map parse(String json) {
		System.JSONParser parser = System.JSON.createParser(json);
		return new Front_app_webhook_cntrl_Map(parser);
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
    private static List<Results> arrayOfResults(System.JSONParser p) {
        List<Results> res = new List<Results>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Results(p));
        }
        return res;
    }
}