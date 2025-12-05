@isTest
public class ReletedListformasterItemCntrlTest {
    
     
    @isTest 
    static void FindCatSubobjTest(){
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
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
        Master_Item__c masterItem = new Master_Item__c();
        masterItem.Part_Number_Manufacturer__c = 'Test1';
        masterItem.Category__c = 'PC';
        masterItem.Sub_Category__c = 'Laptop';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Category_Config__c = configObj.Id;
        insert masterItem;
        
        ReletedListformasterItemCntrl.FindCatSubobj(masterItem.Id);
    }
    
}