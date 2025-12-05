public class delete_all_lot_cod {
    @AuraEnabled
    public static void delete_cod(id lotid){
        list<Third_Party_COD__c> lot_cod =[select id from Third_Party_COD__c where Lot_No__c =:lotid];
        delete lot_cod;
    }
}