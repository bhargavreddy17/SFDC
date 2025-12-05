public class asset_repair_lwc_cntrl {
    
    @AuraEnabled
    public static string get_repaired(string asset_id){
        
        asset__c astobj= [select id,name,repaired__c from asset__c where id =:asset_id];
        if(astobj.Repaired__c == false){
           astobj.Repaired__c = true;
           update astobj;
            return 'Repaired';
        }else{
            return 'Already Repaired';
        }
        
    }

}