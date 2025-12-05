public class AssetAfterInsertQueueable implements Queueable{
    private List<Asset__c> Assetlist;
    public AssetAfterInsertQueueable(List<Asset__c> Assetlist){
        this.Assetlist=Assetlist;       
    }
    public void execute(QueueableContext context) {
       // AssetTriggerController.harddrive_recycled(Assetlist,AssetMapold);
        AssetTriggerController.CountAssetOnLot(Assetlist);
        AssetTriggerController.updateLotStatus(Json.serialize(Assetlist));
        //MasterItemSkuHandler.handleMasterSku(Assetlist);
        AssetTriggerController.updateFMVBlankCount(Assetlist);
        AssetTriggerController.updataTapeStorageTapeMedia(Assetlist);
        AssetTriggerController.updatecountonMasterItem(Assetlist);        
        AssetTriggerController.updateSerialNumberById(Assetlist);
        AssetTriggerController.updatelabourandscrap(Assetlist);
        AssetTriggerController.harddrive_resaleInsert(Assetlist);
        AssetTriggerController.harddrive_recycledInsert(Assetlist);
        
    }
}