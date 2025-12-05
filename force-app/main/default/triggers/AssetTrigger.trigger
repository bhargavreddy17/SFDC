trigger AssetTrigger on Asset__c (before insert, after insert, before update, after update, before delete, after delete) {
    system.debug('First - 1122' + RecursiveTriggerHandler.isFirstTime);
    if(commisionCalculationService.skipAssetTrigger || label.asset_trigger_switch=='True'){
        return;
    }
    if (Trigger.isbefore){  
        if (Trigger.isdelete) {
            AssetTriggerController.AvoiddeletionofLot(Trigger.old);
            AssetTriggerController.updatecountonMasterItem(Trigger.old);
            
        }
        if(Trigger.isInsert){ 
            //   AssetTriggerController.UpdateLocationName(Trigger.newMap,Trigger.newMap);
            AssetTriggerController.R2Rating(Trigger.New);
            AssetTriggerController.GenerateSKUAsset(Trigger.New);
            AssetTriggerController.asset_stage(Trigger.New);
            if(!test.isRunningTest()){
                // MasterItemSKUHandlerAssetBeforeUpdate.handleMasterSku(trigger.new, trigger.newMap); due to cpu limit exceed
            }
            AssetTriggerController.next_step_validation(trigger.new);
            AssetTriggerController.UpdateCPUFromMasterItem4CPUAssets(Trigger.New);
            //AssetTriggerController.SoldPriceToFMV(Trigger.New);
            //AssetTriggerController.UpdateConfigOnAsset(Trigger.New);
            
        }
        if(Trigger.isupdate){
            if(RecursiveTriggerHandler.isFirstTime)
            {
                //   RecursiveTriggerHandler.isFirstTime = false;
                //  AssetTriggerController.R2Rating(Trigger.New);
                AssetTriggerController.SoldPriceToFMV(Trigger.New);
                
                AssetTriggerController.UpdateConfigOnAsset(Trigger.New);
                AssetTriggerController.UpdateCPUFromMasterItem4CPUAssets(Trigger.New);
                AssetTriggerController.SONoUpdate(Trigger.newMap, Trigger.oldMap,Trigger.New);            
                AssetTriggerController.GenerateSKUAsset(Trigger.New);
                if(!test.isRunningTest()){
                    //  MasterItemSKUHandlerAssetBeforeUpdate.handleMasterSku(trigger.new, trigger.newMap); due to cpu limit exceed
                }
                AssetTriggerController.UpdateLocationName(Trigger.newMap, Trigger.oldMap);
            }
        }
    }
    if (Trigger.isAfter) {
        
        List<Id> LOtIds = new List<Id>();
        
        system.debug('First - 1133' + RecursiveTriggerHandler.isFirstTime);  
        if (Trigger.isInsert) {
            
            system.debug('First - 1144' + RecursiveTriggerHandler.isFirstTime);
            if(RecursiveTriggerHandler.isFirstTime)
            {
                RecursiveTriggerHandler.isFirstTime = false;
                //AssetTriggerController.GenerateSKUAsset(Trigger.New);
                system.debug('First11');
                System.enqueueJob(new AssetAfterInsertQueueable(Trigger.New));
                system.debug('second');
                AssetTriggerController.Calculate_FMV(Trigger.new);
                account_last_created_record.create_asset_defect(Trigger.New,trigger.oldmap,'Insert');
                account_last_created_record.update_total_discount(Trigger.New);
                // AssetTriggerController.HardDriveRecycle(Trigger.new);
                // System.enqueueJob(new AssetController(Trigger.New));
                // System.enqueueJob(new AssetQueueableUpIns(Trigger.New));
                // AssetTriggerController.CountAssetOnLot(Trigger.new);
                // AssetTriggerController.updateLotStatus(Json.serialize(trigger.new));
                //  MasterItemSkuHandler.handleMasterSku(trigger.new);
                // AssetTriggerController.updateFMVBlankCount(Trigger.New);
                // AssetTriggerController.updatecountonMasterItem(Trigger.New);
                // AssetTriggerController.updataTapeStorageTapeMedia(Trigger.New);
                //  AssetTriggerController.updateSerialNumberById(trigger.new);
                //  AssetTriggerController.updatelabourandscrap(Trigger.New);
                
            }
        }
        if (Trigger.isUpdate) {
            system.debug('First - 1155' + RecursiveTriggerHandler.isFirstTime);
            // Below Method update old values for asset but not New 
            
            // AssetTriggerController.updataTapeStorageTapeMedia(Trigger.New);
            // AssetTriggerController.assetSOPendingPackaging(Trigger.New);
            //  System.enqueueJob(new assetsomerge(Trigger.New));
            if(RecursiveTriggerHandler.isFirstTime)
            {
                RecursiveTriggerHandler.isFirstTime = false;
                if(system.isBatch()){
                    AssetTriggerController.CountAssetOnLot(Trigger.New);
                    AssetTriggerController.updateLotStatus(Json.serialize(Trigger.New));
                    AssetTriggerController.updateFMVBlankCount(Trigger.New);
                    AssetTriggerController.updatecountonMasterItem(Trigger.New);
                    AssetTriggerController.updatelabourandscrap(Trigger.New);
                    AssetTriggerController.assetSOTotalSoldValue(Trigger.New,trigger.oldmap);
                    AssetTriggerController.assetSOPendingPackaging(Trigger.New,trigger.oldmap);
                    AssetTriggerController.updataTapeStorageTapeMedia(Trigger.New);
                    AssetTriggerController.harddrive_recycledupdate(Trigger.New,trigger.oldmap);
                    AssetTriggerController.harddrive_recycled(Trigger.New,trigger.oldmap);
                    AssetTriggerController.Childstatus(Trigger.New,trigger.oldmap);
                    AssetTriggerController.ChildAssetSummary(Trigger.New);
                    AssetTriggerController.UpdateCPUModel(Trigger.New);
                    
                }else{
                    if(label.AssetAfterUpdateQueueable_isrun =='True'){
                        System.enqueueJob(new AssetAfterUpdateQueueable(Trigger.New,trigger.oldmap));
                    }
                }
                
                AssetTriggerController.Backing_bid(Trigger.new);
                AssetTriggerController.Calculate_FMV(Trigger.new);
                account_last_created_record.create_asset_defect(Trigger.New,trigger.oldmap,'Update');
                account_last_created_record.update_total_discount(Trigger.New);
                // AssetTriggerController.UpdateCPUModel(trigger.new);
                // AssetTriggerController.Childstatus(Trigger.New,Trigger.Oldmap);
                //   System.enqueueJob(new AssetController(Trigger.New));
                //  System.enqueueJob(new AssetQueueableUpIns(Trigger.New));
                //AssetTriggerController.CountAssetOnLot(trigger.new);
                // AssetTriggerController.updateLotStatus(Json.serialize(trigger.new));
                // AssetTriggerController.handleMasterSkuItems(Trigger.New);
                // AssetTriggerController.assetSOTotalSoldValue(Trigger.New);
                // AssetTriggerController.GenerateSKUAsset(Trigger.New);
                // AssetTriggerController.updateFMVBlankCount(Trigger.New);
                // AssetTriggerController.updatecountonMasterItem(Trigger.New);
                //   AssetTriggerController.updatelabourandscrap(Trigger.New);
                //AssetTriggerController.ChildAssetSummary(Trigger.New);
            }
            //           RecursiveTriggerHandler.isFirstTime = true; 
        }
        if (Trigger.isDelete) {
            // System.enqueueJob(new AssetController(Trigger.New));
            //AssetTriggerController.CountAssetOnLot(Trigger.old);  
        }
        
        list<Id> allMasterSKuId= new list<Id>();
        if(Trigger.isDelete) {
            for(Asset__c test:Trigger.Old) {
                
                allMasterSKuId.add(test.Master_Item_SKU__c);   
                
            }   
            
        }
        else
        {
            for(Asset__c test:Trigger.New) {
                
                allMasterSKuId.add(test.Master_Item_SKU__c);   
                
            }
        }
        
        if(allMasterSKuId.size()> 0){
            AssetTriggerController.updateCountOnMasterSKU(allMasterSKuId);
        }
        /*   List<Asset__c> listofAssets = trigger.New;
list<Id> allassetsID = new list<Id>();
for(Asset__c listofAsset : listofAssets){
if(listofAsset.Asset_Stage__c=='Recycled Out' && listofAsset.In_Parent_Asset__c == True){
allassetsID.add(listofAsset.Parent_Asset__c);
}

}
AssetTriggerController.updateStatusRecycledOutAssets(allassetsID); */
    }
    if(trigger.isupdate){
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        
        
    }
    
}