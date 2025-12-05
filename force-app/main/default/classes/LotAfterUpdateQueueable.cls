public class LotAfterUpdateQueueable implements Queueable{

	private Map<Id, Lot__c> lotNewMap;
    private Map<Id, Lot__c> lotOldMap;  
    Private List<Lot__c> LotLists;
    Private List<Lot__c> LotListsOld;
    
    public LotAfterUpdateQueueable(Map<Id, Lot__c>  lotNewMap, List<Lot__c> LotLists, List<Lot__c> LotListsOld, Map<Id, Lot__c>  lotOldMap){
        this.lotNewMap=lotNewMap;   
        this.LotLists = LotLists;
        this.lotOldMap = lotOldMap;
        this.LotListsOld = LotListsOld;
    }
    
    public void execute(QueueableContext context) {
        
        LotStopDeleteCntrl.AddLotPackageRecordsAfterinsert(LotLists, LotListsOld);
        LotStopDeleteCntrl.UpdateLot2OppQuoteCalc(lotNewMap);
        LotStopDeleteCntrl.updateQoutes(LotLists);
        LotStopDeleteCntrl.updateCalculateShare(LotLists,lotOldMap);
        LotStopDeleteCntrl.revertBackStatus(LotLists,lotOldMap);
     //   LotStopDeleteCntrl.UpdateLotNumberInOpp(lotNewMap, lotOldMap);
        LotStopDeleteCntrl.createLotFinancial(LotLists,lotOldMap);
        LotStopDeleteCntrl.CreateDataDestruction(lotNewMap,lotOldMap);
       // LotStopDeleteCntrl.FreightLotService(LotLists);
       LotStopDeleteCntrl.lot_ser_Category_fee(LotLists,lotOldMap);
        LotStopDeleteCntrl.createlotfinancialsplit(LotLists,lotOldMap);
     //   LotStopDeleteCntrl.SumReveneueAndGP(LotLists,lotOldMap);
        
       // lot_complete_mail.sendmail(LotLists,lotOldMap);
    }
}