public class BillingTriggerController {
    public static void CountBillingOnLotFinance(){
        
    }
/*
     public static void CountBillingOnLotFinance(List<AcctSeed__Billing__c> BillingListOld){
        system.debug('I M IN - CountAssetOnLot');
        Set<Id> BillingIds = new Set<Id>(); 
        for (AcctSeed__Billing__c Billing : BillingListOld) {
            // && Asst.Lot_Settled__c!=true added to avoid calcution of assets if lot is settled
            if (Billing.Lot_Financial__c != null) {
                BillingIds.add(Billing.Lot_Financial__c);
            } 
        }
        
        map<Id,Lot_Financial__c> lotMap= new map<Id,Lot_Financial__c>([Select id,Billing_Count__c from Lot_Financial__c where id in:BillingIds ]);
        list<Lot_Financial__c> lotlistnew = new list<Lot_Financial__c>();
        AggregateResult[]  LFBillingCount ;
        LFBillingCount = [Select  Count(Id) BillingCount
                                , Lot_Financial__c
                                
                                FROM AcctSeed__Billing__c 
                                WHERE Lot_Financial__c in:BillingIds 
                                GROUP BY Lot_Financial__c];
        
        for(AggregateResult a :LFBillingCount){
            Lot_Financial__c loObj = new Lot_Financial__c();
            loObj.Billing_Count__c = (Integer) a.get('BillingCount');
            loObj.id = (Id) a.get('Lot_Financial__c');
             lotlistnew.add(loObj);
        }
        if(lotlistnew.size()>0){
            update lotlistnew ; 
        }
        
    }
*/
}