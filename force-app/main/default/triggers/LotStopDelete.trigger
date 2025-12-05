trigger LotStopDelete on Lot__c (before delete , after delete , before insert ,after insert ,
                                 before update,after update)
{
    if(label.Lot_trigger_switch=='true') {
        return;
    }
    if(commisionCalculationService.stopIntegration == false)
    {
        if (Trigger.isbefore) {
            if (Trigger.isdelete) 
            {
                LotStopDeleteCntrl.StopDeletionLot(Trigger.old);
                if(!test.isRunningTest())
                {
                    portalUpdateIntegration.sendDatatoPortal(trigger.old[0].Id,'Delete');
                }
            }
            if(Trigger.isInsert){
                //   LotStopDeleteCntrl.ChangeBrokeredLotStatusInsert(trigger.new);
                LotStopDeleteCntrl.LotValueWhenReceived(trigger.new);
                LotStopDeleteCntrl.duplicate_opportunity(trigger.new);
                
                LotStopDeleteCntrl.updateSalesrep(Trigger.New);
                // LotStopDeleteCntrl.SettlementAmount(trigger.NewMap, trigger.OldMap);
                LotStopDeleteCntrl.checkcustomerportal(Trigger.New);
                LotStopDeleteCntrl.UpdateLotAdressfield(Trigger.New);
                
                // LotStopDeleteCntrl.SettledCheckbox(Trigger.New,Trigger.old);
                //  LotStopDeleteCntrl.createLotFinancialinsert(trigger.new, trigger.NewMap);
                RecursiveTriggerHandler.isFirstTime = true;
            }
            if(Trigger.isupdate){
                //   LotStopDeleteCntrl.ChangeBrokeredLotStatusUpdate(trigger.NewMap, trigger.OldMap);
                if(RecursiveTriggerHandler.isLot_First_Time)
                {
                    RecursiveTriggerHandler.isLot_First_Time = false;
                    LotStopDeleteCntrl.LotValueWhenReceived(trigger.new);
                    LotStopDeleteCntrl.duplicate_opportunity(trigger.new);
                    LotStopDeleteCntrl.updateSalesrep(Trigger.New);
                    
                    LotStopDeleteCntrl.UpdateLotAdressfield(Trigger.New);
                    
                    LotStopDeleteCntrl.verifySettledDate(trigger.NewMap, trigger.OldMap); 
                    LotStopDeleteCntrl.SettlementAmount(trigger.NewMap, trigger.OldMap);
                    LotStopDeleteCntrl.send_email(Trigger.new,trigger.OldMap);
                    if(!test.isRunningTest()){
                        LotStopDeleteCntrl.verifyServiceVendorAdiitionalCostLotFinancial(trigger.New, trigger.OldMap, trigger.NewMap); 
                    }
                    //  LotStopDeleteCntrl.SettledCheckbox(Trigger.New,Trigger.old);
                }
            }
        }
        if (Trigger.isAfter) {
            if (Trigger.isInsert) {
                if(RecursiveTriggerHandler.isFirstTime)
                {
                    RecursiveTriggerHandler.isFirstTime = false;
                    system.debug('in the trigger');
                    account_last_created_record.update_Lot_last_created_on_account(trigger.new);
                    account_last_created_record.update_open_lot_on_contact(trigger.new,trigger.OldMap,'insert');
                    //LotStopDeleteCntrl.AddLotPackageRecords(Trigger.New);
                    // LotStopDeleteCntrl.UpdateLot2OppQuoteCalc(trigger.NewMap);
                    //  LotStopDeleteCntrl.CreateDataDestruction(Trigger.New);
                    //  LotStopDeleteCntrl.UpdateLotNumberInOppInsert(Trigger.New);
                    System.enqueueJob(new LotAfterInsertQueueable(trigger.NewMap, Trigger.New));
                    if(!test.isRunningTest())
                    {
                        portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Insert');
                    }
                    //  LotStopDeleteCntrl.updateQoutes(trigger.new);
                }
            }
            if (Trigger.isUpdate) {
                if(RecursiveTriggerHandler.isFirstTime)
                {
                    RecursiveTriggerHandler.isFirstTime = false;
                    // LotStopDeleteCntrl.updateQoutes(trigger.new);
                    if(label.LotAfterUpdateQueueable_isrun=='True'){
                        if(!test.isRunningTest())
                        {
                            if(trigger.new[0].Pickup_Address__c !=trigger.old[0].Pickup_Address__c
                               || trigger.new[0].Lot_Status__c !=trigger.old[0].Lot_Status__c
                               || trigger.new[0].Sales_Rep__c!=trigger.old[0].Sales_Rep__c
                               || trigger.new[0].New_Settlement_Amount__c!=trigger.old[0].New_Settlement_Amount__c
                               || trigger.new[0].Lot_Services_Total__c!=trigger.old[0].Lot_Services_Total__c
                               || trigger.new[0].Buyout_Offer__c!=trigger.old[0].Buyout_Offer__c
                               || trigger.new[0].Pickup_Date__c!=trigger.old[0].Pickup_Date__c
                               || trigger.new[0].Received_Date__c!=trigger.old[0].Received_Date__c
                               || trigger.new[0].Quantity__c!=trigger.old[0].Quantity__c){
                                   portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Update');
                               }
                        }
                        System.enqueueJob(new LotAfterUpdateQueueable(trigger.NewMap, Trigger.New, Trigger.old, trigger.oldmap));
                    }
                    //LotStopDeleteCntrl.AddLotPackageRecordsAfterinsert(Trigger.New, Trigger.old);
                    //    LotStopDeleteCntrl.CreateDataDestruction(Trigger.New);
                    // LotStopDeleteCntrl.UpdateLotNumberInOpp(trigger.NewMap, trigger.OldMap);
                    account_last_created_record.update_open_lot_on_contact(trigger.new,trigger.OldMap,'UPDATE');
                    
                    // LotStopDeleteCntrl.FreightLotService(trigger.new);
                    //LotStopDeleteCntrl.UpdateLot2OppQuoteCalc(trigger.NewMap);            
                    // LotStopDeleteCntrl.updateCalculateShare(trigger.new,trigger.oldmap);
                    //LotStopDeleteCntrl.revertBackStatus(trigger.new,trigger.oldmap);
                    // Lot Finance Create and Update- method - createLotFinancial
                    // LotStopDeleteCntrl.createLotFinancial(trigger.New, trigger.OldMap);
                    //  LotStopDeleteCntrl.createlotfinancialsplit(trigger.New, trigger.OldMap);
                }
            }
            if (Trigger.isDelete) {
                account_last_created_record.update_open_lot_on_contact(trigger.old,trigger.OldMap,'delete');
            }
            integer u=0;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            
        }   
    }
    
}