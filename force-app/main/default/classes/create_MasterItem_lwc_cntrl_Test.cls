@isTest
public class create_MasterItem_lwc_cntrl_Test {
    @isTest
    public static void testmethod1(){
        
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
      
        create_MasterItem_lwc_Controller.CheckCatAndSubCatConfgformI(catConfigObj.id);
    }

}