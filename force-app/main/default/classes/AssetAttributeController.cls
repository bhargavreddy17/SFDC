public class AssetAttributeController {
    
    @AuraEnabled
    public static Cat_Subcat_Config__c getInitData(String recordId){
        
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
                List<Cat_Subcat_Config__c> categoryList = [SELECT Id, Installed_Memory_GB__c, Stand__c,
                                                           Installed_CPU_Model__c, Installed_Storage_Capacity_GB__c,
                                                           Service_Applied__c, Service_Assigned__c,
                                                           Caddy__c, IsLicenses__c, Handset__c, IsAddOns__c,Installed_CPU_Quantity__c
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
    
}