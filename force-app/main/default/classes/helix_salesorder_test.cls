/*
*********************************************************
Apex Class Name    : helix_salesorder_test
Created Date       : May 20, 2020
@description       : This class used for Test class of helix_salesorder
@author            : Adam Gonzalez

Version   Date         Author                               Modification
V1.0   20-05-2020  	Adam Gonzalez		                    Initial Version
*********************************************************
*/
@IsTest
public class helix_salesorder_test {
 @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName3 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName,
                           isactive=true);
        User u3 = new User(Alias = 'standt', Email='standarduser1@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing1', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName1,
                           isactive=true);
        User u4 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing3', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
       
     }
    static testMethod void testParse() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accObj = new Account();
        accObj.Name = 'Test Account securaze';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;     
        insert accObj;
       Location__c locObj = new Location__c();
        locObj.Name = 'Location Securaze';
        locObj.Type__c='Warehouse'; 
        locObj.Default_Shipping__c=true;
        insert locObj;
       Contact conObj = new Contact();
        conObj.LastName = 'LastName Securaze';
        conObj.AccountId = accObj.id;
        insert conObj;
       Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Account Address Securaze';
        accadd.Account__c = accObj.id;
        accadd.Type__c = 'Pickup'; //'Pickup', 'Shipping', 'Billing'
        insert accadd;
       Profile p = [select Id from profile where Name = 'System Administrator'];  
       User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];
         RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: 'In-house'];
        Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            lotObj.Account__c = accObj.Id;
            lotObj.Contact__c = conObj.Id;            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.isSettled__c = true;            
            lotObj.Pickup_Address__c = accadd.id;
            lotObj.Quantity__c = 2; 
            lotObj.Ship_Address__c = locObj.Id;
  			insert lotObj;
       Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;   
        insert configObj;
       Manufacturer__c mnf = new Manufacturer__c();
    	mnf.Name='Dell'; 
        insert mnf;
        
        
       Master_Item__c mas = new Master_Item__c();
        mas.Name = 'TestSecuraze';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        insert mas;
       Location__c lcitem = new Location__c();
        lcitem.Name= 'Testsecuraze';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
                                            
       Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.id;
        ass.Lot_No__c = lotObj.id;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = '375CQC2';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id; 
        insert ass;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.addHeader('httpMethod', 'POST');
        req.requestUri = '/services/apexrest/SalesOrderHelix/';
        String postData =  '{"Sales_Order\":[{'+
		'   \"SF_Account\":"'+accObj.Id+'",'+
		'   \"Invoice\":"'+ass.Id+'",'+
		'   \"Serial_number\":"'+ass.Id+'",'+
        '   \"Asset_id\":"'+ass.Id+'",'+
  		'   \"Price\":100,'+
            '   \"Tax\":556'+
            '}]}';
         req.requestBody = Blob.valueof(postData);
         RestContext.request = req; 
         RestContext.response= res;
         Test.startTest();
         helix_salesorder.doPost();
         Test.stopTest();        
    }
}