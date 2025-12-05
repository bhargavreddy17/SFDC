/**
* Apex class:                    Purpose : 
* Controlled by:        called by:  
* **/

public class PrintBarcodesCtrl {
    public List<Asset__c> assets{get;set;}
    //public Id assetIdval {get;set;}
    public PrintBarcodesCtrl(){
        String assetIdsStr = apexpages.currentpage().getparameters().get('assetIds');
        List<String> assetIds = assetIdsStr.split(',');
        //assetIdval=assetIdsStr;
        assets = [Select Id,
                  Name,
                  Category_Config__r.Category__c, 
                  Category_Config__r.Subcategory__c,
                  Model__r.Name, 
                  Manufacturers__r.Name,
                  Serial_Number__c,
                  
                  Location__r.Name
                  From Asset__c
                  Where Id in : assetIds];
    }
    

    
}