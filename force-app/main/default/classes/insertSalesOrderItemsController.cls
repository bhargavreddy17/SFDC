public class insertSalesOrderItemsController {
    @AuraEnabled
    Public static List<Asset__c> getAssetList(){
        //get all Asset list
        List<Asset__c> assetList = [SELECT Id, Lot_No__c,Name,Serial_Number__c  FROM Asset__c];
        return assetList;
    }
}