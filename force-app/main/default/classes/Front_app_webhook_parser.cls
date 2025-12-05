public class Front_app_webhook_parser {
public class Assignee {
		public Links_Y x_links {get;set;} // in json: _links
		public String id {get;set;} 
		public String email {get;set;} 
		public String username {get;set;} 
		public String first_name {get;set;} 
		public String last_name {get;set;} 
		public Boolean is_admin {get;set;} 
		public Boolean is_available {get;set;} 
		public Boolean is_blocked {get;set;} 
		public Custom_fields custom_fields {get;set;} 

		public Assignee(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links_Y(parser);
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
							System.debug(LoggingLevel.WARN, 'Assignee consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Meta {
		public String type {get;set;} 

		public Meta(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'type') {
							type = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Meta consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public Links x_links {get;set;} // in json: _links
	public String id {get;set;} 
	public String type {get;set;} 
	public Double emitted_at {get;set;} 
	public Conversation conversation {get;set;} 
	public Source source {get;set;} 
	public Target target {get;set;} 

	public Front_app_webhook_parser(JSONParser parser) {
		while (parser.nextToken() != System.JSONToken.END_OBJECT) {
			if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
				String text = parser.getText();
				if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
					if (text == '_links') {
						x_links = new Links(parser);
					} else if (text == 'id') {
						id = parser.getText();
					} else if (text == 'type') {
						type = parser.getText();
					} else if (text == 'emitted_at') {
						emitted_at = parser.getDoubleValue();
					} else if (text == 'conversation') {
						conversation = new Conversation(parser);
					} else if (text == 'source') {
						source = new Source(parser);
					} else if (text == 'target') {
						target = new Target(parser);
					} else {
						System.debug(LoggingLevel.WARN, 'JSON2Apex consuming unrecognized property: '+text);
						consumeObject(parser);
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
	
	public class Links_U {
		public String self {get;set;} 
		public Related_V related {get;set;} 

		public Links_U(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related_V(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_U consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Recipient {
		public Links_X x_links {get;set;} // in json: _links
		public String name {get;set;} 
		public String handle {get;set;} 
		public String role {get;set;} 

		public Recipient(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links_X(parser);
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'handle') {
							handle = parser.getText();
						} else if (text == 'role') {
							role = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Recipient consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Conversation {
		public Links_Z x_links {get;set;} // in json: _links
		public String id {get;set;} 
		public String subject {get;set;} 
		public String status {get;set;} 
		public Assignee assignee {get;set;} 
		public Recipient recipient {get;set;} 
		public List<Tags> tags {get;set;} 
		public List<Custom_fields> links {get;set;} 
		public Custom_fields custom_fields {get;set;} 
		public Double created_at {get;set;} 
		public Boolean is_private {get;set;} 
		public List<Custom_fields> scheduled_reminders {get;set;} 
		public Custom_fields metadata {get;set;} 

		public Conversation(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links_Z(parser);
						} else if (text == 'id') {
							id = parser.getText();
						} else if (text == 'subject') {
							subject = parser.getText();
						} else if (text == 'status') {
							status = parser.getText();
						} else if (text == 'assignee') {
							assignee = new Assignee(parser);
						} else if (text == 'recipient') {
							recipient = new Recipient(parser);
						} else if (text == 'tags') {
							tags = arrayOfTags(parser);
						} else if (text == 'links') {
							links = arrayOfCustom_fields(parser);
						} else if (text == 'custom_fields') {
							custom_fields = new Custom_fields(parser);
						} else if (text == 'created_at') {
							created_at = parser.getDoubleValue();
						} else if (text == 'is_private') {
							is_private = parser.getBooleanValue();
						} else if (text == 'scheduled_reminders') {
							scheduled_reminders = arrayOfCustom_fields(parser);
						} else if (text == 'metadata') {
							metadata = new Custom_fields(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Conversation consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Data {
		public Links_U x_links {get;set;} // in json: _links
		public String id {get;set;} 
		public String name {get;set;} 
		public String highlight {get;set;} 
		public Boolean is_private {get;set;} 
		public Boolean is_visible_in_conversation_lists {get;set;} 
		public Double updated_at {get;set;} 
		public Double created_at {get;set;} 

		public Data(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links_U(parser);
						} else if (text == 'id') {
							id = parser.getText();
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'highlight') {
							highlight = parser.getText();
						} else if (text == 'is_private') {
							is_private = parser.getBooleanValue();
						} else if (text == 'is_visible_in_conversation_lists') {
							is_visible_in_conversation_lists = parser.getBooleanValue();
						} else if (text == 'updated_at') {
							updated_at = parser.getDoubleValue();
						} else if (text == 'created_at') {
							created_at = parser.getDoubleValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Data consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Source {
		public Meta x_meta {get;set;} // in json: _meta
		public Assignee data {get;set;} 

		public Source(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_meta') {
							x_meta = new Meta(parser);
						} else if (text == 'data') {
							data = new Assignee(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Source consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links_Z {
		public String self {get;set;} 
		public Related related {get;set;} 

		public Links_Z(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_Z consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Target {
		public Meta x_meta {get;set;} // in json: _meta
		public Data data {get;set;} 

		public Target(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_meta') {
							x_meta = new Meta(parser);
						} else if (text == 'data') {
							data = new Data(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Target consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related {
		public String events {get;set;} 
		public String followers {get;set;} 
		public String messages {get;set;} 
		public String comments {get;set;} 
		public String inboxes {get;set;} 
		public String last_message {get;set;} 

		public Related(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'events') {
							events = parser.getText();
						} else if (text == 'followers') {
							followers = parser.getText();
						} else if (text == 'messages') {
							messages = parser.getText();
						} else if (text == 'comments') {
							comments = parser.getText();
						} else if (text == 'inboxes') {
							inboxes = parser.getText();
						} else if (text == 'last_message') {
							last_message = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Related consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links_X {
		public Related_Y related {get;set;} 

		public Links_X(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'related') {
							related = new Related_Y(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_X consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links_Y {
		public String self {get;set;} 
		public Related_Z related {get;set;} 

		public Links_Y(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related_Z(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_Y consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links_V {
		public String self {get;set;} 
		public Related_W related {get;set;} 

		public Links_V(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related_W(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_V consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links_W {
		public String self {get;set;} 
		public Related_X related {get;set;} 

		public Links_W(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else if (text == 'related') {
							related = new Related_X(parser);
						} else {
							System.debug(LoggingLevel.WARN, 'Links_W consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related_W {
		public String conversations {get;set;} 
		public String owner {get;set;} 
		public String parent_tag {get;set;} 
		public Object children {get;set;} 

		public Related_W(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'conversations') {
							conversations = parser.getText();
						} else if (text == 'owner') {
							owner = parser.getText();
						} else if (text == 'parent_tag') {
							parent_tag = parser.getText();
						} else if (text == 'children') {
							children = parser.readValueAs(Object.class);
						} else {
							System.debug(LoggingLevel.WARN, 'Related_W consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Links {
		public String self {get;set;} 

		public Links(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'self') {
							self = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Links consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related_V {
		public String conversations {get;set;} 
		public String owner {get;set;} 
		public Object parent_tag {get;set;} 
		public Object children {get;set;} 

		public Related_V(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'conversations') {
							conversations = parser.getText();
						} else if (text == 'owner') {
							owner = parser.getText();
						} else if (text == 'parent_tag') {
						//	parent_tag = parser.readValueAs(Object.class);
						} else if (text == 'children') {
							children = parser.readValueAs(Object.class);
						} else {
							System.debug(LoggingLevel.WARN, 'Related_V consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related_Z {
		public String inboxes {get;set;} 
		public String conversations {get;set;} 

		public Related_Z(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'inboxes') {
							inboxes = parser.getText();
						} else if (text == 'conversations') {
							conversations = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Related_Z consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related_Y {
		public String contact {get;set;} 

		public Related_Y(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'contact') {
							contact = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Related_Y consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Tags {
		public Links_W x_links {get;set;} // in json: _links
		public String id {get;set;} 
		public String name {get;set;} 
		public String highlight {get;set;} 
		public Boolean is_private {get;set;} 
		public Boolean is_visible_in_conversation_lists {get;set;} 
		public Double updated_at {get;set;} 
		public Double created_at {get;set;} 

		public Tags(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == '_links') {
							x_links = new Links_W(parser);
						} else if (text == 'id') {
							id = parser.getText();
						} else if (text == 'name') {
							name = parser.getText();
						} else if (text == 'highlight') {
							highlight = parser.getText();
						} else if (text == 'is_private') {
							is_private = parser.getBooleanValue();
						} else if (text == 'is_visible_in_conversation_lists') {
							is_visible_in_conversation_lists = parser.getBooleanValue();
						} else if (text == 'updated_at') {
							updated_at = parser.getDoubleValue();
						} else if (text == 'created_at') {
							created_at = parser.getDoubleValue();
						} else {
							System.debug(LoggingLevel.WARN, 'Tags consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	public class Related_X {
		public String conversations {get;set;} 
		public String owner {get;set;} 
		public Object parent_tag {get;set;} 
		public String children {get;set;} 

		public Related_X(JSONParser parser) {
			while (parser.nextToken() != System.JSONToken.END_OBJECT) {
				if (parser.getCurrentToken() == System.JSONToken.FIELD_NAME) {
					String text = parser.getText();
					if (parser.nextToken() != System.JSONToken.VALUE_NULL) {
						if (text == 'conversations') {
							conversations = parser.getText();
						} else if (text == 'owner') {
							owner = parser.getText();
						} else if (text == 'children') {
							children = parser.getText();
						} else {
							System.debug(LoggingLevel.WARN, 'Related_X consuming unrecognized property: '+text);
							consumeObject(parser);
						}
					}
				}
			}
		}
	}
	
	
	public static Front_app_webhook_parser parse(String json) {
		System.JSONParser parser = System.JSON.createParser(json);
		return new Front_app_webhook_parser(parser);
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
	





    private static List<Custom_fields> arrayOfCustom_fields(System.JSONParser p) {
        List<Custom_fields> res = new List<Custom_fields>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Custom_fields(p));
        }
        return res;
    }















    private static List<Tags> arrayOfTags(System.JSONParser p) {
        List<Tags> res = new List<Tags>();
        if (p.getCurrentToken() == null) p.nextToken();
        while (p.nextToken() != System.JSONToken.END_ARRAY) {
            res.add(new Tags(p));
        }
        return res;
    }

}