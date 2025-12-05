public class Asset_count_based_on_stages_cntrl {
    @AuraEnabled 
    public static list<lot__c> get_lot_detail(id LotID){
        
        list<lot__c> lot_list = [Select id,name,Count_Of_Sold_Assets__c,Count_Of_Recycled_Out_Assets__c from Lot__c where id=:LotID];
        return lot_list;
        
    }
}