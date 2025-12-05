@istest	
public class MasterItemTrigger_Test {
@istest
    public static void mastertest(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
         Test.startTest();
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
        masterItem.Part_Number_Manufacturer__c = 'Test13';
        masterItem.Category__c = 'PC';
        masterItem.Sub_Category__c = 'Laptop';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Category_Config__c = configObj.Id;
        insert masterItem;
        
         masterItem.Part_Number_Manufacturer__c = 'Test14';
         RecursiveTriggerHandler.isFirstTime = true;
            update  masterItem;  
       // MasterItemTriggerCntrl.MasterItemUppercase(masterItem);
       MasterItemTriggerCntrl.test();
         MasterItemTriggerCntrl.test1();
         Test.stopTest();
    }
@istest    
    public static void method2(){
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'CPU';
        configObj.Name='Component - CPU';
        configObj.IsCPU_Model__c = true;
        configObj.Bulk_Add__c = true;
     
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
         CPU_Model__c cpu_model_obj = new CPU_Model__c();
         cpu_model_obj.Name = 'i5';
         insert cpu_model_obj;
        
        
         Master_Item__c masterItem = new Master_Item__c();
         masterItem.Category_Config__c =configObj.Id;
         masterItem.CPU_Modellookup__c = cpu_model_obj.id;
         masterItem.Part_Number_Manufacturer__c = 'Test1';
         masterItem.Default_Disposition__c ='Testing And Data Destruction';
         masterItem.Manufacturers__c = mnf.id;  
        insert masterItem;
           
    }
@istest   
    public static void method3(){
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.Name='Component - Hard Drive';
        configObj.Data_Destruction_Required__c= true;
        configObj.IsHard_Drive_Speed__c = true;
        configObj.IsHard_Drive_Type__c = true;
        configObj.IsHard_Drive_Capacity__c = true;
        configObj.IsHard_Drive_Size__c = true;
        configObj.Caddy__c = true;
        configObj.IsSKUAffecting_Caddy__c = true;
        configObj.Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
     
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
        
         Master_Item__c masterItem = new Master_Item__c();
         masterItem.Category_Config__c =configObj.Id;
         masterItem.Hard_Drive_Capacity_GB__c = 1;
         masterItem.Hard_Drive_Speed__c = '256';
         masterItem.Hard_Drive_Typee__c = 'Flash';
         masterItem.Part_Number_Manufacturer__c = 'Test16';
         masterItem.Default_Disposition__c ='Testing And Data Destruction';
         masterItem.Manufacturers__c = mnf.id;  
        insert masterItem;
           
    }
    
 @istest   
  public static void method4(){
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
      	configObj.Name='Component - Memory';
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Memory';
        configObj.Bulk_Add__c = true;
        configObj.IsMemory_Capacity__c = true;
        configObj.IsMemory_Speed__c = true;
        configObj.IsMemory_Type__c = true;
     
        insert configObj;
        
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
        
         Master_Item__c masterItem = new Master_Item__c();
         masterItem.Category_Config__c =configObj.Id;
      	 masterItem.Memory_Speed__c= '210';
         masterItem.Memory_Capacity_GB__c=10;
         masterItem.Memory_Type__c='DDR2';
         masterItem.Part_Number_Manufacturer__c = 'Test17';
         masterItem.Default_Disposition__c ='Testing And Data Destruction';
         masterItem.Manufacturers__c = mnf.id;  
        insert masterItem;
}
}