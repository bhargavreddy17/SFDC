@IsTest
public class Razor_to_SFDC_Masteritem_test {

    static testMethod void test_masteritem_parse(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Assigned__c = true;
        configObj.IsSKUAffecting_Caddy__c = false;
        configObj.IsSKUAffecting_Licenses__c = true;
        configObj.IsSKUAffecting_HandSet__c = true;
        configObj.IsSKUAffecting_Stand__c = true;
        configObj.Name = 'PC - Laptop';
        insert configObj;
        system.debug('configObj '+configObj);
        Cat_Subcat_Config__c configObj1 = [Select id,name from Cat_Subcat_Config__c where id =:configObj.Id];
        system.debug('configObj1 '+configObj1);
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        
        Master_Item__c masterItem = new Master_Item__c();
        masterItem.Part_Number_Manufacturer__c = 'Test21';
        masterItem.Category__c = 'PC';
        masterItem.Sub_Category__c = 'Laptop';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Category_Config__c = configObj.Id;
        insert masterItem;
       
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'POST');
         req.requestUri = '/services/apexrest/Razor2SFDCMasteritem/';
        String postData =  '{"Master_Item\":[{'+
		'   \"Category_config\":\"PC - Laptop\",'+
		'   \"Item_Number\":\"IMAC 12,1\",'+
		'   \"Manufacturer\":\"DELL\",'+
		'   \"Default_Disposition\":\"Testing And Data Destruction\",'+
		'   \"razor_id\":\"012345\"'+
            '},{'+
		'   \"Category_config\":\"PC - Laptop\",'+
		'   \"Item_Number\":\"IMAC 12\",'+
		'   \"Manufacturer\":\"Dell\",'+
		'   \"Default_Disposition\":\"Testing And Data Destruction\",'+
		'   \"razor_id\":\"012346\"'+
            '},{'+
		'   \"Category_config\":\"PC - Laptop\",'+
		'   \"Item_Number\":\"Test21\",'+
		'   \"Manufacturer\":\"DELL\",'+
		'   \"Default_Disposition\":\"Testing And Data Destruction\",'+
		'   \"razor_id\":\"012345\"'+
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         Razor_to_SFDC_Masteritem.doPost();
         Test.stopTest();
    }
    static testMethod void test_masteritem_get(){
      Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator()); 
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Assigned__c = true;
        configObj.IsSKUAffecting_Caddy__c = false;
        configObj.IsSKUAffecting_Licenses__c = true;
        configObj.IsSKUAffecting_HandSet__c = true;
        configObj.IsSKUAffecting_Stand__c = true;
        configObj.Name = 'PC - Laptop';
        insert configObj;
        system.debug('configObj '+configObj);
        Cat_Subcat_Config__c configObj1 = [Select id,name from Cat_Subcat_Config__c where id =:configObj.Id];
        system.debug('configObj1 '+configObj1);
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        
        Master_Item__c masterItem = new Master_Item__c();
        masterItem.Part_Number_Manufacturer__c = 'Test31';
        masterItem.Category__c = 'PC';
        masterItem.Sub_Category__c = 'Laptop';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Category_Config__c = configObj.Id;
        masterItem.MasterItem_to_Razor_not_Restricted__c =true;
        insert masterItem;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

         req.addHeader('httpMethod', 'GET');
         req.requestUri = '/services/apexrest/Razor2SFDCMasteritem/2022-06-1T08:48:17.000+0000';
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         Razor_to_SFDC_Masteritem.getItem();
         Test.stopTest();
    }
}