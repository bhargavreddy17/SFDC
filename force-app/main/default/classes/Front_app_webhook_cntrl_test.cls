@IsTest
public class Front_app_webhook_cntrl_test {     
    @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        System.runAs(u1) {
            Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            accountObj.NumberOfEmployees =100;
            update accountObj;
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        }
    }
    @isTest static void Front_app_webhook_cntrl_test(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Contact conobj = [Select id,name from Contact limit 1];
        conobj.Email ='test@gmail.com';
        update conobj;
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/frontapp_Webhook'; 
        req.httpMethod = 'Post';
        String postData =  '{"conversation\":{'+
            
            '"recipient\": {'+
            '"_links\": {'+
            '"related\": {'+
            '\"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_2bge6ht\"}},'+
            '\"name\": "Adam zonzalez",'+
            '\"handle\": "mailto:test@gmail.com",'+
            '\"role\": "from"'+
            ' }}'+
            '}'; 
        req.requestBody = Blob.valueof(postData);
        RestContext.request = req; 
        RestContext.response= res;
        Test.startTest();
        Front_app_webhook_cntrl.handlePost();
        list<string> stringlist =new list<String>();
        stringlist.add('Test@availRecovery.com');
        Front_app_webhook_cntrl.UpdateConvo('',	'cnv_udkgq3l');
        Front_app_webhook_cntrl.SendAccountSize('','');
        Front_app_webhook_cntrl.test();
    }
   
    static testMethod void testParse() {
        String json = '{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/events/evt_3ip6j4o1\"},\"id\":\"evt_3ip6j4o1\",\"type\":\"tag\",\"emitted_at\":1687431059.924,\"conversation\":{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l\",\"related\":{\"events\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l/events\",\"followers\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l/followers\",\"messages\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l/messages\",\"comments\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l/comments\",\"inboxes\":\"https://avail-recovery.api.frontapp.com/conversations/cnv_udkgq3l/inboxes\",\"last_message\":\"https://avail-recovery.api.frontapp.com/messages/msg_1oljdf1d?referer=conversation\"}},\"id\":\"cnv_udkgq3l\",\"subject\":\"Re: Disposal of IT equipment at PineBridge Investments\",\"status\":\"archived\",\"assignee\":{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6q21t\",\"related\":{\"inboxes\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6q21t/inboxes\",\"conversations\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6q21t/conversations\"}},\"id\":\"tea_6q21t\",\"email\":\"gknox@itadusa.com\",\"username\":\"gknox\",\"first_name\":\"Graham\",\"last_name\":\"Knox\",\"is_admin\":false,\"is_available\":true,\"is_blocked\":false,\"custom_fields\":{}},\"recipient\":{\"_links\":{\"related\":{\"contact\":\"https://avail-recovery.api.frontapp.com/contacts/crd_23sxkpt\"}},\"name\":\"Madeson, Eric\",\"handle\":\"eric.madeson@pinebridge.com\",\"role\":\"to\"},\"tags\":[{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/tags/tag_2go25d\",\"related\":{\"conversations\":\"https://avail-recovery.api.frontapp.com/tags/tag_2go25d/conversations\",\"owner\":\"https://avail-recovery.api.frontapp.com/teams/tim_3l44h\",\"parent_tag\":null,\"children\":\"https://avail-recovery.api.frontapp.com/tags/tag_2go25d/children\"}},\"id\":\"tag_2go25d\",\"name\":\"Teladvance\",\"highlight\":\"red\",\"is_private\":false,\"is_visible_in_conversation_lists\":true,\"updated_at\":1687429502.019,\"created_at\":1641333042.728},{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3tt\",\"related\":{\"conversations\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3tt/conversations\",\"owner\":\"https://avail-recovery.api.frontapp.com/teams/tim_3l44h\",\"parent_tag\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3oh\",\"children\":null}},\"id\":\"tag_2vp3tt\",\"name\":\"Interested\",\"highlight\":\"green\",\"is_private\":false,\"is_visible_in_conversation_lists\":true,\"updated_at\":1687428230.288,\"created_at\":1671731427.925},{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3vl\",\"related\":{\"conversations\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3vl/conversations\",\"owner\":\"https://avail-recovery.api.frontapp.com/teams/tim_3l44h\",\"parent_tag\":\"https://avail-recovery.api.frontapp.com/tags/tag_2vp3oh\",\"children\":null}},\"id\":\"tag_2vp3vl\",\"name\":\"Not Interested\",\"highlight\":\"red\",\"is_private\":false,\"is_visible_in_conversation_lists\":true,\"updated_at\":1687429506.425,\"created_at\":1671731449.603}],\"links\":[],\"custom_fields\":{},\"created_at\":1687273950.358,\"is_private\":false,\"scheduled_reminders\":[],\"metadata\":{}},\"source\":{\"_meta\":{\"type\":\"teammate\"},\"data\":{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6ura9\",\"related\":{\"inboxes\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6ura9/inboxes\",\"conversations\":\"https://avail-recovery.api.frontapp.com/teammates/tea_6ura9/conversations\"}},\"id\":\"tea_6ura9\",\"email\":\"deepakarora@keenagile.com\",\"username\":\"deepakarora\",\"first_name\":\"Deepak\",\"last_name\":\"Arora\",\"is_admin\":false,\"is_available\":true,\"is_blocked\":false,\"custom_fields\":{}}},\"target\":{\"_meta\":{\"type\":\"tag\"},\"data\":{\"_links\":{\"self\":\"https://avail-recovery.api.frontapp.com/tags/tag_33s9ep\",\"related\":{\"conversations\":\"https://avail-recovery.api.frontapp.com/tags/tag_33s9ep/conversations\",\"owner\":\"https://avail-recovery.api.frontapp.com/teams/tim_3l44h\",\"parent_tag\":null,\"children\":null}},\"id\":\"tag_33s9ep\",\"name\":\"RouteTesting\",\"highlight\":\"😀\",\"is_private\":false,\"is_visible_in_conversation_lists\":true,\"updated_at\":1687430926.344,\"created_at\":1686237510.239}}}';
		Front_app_webhook_parser r = Front_app_webhook_parser.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Assignee objAssignee = new Front_app_webhook_parser.Assignee(System.JSON.createParser(json));
		System.assert(objAssignee != null);
		System.assert(objAssignee.x_links == null);
		System.assert(objAssignee.id == null);
		System.assert(objAssignee.email == null);
		System.assert(objAssignee.username == null);
		System.assert(objAssignee.first_name == null);
		System.assert(objAssignee.last_name == null);
		System.assert(objAssignee.is_admin == null);
		System.assert(objAssignee.is_available == null);
		System.assert(objAssignee.is_blocked == null);
		System.assert(objAssignee.custom_fields == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Meta objMeta = new Front_app_webhook_parser.Meta(System.JSON.createParser(json));
		System.assert(objMeta != null);
		System.assert(objMeta.type == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser objFront_app_webhook_parser = new Front_app_webhook_parser(System.JSON.createParser(json));
		System.assert(objFront_app_webhook_parser != null);
		System.assert(objFront_app_webhook_parser.x_links == null);
		System.assert(objFront_app_webhook_parser.id == null);
		System.assert(objFront_app_webhook_parser.type == null);
		System.assert(objFront_app_webhook_parser.emitted_at == null);
		System.assert(objFront_app_webhook_parser.conversation == null);
		System.assert(objFront_app_webhook_parser.source == null);
		System.assert(objFront_app_webhook_parser.target == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Custom_fields objCustom_fields = new Front_app_webhook_parser.Custom_fields(System.JSON.createParser(json));
		System.assert(objCustom_fields != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_U objLinks_U = new Front_app_webhook_parser.Links_U(System.JSON.createParser(json));
		System.assert(objLinks_U != null);
		System.assert(objLinks_U.self == null);
		System.assert(objLinks_U.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Recipient objRecipient = new Front_app_webhook_parser.Recipient(System.JSON.createParser(json));
		System.assert(objRecipient != null);
		System.assert(objRecipient.x_links == null);
		System.assert(objRecipient.name == null);
		System.assert(objRecipient.handle == null);
		System.assert(objRecipient.role == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Conversation objConversation = new Front_app_webhook_parser.Conversation(System.JSON.createParser(json));
		System.assert(objConversation != null);
		System.assert(objConversation.x_links == null);
		System.assert(objConversation.id == null);
		System.assert(objConversation.subject == null);
		System.assert(objConversation.status == null);
		System.assert(objConversation.assignee == null);
		System.assert(objConversation.recipient == null);
		System.assert(objConversation.tags == null);
		System.assert(objConversation.links == null);
		System.assert(objConversation.custom_fields == null);
		System.assert(objConversation.created_at == null);
		System.assert(objConversation.is_private == null);
		System.assert(objConversation.scheduled_reminders == null);
		System.assert(objConversation.metadata == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Data objData = new Front_app_webhook_parser.Data(System.JSON.createParser(json));
		System.assert(objData != null);
		System.assert(objData.x_links == null);
		System.assert(objData.id == null);
		System.assert(objData.name == null);
		System.assert(objData.highlight == null);
		System.assert(objData.is_private == null);
		System.assert(objData.is_visible_in_conversation_lists == null);
		System.assert(objData.updated_at == null);
		System.assert(objData.created_at == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Source objSource = new Front_app_webhook_parser.Source(System.JSON.createParser(json));
		System.assert(objSource != null);
		System.assert(objSource.x_meta == null);
		System.assert(objSource.data == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_Z objLinks_Z = new Front_app_webhook_parser.Links_Z(System.JSON.createParser(json));
		System.assert(objLinks_Z != null);
		System.assert(objLinks_Z.self == null);
		System.assert(objLinks_Z.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Target objTarget = new Front_app_webhook_parser.Target(System.JSON.createParser(json));
		System.assert(objTarget != null);
		System.assert(objTarget.x_meta == null);
		System.assert(objTarget.data == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related objRelated = new Front_app_webhook_parser.Related(System.JSON.createParser(json));
		System.assert(objRelated != null);
		System.assert(objRelated.events == null);
		System.assert(objRelated.followers == null);
		System.assert(objRelated.messages == null);
		System.assert(objRelated.comments == null);
		System.assert(objRelated.inboxes == null);
		System.assert(objRelated.last_message == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_X objLinks_X = new Front_app_webhook_parser.Links_X(System.JSON.createParser(json));
		System.assert(objLinks_X != null);
		System.assert(objLinks_X.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_Y objLinks_Y = new Front_app_webhook_parser.Links_Y(System.JSON.createParser(json));
		System.assert(objLinks_Y != null);
		System.assert(objLinks_Y.self == null);
		System.assert(objLinks_Y.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_V objLinks_V = new Front_app_webhook_parser.Links_V(System.JSON.createParser(json));
		System.assert(objLinks_V != null);
		System.assert(objLinks_V.self == null);
		System.assert(objLinks_V.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links_W objLinks_W = new Front_app_webhook_parser.Links_W(System.JSON.createParser(json));
		System.assert(objLinks_W != null);
		System.assert(objLinks_W.self == null);
		System.assert(objLinks_W.related == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related_W objRelated_W = new Front_app_webhook_parser.Related_W(System.JSON.createParser(json));
		System.assert(objRelated_W != null);
		System.assert(objRelated_W.conversations == null);
		System.assert(objRelated_W.owner == null);
		System.assert(objRelated_W.parent_tag == null);
		System.assert(objRelated_W.children == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Links objLinks = new Front_app_webhook_parser.Links(System.JSON.createParser(json));
		System.assert(objLinks != null);
		System.assert(objLinks.self == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related_V objRelated_V = new Front_app_webhook_parser.Related_V(System.JSON.createParser(json));
		System.assert(objRelated_V != null);
		System.assert(objRelated_V.conversations == null);
		System.assert(objRelated_V.owner == null);
		System.assert(objRelated_V.parent_tag == null);
		System.assert(objRelated_V.children == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related_Z objRelated_Z = new Front_app_webhook_parser.Related_Z(System.JSON.createParser(json));
		System.assert(objRelated_Z != null);
		System.assert(objRelated_Z.inboxes == null);
		System.assert(objRelated_Z.conversations == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related_Y objRelated_Y = new Front_app_webhook_parser.Related_Y(System.JSON.createParser(json));
		System.assert(objRelated_Y != null);
		System.assert(objRelated_Y.contact == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Tags objTags = new Front_app_webhook_parser.Tags(System.JSON.createParser(json));
		System.assert(objTags != null);
		System.assert(objTags.x_links == null);
		System.assert(objTags.id == null);
		System.assert(objTags.name == null);
		System.assert(objTags.highlight == null);
		System.assert(objTags.is_private == null);
		System.assert(objTags.is_visible_in_conversation_lists == null);
		System.assert(objTags.updated_at == null);
		System.assert(objTags.created_at == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_parser.Related_X objRelated_X = new Front_app_webhook_parser.Related_X(System.JSON.createParser(json));
		System.assert(objRelated_X != null);
		System.assert(objRelated_X.conversations == null);
		System.assert(objRelated_X.owner == null);
		System.assert(objRelated_X.parent_tag == null);
		System.assert(objRelated_X.children == null);
       
    }
    static testMethod void testParse2() {
		String json = '{'+
		'    \"_results\": ['+
		'        {'+
		'            \"_links\": {'+
		'                \"self\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yi1t\",'+
		'                \"related\": {'+
		'                    \"inboxes\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yi1t/inboxes\",'+
		'                    \"conversations\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yi1t/conversations\"'+
		'                }'+
		'            },'+
		'            \"id\": \"tea_5yi1t\",'+
		'            \"email\": \"justin@availrecovery.com\",'+
		'            \"username\": \"justin\",'+
		'            \"first_name\": \"Justin\",'+
		'            \"last_name\": \"Tinkle\",'+
		'            \"is_admin\": true,'+
		'            \"is_available\": true,'+
		'            \"is_blocked\": false,'+
		'            \"custom_fields\": {}'+
		'        },'+
		'        {'+
		'            \"_links\": {'+
		'                \"self\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yj35\",'+
		'                \"related\": {'+
		'                    \"inboxes\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yj35/inboxes\",'+
		'                    \"conversations\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5yj35/conversations\"'+
		'                }'+
		'            },'+
		'            \"id\": \"tea_5yj35\",'+
		'            \"email\": \"spencer@availrecovery.com\",'+
		'            \"username\": \"spencer\",'+
		'            \"first_name\": \"Spencer\",'+
		'            \"last_name\": \"Schutt\",'+
		'            \"is_admin\": false,'+
		'            \"is_available\": true,'+
		'            \"is_blocked\": false,'+
		'            \"custom_fields\": {}'+
		'        },'+
		'        {'+
		'            \"_links\": {'+
		'                \"self\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zj1d\",'+
		'                \"related\": {'+
		'                    \"inboxes\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zj1d/inboxes\",'+
		'                    \"conversations\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zj1d/conversations\"'+
		'                }'+
		'            },'+
		'            \"id\": \"tea_5zj1d\",'+
		'            \"email\": \"emely.iglesias@availrecovery.com\",'+
		'            \"username\": \"emely_iglesias\",'+
		'            \"first_name\": \"Emely\",'+
		'            \"last_name\": \"Iglesias\",'+
		'            \"is_admin\": false,'+
		'            \"is_available\": true,'+
		'            \"is_blocked\": false,'+
		'            \"custom_fields\": {}'+
		'        },'+
		'        {'+
		'            \"_links\": {'+
		'                \"self\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zjfl\",'+
		'                \"related\": {'+
		'                    \"inboxes\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zjfl/inboxes\",'+
		'                    \"conversations\": \"https://avail-recovery.api.frontapp.com/teammates/tea_5zjfl/conversations\"'+
		'                }'+
		'            },'+
		'            \"id\": \"tea_5zjfl\",'+
		'            \"email\": \"chris.celis@availrecovery.com\",'+
		'            \"username\": \"chris_celis\",'+
		'            \"first_name\": \"Chris\",'+
		'            \"last_name\": \"Celis\",'+
		'            \"is_admin\": false,'+
		'            \"is_available\": true,'+
		'            \"is_blocked\": false,'+
		'            \"custom_fields\": {}'+
		'        }'+
		'    ]'+
		'}';
		Front_app_webhook_cntrl_Map r = Front_app_webhook_cntrl_Map.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_Map.Related objRelated = new Front_app_webhook_cntrl_Map.Related(System.JSON.createParser(json));
		System.assert(objRelated != null);
		System.assert(objRelated.inboxes == null);
		System.assert(objRelated.conversations == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_Map objJSON2Apex = new Front_app_webhook_cntrl_Map(System.JSON.createParser(json));
		System.assert(objJSON2Apex != null);
		System.assert(objJSON2Apex.x_results == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_Map.Results objResults = new Front_app_webhook_cntrl_Map.Results(System.JSON.createParser(json));
		System.assert(objResults != null);
		System.assert(objResults.x_links == null);
		System.assert(objResults.id == null);
		System.assert(objResults.email == null);
		System.assert(objResults.username == null);
		System.assert(objResults.first_name == null);
		System.assert(objResults.last_name == null);
		System.assert(objResults.is_admin == null);
		System.assert(objResults.is_available == null);
		System.assert(objResults.is_blocked == null);
		System.assert(objResults.custom_fields == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_Map.Custom_fields objCustom_fields = new Front_app_webhook_cntrl_Map.Custom_fields(System.JSON.createParser(json));
		System.assert(objCustom_fields != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_Map.Links objLinks = new Front_app_webhook_cntrl_Map.Links(System.JSON.createParser(json));
		System.assert(objLinks != null);
		System.assert(objLinks.self == null);
		System.assert(objLinks.related == null);
	}
    static testMethod void testParse3() {
		String json = '{'+
		'    \"_results\": ['+
		'        {'+
		'            \"recipients\": ['+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_2s08gpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Graham Knox\",'+
		'                    \"handle\": \"gknox@itadusa.com\",'+
		'                    \"role\": \"from\"'+
		'                },'+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_23sxkpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Madeson, Eric\",'+
		'                    \"handle\": \"eric.madeson@pinebridge.com\",'+
		'                    \"role\": \"to\"'+
		'                }'+
		'            ]'+
		'        },'+
		'        {'+
		'            \"recipients\": ['+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_2s08gpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Graham Knox\",'+
		'                    \"handle\": \"gknox@itadusa.com\",'+
		'                    \"role\": \"from\"'+
		'                },'+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_23sxkpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Madeson, Eric\",'+
		'                    \"handle\": \"eric.madeson@pinebridge.com\",'+
		'                    \"role\": \"to\"'+
		'                }'+
		'            ]'+
		'        },'+
		'        {'+
		'            \"recipients\": ['+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_2s08gpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Graham Knox\",'+
		'                    \"handle\": \"gknox@itadusa.com\",'+
		'                    \"role\": \"from\"'+
		'                },'+
		'                {'+
		'                    \"_links\": {'+
		'                        \"related\": {'+
		'                            \"contact\": \"https://avail-recovery.api.frontapp.com/contacts/crd_23sxkpt\"'+
		'                        }'+
		'                    },'+
		'                    \"name\": \"Madeson, Eric\",'+
		'                    \"handle\": \"eric.madeson@pinebridge.com\",'+
		'                    \"role\": \"to\"'+
		'                }'+
		'            ]'+
		'        }'+
		'    ]'+
		'}';
		Front_app_webhook_cntrl_list r = Front_app_webhook_cntrl_list.parse(json);
		System.assert(r != null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_list.Related objRelated = new Front_app_webhook_cntrl_list.Related(System.JSON.createParser(json));
		System.assert(objRelated != null);
		System.assert(objRelated.contact == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_list objJSON2Apex = new Front_app_webhook_cntrl_list(System.JSON.createParser(json));
		System.assert(objJSON2Apex != null);
		System.assert(objJSON2Apex.x_results == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_list.Recipients objRecipients = new Front_app_webhook_cntrl_list.Recipients(System.JSON.createParser(json));
		System.assert(objRecipients != null);
		System.assert(objRecipients.x_links == null);
		System.assert(objRecipients.name == null);
		System.assert(objRecipients.handle == null);
		System.assert(objRecipients.role == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_list.Results objResults = new Front_app_webhook_cntrl_list.Results(System.JSON.createParser(json));
		System.assert(objResults != null);
		System.assert(objResults.recipients == null);

		json = '{\"TestAMissingObject\": { \"TestAMissingArray\": [ { \"TestAMissingProperty\": \"Some Value\" } ] } }';
		Front_app_webhook_cntrl_list.Links objLinks = new Front_app_webhook_cntrl_list.Links(System.JSON.createParser(json));
		System.assert(objLinks != null);
		System.assert(objLinks.related == null);
        
	}
}