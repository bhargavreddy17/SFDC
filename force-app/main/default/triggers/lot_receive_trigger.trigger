trigger lot_receive_trigger on Lot_Receive_Batch__c (after insert) {
    switch on Trigger.operationType 
    {        
        when AFTER_INSERT 
        {
           lot_receive_trigger_cntrl.afterInsert(trigger.new,trigger.old,trigger.newmap,trigger.oldmap); 
        }
    }
}