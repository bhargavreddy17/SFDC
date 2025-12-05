trigger CountAssetsonLot on Asset__c (before insert, after insert, before update, after update, before delete, after delete) {
   /* 
    if (Trigger.isbefore) {  
        if (Trigger.isdelete) {
            AssetTriggerController.AvoiddeletionofLot(Trigger.old);
        }
        if(Trigger.isInsert){
            
            // AssetTriggerController.CheckMasteritemSKU(Trigger.New);
            AssetTriggerController.GenerateSKUAsset(Trigger.New);
        }
        if(Trigger.isupdate){
            //  AssetTriggerController.CheckMasteritemSKU(Trigger.New);
            AssetTriggerController.GenerateSKUAsset(Trigger.New);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            AssetTriggerController.CountAssetOnLot(Trigger.new);
         //   AssetTriggerController.CheckAsset(Trigger.new);
            AssetTriggerController.updateLotStatus(trigger.new);
            // AssetTriggerController.GenerateSKUField(Trigger.New);
            MasterItemSkuHandler.handleMasterSku(trigger.new);
        }
        if (Trigger.isUpdate) {
            // Below Method update old values for asset but not New 
            AssetTriggerController.CountAssetOnLot(Trigger.New);
            AssetTriggerController.updateLotStatus(trigger.new);
            if(RecursiveTriggerHandler.isFirstTime){
                RecursiveTriggerHandler.isFirstTime = false;
                AssetTriggerController.handleMasterSkuItems(Trigger.New);
            }
            
        }
        if (Trigger.isDelete) {
            AssetTriggerController.CountAssetOnLot(Trigger.old);  
        }
        
    }
*/
}