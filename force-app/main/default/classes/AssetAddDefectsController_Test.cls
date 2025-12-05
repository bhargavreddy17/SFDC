// COvered by EMP1100
@isTest
public class AssetAddDefectsController_Test {
    @istest static void getInitDataTest(){
        ID recordid;
        
        Asset__C Ass = testdatafactory.CreateAsset(true) ;
       
        cat_Subcat_Config__c cat = new cat_Subcat_Config__c();
        cat.Category__c = 'PC';
        Cat.Subcategory__c = 'DDR';
        insert cat;
        Category_Defects__c  cdd = new Category_Defects__c ();
        cdd.Category_Config__c = cat.id;
        cdd.Name = 'ere';
        insert cdd;
        
        AssetAddDefectsController.updateAssetRecord(ass);
        AssetAddDefectsController.getInitData(recordid);
        AssetAddDefectsController.getCategoryDefectOptions(cat.id);
    }

}