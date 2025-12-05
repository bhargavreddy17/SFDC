trigger Lot_Financial_Trigger on Lot_Financial__c (before insert,before update, after insert, after update) {
    
    if (Trigger.isbefore) {
        if(Trigger.isupdate){
            
            lot_financial_trigger_cntrl.update_lot_financial_amount(Trigger.New,Trigger.Oldmap);
            
        }
    }
    
    if (Trigger.isafter) {
        if(Trigger.isinsert){
            portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Insert');
        }
        if(Trigger.isupdate){
            portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Update');
        }
        
    }
}