Trigger LotPackageStageCompleted on Lot_Package__c (after insert,after update,before insert,before update) {
    LotPackageStageCompletedCntrl.UpdateLotStatus(Trigger.New);
    
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            LotPackageStageCompletedCntrl.update_lot_receive_batch(Trigger.New);
            LotPackageStageCompletedCntrl.check_lot_status(Trigger.New);
            LotPackageStageCompletedCntrl.Update_lot_received_date(Trigger.New);
            LotPackageStageCompletedCntrl.update_lot_actual_weight(Trigger.New);
          
   
            
            
            // LotPackageStageCompletedCntrl.Chipotle_Tracking(trigger.new);
        }
    }
    
    if(trigger.isbefore){
        if(trigger.isInsert){
            LotPackageStageCompletedCntrl.Lot_Package_Completed_Date(Trigger.New);
            //         LotPackageStageCompletedCntrl.Lot_Package_name(Trigger.New);
        }
        if (Trigger.isUpdate) {
            LotPackageStageCompletedCntrl.Lot_Package_Completed_Date(Trigger.New);
            
        }
    }
}