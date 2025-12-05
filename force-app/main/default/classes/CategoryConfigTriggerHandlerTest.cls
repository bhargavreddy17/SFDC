@isTest
private class CategoryConfigTriggerHandlerTest {
    
    @testSetup static void methodName() {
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
        insert configObj;
    }
    
    @isTest static void checkForDuplicatesTest(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Cat_Subcat_Config__c oldRecord = [SELECT Id, Subcategory__c FROM Cat_Subcat_Config__c LIMIT 1];
        oldRecord.Subcategory__c = 'Desktop';
        update oldRecord;
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'CPU';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Assigned__c = true;
        configObj.IsSKUAffecting_Caddy__c = true;
        configObj.Caddy__c = true;
        configObj.IsSKUAffecting_Licenses__c = true;
        configObj.IsSKUAffecting_HandSet__c = true;
        configObj.IsSKUAffecting_Stand__c = true;
        insert configObj;
        
        configObj.Category__c = 'PC';
        
        
        CategoryConfigTriggerHandler.categoryresponce basdfsdf = new CategoryConfigTriggerHandler.categoryresponce();
        basdfsdf.status = 'Active';
        basdfsdf.msg = 'msg';
        basdfsdf.config_id = 'asdas';
        
        
        
        
    }
    
}