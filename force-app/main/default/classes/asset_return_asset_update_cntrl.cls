public class asset_return_asset_update_cntrl {
    @AuraEnabled( cacheable = true )
    public static List< Asset_return_detail > fetch_asset(id asset_return_id){
        list<Asset_return_detail> return_list =new list<Asset_return_detail>();
        map<Id,Asset_return__c> map_asset_return =new map<Id,Asset_return__c>([select id, name from Asset_return__c where id =:asset_return_id]);
        for(asset__c ast: [ SELECT Id, Name, Asset_Return__c, Asset_Return_Reason__c,Asset_Return_Stage__c,Asset_Return_Date__c FROM Asset__c where Asset_Return__c =:asset_return_id]){
            Asset_return_detail ard =new Asset_return_detail();
            ard.AssetId =ast.id;
            ard.AssetName =ast.name;
            ard.Asset_return =map_asset_return.get(ast.Asset_Return__c).Name;
            ard.Asset_return_reason =ast.Asset_Return_Reason__c;
            ard.Asset_return_stage =ast.Asset_Return_Stage__c;
            ard.Asset_return_date =ast.Asset_Return_Date__c;
           return_list.add(ard);
        }
        return return_list;
    }
    @AuraEnabled( cacheable = true )
    public static string update_asset(Object data){
        List < Asset__c > accsForUpdate = ( List < Asset__c > ) JSON.deserialize(JSON.serialize( data ),List < Asset__c >.class);
        try {update accsForUpdate;
            return 'Success: Asset__c(s) updated successfully';
        }
        catch (Exception e) { return 'The following exception has occurred: ' + e.getMessage(); }
    } 
    @AuraEnabled
    public static List< Asset_return_detail > fetch_updated_asset(id asset_return_id){
        list<Asset_return_detail> return_list =new list<Asset_return_detail>();
        map<Id,Asset_return__c> map_asset_return =new map<Id,Asset_return__c>([select id, name from Asset_return__c where id =:asset_return_id]);
        for(asset__c ast: [ SELECT Id, Name, Asset_Return__c, Asset_Return_Reason__c,Asset_Return_Stage__c,Asset_Return_Date__c FROM Asset__c where Asset_Return__c =:asset_return_id]){
            Asset_return_detail ard =new Asset_return_detail();
            ard.AssetId =ast.id;
            ard.AssetName =ast.name;
            ard.Asset_return =map_asset_return.get(ast.Asset_Return__c).Name;
            ard.Asset_return_reason =ast.Asset_Return_Reason__c;
            ard.Asset_return_stage =ast.Asset_Return_Stage__c;
            ard.Asset_return_date =ast.Asset_Return_Date__c;
           return_list.add(ard);
        }
        return return_list;
    }
     public class Asset_return_detail{
        @AuraEnabled public String AssetId{get; set;}
        @AuraEnabled public String AssetName{get; set;}
        @AuraEnabled public String Asset_return{get; set;}
        @AuraEnabled public String Asset_return_reason{get; set;}
        @AuraEnabled public String Asset_return_stage{get; set;}
        @AuraEnabled public Date Asset_return_date{get; set;}
     }
    
}