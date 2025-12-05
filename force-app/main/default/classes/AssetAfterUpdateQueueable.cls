public class AssetAfterUpdateQueueable implements Queueable{
    private List<Asset__c> Assetlist;
    private List<Asset__c> newAssetList;
    private List<Asset__c> AssetsOld;
    private Map<Id, Asset__c>  AssetMapold;
    public AssetAfterUpdateQueueable(List<Asset__c> Assetlist,Map<Id, Asset__c>  AssetOldMap){
        this.Assetlist=Assetlist;
        this.newAssetList=Assetlist;
        this.AssetsOld=Assetlist;
        this.AssetMapold=AssetOldMap;
    }
    public void execute(QueueableContext context) {
        System.debug('list'+Assetlist);
        AssetTriggerController.CountAssetOnLot(Assetlist);
        AssetTriggerController.updateLotStatus(Json.serialize(Assetlist));
        AssetTriggerController.updateFMVBlankCount(Assetlist);
        AssetTriggerController.updatecountonMasterItem(Assetlist);
        AssetTriggerController.updatelabourandscrap(Assetlist);
        AssetTriggerController.assetSOTotalSoldValue(Assetlist,AssetMapold);
        AssetTriggerController.assetSOPendingPackaging(Assetlist,AssetMapold);
        AssetTriggerController.updataTapeStorageTapeMedia(Assetlist);
         AssetTriggerController.harddrive_recycledupdate(Assetlist,AssetMapold);
        AssetTriggerController.harddrive_recycled(Assetlist,AssetMapold);
         AssetTriggerController.Childstatus(Assetlist,AssetMapold);
        AssetTriggerController.ChildAssetSummary(Assetlist);
        AssetTriggerController.UpdateCPUModel(Assetlist);
       // AssetTriggerController.updateStatusRecycledOutAssets(Assetlist);
        //AssetTriggerController.handleMasterSkuItems(Assetlist); 
    }

}