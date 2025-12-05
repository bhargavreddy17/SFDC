public class AssetNextStepController {
    
    @AuraEnabled
    public static InitDataWrapper initializeScreen(String recordId){
        InitDataWrapper wrapperObj = new InitDataWrapper();
        wrapperObj.hasDestructionItem = false;
        try{
            
            List<Asset__c> assetList = [SELECT Id, Asset_Stage__c, R2_Status__c,
                                        Condition__c, Model__r.Data_Destruction__c
                                        FROM Asset__c
                                        WHERE Id =: recordId
                                        AND Model__c != null
                                        LIMIT 1];
            
            List<Asset_Data_Destruction__c> assetDestructionList = [SELECT Id
                                                                    FROM Asset_Data_Destruction__c
                                                                    WHERE Asset__c =: recordId];
            
            if(! assetList.isEmpty()){
                wrapperObj.assetObj = assetList[0];
            }
            if(! assetDestructionList.isEmpty()){
                wrapperObj.hasDestructionItem = true;
            }
            wrapperObj.assetStageOptions = getPicklistValues('Asset__c', 'Asset_Stage__c');
            wrapperObj.assetR2StatusOptions = getPicklistValues('Asset__c', 'R2_Status__c');
            wrapperObj.assetDestructiveOptions = getPicklistValues('Asset__c', 'Destruction_Override__c');
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return wrapperObj;
    }
    
    @AuraEnabled
    public static Asset__c getAssetInfo(String recordId){
        List<Asset__c> assetList = [SELECT Id, Serial_Number__c
                                   FROM Asset__c
                                   WHERE Id =: recordId
                                   LIMIT 1];
        return (! assetList.isEmpty())? assetList[0] : null;
    }
    
    @AuraEnabled
    public static Map<String, String> updateAssetDetails(Asset__c assetObj){
        Map<String, String> response = new Map<String, String>();
        try{
            upsert assetObj;
            response.put('success', 'Records Saved');
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            response.put('error', ex.getMessage());
        }
        return response;
    }
    
    //get picklist options
    public static List<PickListWrapper> getPicklistValues(String objectApiName, String fieldName) {
        List<PickListWrapper> pickListWrapperList = new List<PickListWrapper>();
        try {
            Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectApiName); //From the Object Api name retrieving the SObject
            Sobject objectName = targetType.newSObject();
            Schema.sObjectType sObjectType = objectName.getSObjectType(); //grab the sobject that was passed
            Schema.DescribeSObjectResult sObjectDescribe = sObjectType.getDescribe(); //describe the sobject
            Map<String, Schema.SObjectField> fieldMap = sObjectDescribe.fields.getMap(); //get a map of fields for the passed sobject
            List<Schema.PicklistEntry> pickListValues = fieldMap.get(fieldName).getDescribe().getPickListValues(); //grab the list of picklist values for the passed field on the sobject
            for (Schema.PicklistEntry pl :pickListValues) {
                //for all values in the picklist list
                if(pl.isActive()) {
                    PickListWrapper pickListdetailobj = new PickListWrapper();
                    pickListdetailobj.label = pl.getLabel();
                    pickListdetailobj.value = pl.getValue();
                    pickListWrapperList.add(pickListdetailobj); //add the value  to our final list
                }
            }
        } catch(Exception ex) {
            System.debug('Exception msg :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber() + ' cause :: ' + ex.getCause());
        }
        return pickListWrapperList;
    }
    
    public class InitDataWrapper{
        @AuraEnabled public Asset__c assetObj{get; set;}
        @AuraEnabled public Boolean hasDestructionItem{get; set;}
        @AuraEnabled public List<PickListWrapper> assetStageOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetR2StatusOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetDestructiveOptions{get; set;}
    }
    
    public class PicklistWrapper{
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
    
}