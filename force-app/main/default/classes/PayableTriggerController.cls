public class PayableTriggerController {
    public static void CountPayableOnLotFinance(){
        
    }
   /* 
    public static void CountPayableOnLotFinance(List<AcctSeed__Account_Payable__c> PayableListOld){
        system.debug('I M IN - CountAssetOnLot');
        Set<Id> PayableIds = new Set<Id>(); 
        for (AcctSeed__Account_Payable__c Payable : PayableListOld) {
            // && Asst.Lot_Settled__c!=true added to avoid calcution of assets if lot is settled
            if (Payable.Lot_Financial__c != null) {
                PayableIds.add(Payable.Lot_Financial__c);
            } 
        }
        
        map<Id,Lot_Financial__c> lotMap= new map<Id,Lot_Financial__c>([Select id,Payable_Count__c from Lot_Financial__c where id in:PayableIds ]);
        list<Lot_Financial__c> lotlistnew = new list<Lot_Financial__c>();
        AggregateResult[]  LFpayableCount ;
        LFpayableCount = [Select  Count(Id) PayableCount
                                , Lot_Financial__c
                                
                                FROM AcctSeed__Account_Payable__c 
                                WHERE Lot_Financial__c in:PayableIds 
                                GROUP BY Lot_Financial__c];
        
        for(AggregateResult a :LFpayableCount){
            Lot_Financial__c loObj = new Lot_Financial__c();
            loObj.Payable_Count__c = (Integer) a.get('PayableCount');
            loObj.id = (Id) a.get('Lot_Financial__c');
             lotlistnew.add(loObj);
        }
        if(lotlistnew.size()>0){
            update lotlistnew ; 
        }
        
    } */
}