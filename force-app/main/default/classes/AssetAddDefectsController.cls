public class AssetAddDefectsController {
  
   @AuraEnabled
    public static InitDataWrapper getInitData(String recordId){
        InitDataWrapper wrapperObj = new InitDataWrapper();
        try{
            List<Asset__c> assetObj = [SELECT Id, Model__c, Model__r.Category_Config__c,
                                       Defects__c
                                       FROM Asset__c
                                       WHERE Id =: recordId
                                       AND Model__c != null
                                       AND Model__r.Category_Config__c != null
                                       LIMIT 1];
            if(! assetObj.isEmpty()){
                wrapperObj.assetObj = assetObj[0];
                wrapperObj.defectOptions = getCategoryDefectOptions(assetObj[0].Model__r.Category_Config__c);
            }
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return wrapperObj;
    }

	@AuraEnabled    
    public static String updateAssetRecord(Asset__c assetObj){
        try{
            update assetObj;
            return 'success';
        } catch(Exception ex){
            System.debug('exception ' + ex.getMessage());
            return ex.getMessage();
        }
    }
    
    public static List<PickListWrapper> getCategoryDefectOptions(String categoryId){
        List<PickListWrapper> options = new List<PickListWrapper>();
        
        List<Category_Defects__c> defectList = [SELECT Id, Name 
                                                FROM Category_Defects__c
                                                WHERE Category_Config__c =: categoryId
                                                LIMIT 1000];
        for(Category_Defects__c defect : defectList){
            PickListWrapper wrapperObj = new PickListWrapper();
            wrapperObj.value = defect.Name;
            wrapperObj.label = defect.Name;
            options.add(wrapperObj);
        }
        
        return options;
    }
    
    public class InitDataWrapper{
        @AuraEnabled public Asset__c assetObj {get; set;}
        @AuraEnabled public List<PicklistWrapper> defectOptions {get; set;}
    }
    
    public class PicklistWrapper{
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
    
}