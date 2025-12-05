@isTest
public class TeladvanceDD2SFDCJson_test {
	static testMethod void testParse() {
		String json = '{'+
		'   \"SFAssetID\": \"\",'+
		'   \"SerialNumber\": \"11223344\",'+
		'   \"Memory\": \"\",'+
		'   \"CPU\": \"\",'+
		'   \"Storage\": \"\",'+
		'   \"Defects\": \"\",'+
		'   \"LocationName\":\"\",'+
		'   \"LabelComment1\": \"\",'+
		'   \"LabelComment2\": \"\",'+
		'   \"LabelComment3\": \"\",'+
		'   \"LabelComment4\": \"\",'+
		''+
		'   \"DiskDrives\": ['+
		'     '+
		'      {'+
		'        \"SerialNumber\": \"S1D4NYAG300238\",'+
		'        \"WipeStatus\": \"\",'+
		'        \"WipeMethod\": \"securaze_ssd_performance\",'+
		'        \"WipeFinished\": \"2021-10-08T02:34:40.000Z\",'+
		'        \"DataWipeEmployee\": \"ApriAvail\",'+
		'        \"DataWipeEmployeeEmail\": \"april@availrecovery.com\"'+
		'}'+
		''+
		']'+
		'}';
		TeladvanceDD2SFDCJson obj = TeladvanceDD2SFDCJson.parse(json);
		System.assert(obj != null);
	}
}