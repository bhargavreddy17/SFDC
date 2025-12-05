public class LotAfterInsertQueueable implements Queueable{
    
    private Map<Id, Lot__c> lotNewMap; 
    Private List<Lot__c> LotLists;
    
    public LotAfterInsertQueueable(Map<Id, Lot__c>  lotNewMap, List<Lot__c> LotLists){
        this.lotNewMap=lotNewMap; 
        this.LotLists = LotLists;
    }
    
    public void execute(QueueableContext context) {
        
        LotStopDeleteCntrl.UpdateLot2OppQuoteCalc(lotNewMap);
       // LotStopDeleteCntrl.createLotFinancialinsert(LotLists);
        LotStopDeleteCntrl.updateQoutes(LotLists);
        LotStopDeleteCntrl.LotNumberExternal(LotLists);
      //  LotStopDeleteCntrl.UpdateLotNumberInOppInsert(LotLists);
      //  LotStopDeleteCntrl.CreateDataDestruction(lotNewMap,lotOldMap);
       // LotStopDeleteCntrl.FreightLotService(LotLists);
        
    }
}