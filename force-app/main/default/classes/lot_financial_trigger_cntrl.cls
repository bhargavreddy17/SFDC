public class lot_financial_trigger_cntrl {
    
    public static void update_lot_financial_amount(list<Lot_Financial__c> list_of_lot_financial,map<id,Lot_Financial__c> oldmap_of_lot_financial){
        
        for(Lot_Financial__c lot_fin:list_of_lot_financial){
            if(lot_fin.Total_Amount__c != oldmap_of_lot_financial.get(lot_fin.Id).Total_Amount__c 
               && lot_fin.Total_Amount__c != 0 ){ // && oldmap_of_lot_financial.get(lot_fin.Id).Total_Amount__c == 0
                lot_fin.Amount__c = lot_fin.Total_Amount__c;    
            }
        }
    }
}