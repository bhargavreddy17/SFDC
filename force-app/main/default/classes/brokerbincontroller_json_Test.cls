@IsTest
public class brokerbincontroller_json_Test {
	
	static testMethod void testParse() {
		String json = '{\"code\":\"201\",\"message\":\"Part Created\",\"request\":{\"guid\":\"VmtaYVUxTnJNWEpOVkZwaFRUSnpPUT09\",\"partsno\":\"IBM LAPTOP\",\"mfg\":\"IBM\",\"cond\":\"USED\",\"qty\":76,\"price\":\"CALL\",\"description\":\"IBM LAPTOP\",\"status\":\"In-Stock\",\"clei\":\"\"}}';
		Brokerbincontroller_json obj = brokerbincontroller_json.parse(json);
		System.assert(obj != null);
	}
}