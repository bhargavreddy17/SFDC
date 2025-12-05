public class Asset_Return_Lwc_cntrl {
    @AuraEnabled 
    Public Static list<Asset__c> Asset_To_Lwc(Id searchId,String Idtype){
        system.debug('Searchid --'+searchId);
        system.debug('Idtype --'+Idtype);
        if(Idtype=='Asset'){
            system.debug('Searchid 7--'+searchId);
        	system.debug('Idtype 8--'+Idtype);
            list<Asset__c> assets=[Select Id,SKU__c,Sold_Price__c,Sales_Order_Number__c,
                                   Serial_Number__c,Asset_stage__c from Asset__c where id=:searchId 
                                   and Asset_Return__c =null ];
            return assets;
        }else{
            system.debug('Searchid 13--'+searchId);
        	system.debug('Idtype 14--'+Idtype);
            list<Asset__c> assetsales=[Select Id,SKU__c,Sold_Price__c,Sales_Order_Number__c,
                                       Serial_Number__c from Asset__c where Sales_Order_Number__c=:searchId 
                                       and Asset_Return__c =null and Asset_stage__c='Sold'];
            return assetsales;
        }
        
    }
    @AuraEnabled 
    Public Static list<Asset__c> Update_assetes(Id Asset_Return,List<Id> asset_Ids,Id searchId,String Idtype){
        system.debug('asset_Ids'+asset_Ids);
        List<Asset__c> asset_list = New List<Asset__c>();
        for(Id ast:asset_Ids){
            Asset__c Ast_obj = New Asset__c();
            Ast_obj.id=ast;
            Ast_obj.Asset_Return__c=Asset_Return;
            Ast_obj.Asset_Return_Reason__c='Unknown';
            Ast_obj.Asset_Return_Stage__c='Testing And Data Destruction';
            Ast_obj.Asset_Stage__c ='Testing And Data Destruction';
            Ast_obj.Asset_Return_Date__c=Date.today();
            asset_list.add(Ast_obj);
        }
        update asset_list;
        if(Idtype=='Asset'){
            system.debug('Searchid 7--'+searchId);
        	system.debug('Idtype 8--'+Idtype);
            list<Asset__c> assets=[Select Id,SKU__c,Sold_Price__c,Sales_Order_Number__c,
                                   Serial_Number__c from Asset__c where id=:searchId 
                                   ];
            return assets;
        }else{
            system.debug('Searchid 13--'+searchId);
        	system.debug('Idtype 14--'+Idtype);
            list<Asset__c> assetsales=[Select Id,SKU__c,Sold_Price__c,Sales_Order_Number__c,
                                       Serial_Number__c from Asset__c where Sales_Order_Number__c=:searchId 
                                       and Asset_Return__c =null];
            return assetsales;
        }
        
    }
}