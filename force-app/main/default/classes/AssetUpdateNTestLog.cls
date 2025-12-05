public class AssetUpdateNTestLog {
 
    /*
    @AuraEnabled
    public static Cat_Subcat_Config__c getInitDataxxxx(String recordId){
        
        try{
            String configId;
            
            List<Asset__c> assetObj = [SELECT Model__r.Category_Config__c
                                       FROM Asset__c
                                       WHERE Id =: recordId
                                       AND Model__c != null
                                       AND Model__r.Category_Config__c != null
                                       LIMIT 1];
            
            if(! assetObj.isEmpty()){
                configId = assetObj[0].Model__r.Category_Config__c;
            }
            
            if(! String.isEmpty(configId)){
                List<Cat_Subcat_Config__c> categoryList = [SELECT Id, Category__c,Subcategory__c, Installed_Memory_GB__c, Stand__c,
                                                           Installed_CPU_Model__c, Installed_Storage_Capacity_GB__c,
                                                           Service_Applied__c, Service_Assigned__c,
                                                           Caddy__c, IsLicenses__c, Handset__c, IsAddOns__c
                                                           FROM Cat_Subcat_Config__c
                                                           WHERE Id =: configId
                                                           LIMIT 1];
                if(! categoryList.isEmpty()){
                    return categoryList[0];
                }
            }
            
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage());
        }
        return null;
    } 
    */
       @AuraEnabled
    public static InitDataWrapper getInitData(String recordId){
        InitDataWrapper wrapperObj = new InitDataWrapper();
        try{
            String configId;
            List<Cat_Subcat_Config__c> categoryList = new List<Cat_Subcat_Config__c>();
            List<Asset__c> assetObj = [SELECT Id, Model__c, Model__r.Category_Config__c,
                                       Defects__c,From_Securaze__c
                                       FROM Asset__c
                                       WHERE Id =: recordId
                                       AND Model__c != null
                                       AND Model__r.Category_Config__c != null
                                       LIMIT 1];
            if(! assetObj.isEmpty()){
                configId = assetObj[0].Model__r.Category_Config__c;
                System.debug(configId);
            }
            
             if(! String.isEmpty(configId)){
                 categoryList = [SELECT Id,Name, Category__c,Subcategory__c, Installed_Memory_GB__c, Stand__c,
                                                           Installed_CPU_Model__c, Installed_Storage_Capacity_GB__c,
                                                           Service_Applied__c, Service_Assigned__c,
                                                           Caddy__c, IsLicenses__c, Handset__c, IsAddOns__c,Installed_CPU_Quantity__c
                                                           FROM Cat_Subcat_Config__c
                                                           WHERE Id =: configId
                                                           LIMIT 1];                
            }
            
           
            
            
            if(! assetObj.isEmpty()){
                wrapperObj.assetObj = assetObj[0];
                
                 if(! categoryList.isEmpty()){
                    wrapperObj.CatConfig_Obj = categoryList[0];
             	}
               
                wrapperObj.defectOptions = getCategoryDefectOptions(assetObj[0].Model__r.Category_Config__c);
                
            }
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return wrapperObj;
    }
    
    public static List<PickListWrapper> getCategoryDefectOptions(String categoryId){
        List<PickListWrapper> options = new List<PickListWrapper>();
        
        List<Category_Defects__c> defectList = [SELECT Id, Name 
                                                FROM Category_Defects__c
                                                WHERE Category_Config__c =: categoryId
                                                Limit 1000];
        system.debug('defectList '+defectList);
        system.debug('categoryId' +categoryId);
        defectList.sort();
        system.debug('defectList after'+defectList);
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
        @AuraEnabled public Cat_Subcat_Config__c CatConfig_Obj {get; set;}
        @AuraEnabled public List<PicklistWrapper> defectOptions {get; set;}
    }

     public class PicklistWrapper{
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
}