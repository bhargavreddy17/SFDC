@istest
public class MINametoUpperCase_Test {
    Public testmethod static void MINametoUpperCase(){
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
        list<Master_Item__c> listofmasteritem = new list<Master_Item__c>();
        listofmasteritem.add(MasterItemObj);
        MINametoUpperCase.MINametoUpperCase();   
    }
}