@isTest
public class MasterItemButtonCntrl_Test {
    @istest static void Method1(){ 
        string category = 'PC';
        string subcategory = 'Desktop';
        Master_Item__c MasterItem;
        Test.startTest();
        MasterItemButtonCntrl.getInitData();
        MasterItemButtonCntrl.getIndustry();
        MasterItemButtonCntrl.getHarddriveType();
        //  MasterItemButtonCntrl.CheckCatAndSubCatConfg(category,subcategory);
        MasterItemButtonCntrl.getDependentPicklist('Master_Item__c',category,subcategory);
        MasterItemButtonCntrl.decimalToBinary(5);
        MasterItemButtonCntrl.base64ToBits('abc');
        Test.stopTest();
    }
    @istest static void Method2(){
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsSKUAffecting_Service_Applied__c = true;
        configObj.IsSKUAffecting_Service_Assigned__c = true;
       // configObj.IsSKUAffecting_Caddy__c = ;
        configObj.IsSKUAffecting_Licenses__c = true;
        configObj.IsSKUAffecting_HandSet__c = true;
        configObj.IsSKUAffecting_Stand__c = true;
        insert configObj;
        CPU_Model__c cm= new CPU_Model__c();
        cm.name='i5';
        insert cm;
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='HP'; 
        insert mnf;
        
        Master_Item__c masterItem = new Master_Item__c();
        masterItem.Name = 'Test1';
        masterItem.Category_Config__c = configObj.Id;
        masterItem.CPU_Modellookup__c = cm.Id;
        masterItem.Category__c = 'PC';
        masterItem.Sub_Category__c = 'Laptop';
        masterItem.Default_Disposition__c='Recycle';
        masterItem.Part_Number_Manufacturer__c='Test1';
        masterItem.Manufacturers__c = mnf.id;
        masterItem.Screen_Size__c = '21';
        insert masterItem;
        Test.startTest();
       // MasterItemButtonCntrl.saveMasterItem(masterItem, configObj,cm.id);
        MasterItemButtonCntrl.CheckCatAndSubCatConfg('Laptop', 'PC');
        MasterItemButtonCntrl.CheckCatAndSubCatConfgformI(configObj.Id);
        MasterItemButtonCntrl.searchRecord('Cat_Subcat_Config__c', 'Subcategory__c',new List<String>{'Category__c'}, 'PC', 5, '');
        Test.stopTest();
    }
}