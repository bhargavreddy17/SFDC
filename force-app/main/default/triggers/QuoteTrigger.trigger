trigger QuoteTrigger on Quote (after insert,after update,before update,before insert,after delete,before delete) {
    
    if(trigger.isbefore && trigger.isdelete){
        portalUpdateIntegration.sendDatatoPortal(trigger.old[0].Id,'Delete');
    }
    
    if(trigger.isbefore){
        if(trigger.isupdate){
            QuoteTriggerController.update_quote_status_on_update(trigger.new,trigger.oldmap);
           // RecursiveTriggerHandler.isFirstTime =true;
        }
        if(trigger.isInsert){
            QuoteTriggerController.update_quote_status_on_insert(trigger.new);
        }
        
    }
    
    
    if(trigger.isAfter){
        if(RecursiveTriggerHandler.isFirstTime)
        {
            QuoteTriggerController.integration_send_quote(trigger.new,trigger.oldmap);
        }
        system.debug('after quote');
        if(trigger.isUpdate && trigger.isAfter){
            system.debug('after quote'+RecursiveTriggerHandler.isFirstTime);
            
            if(RecursiveTriggerHandler.isFirstTime)
            { 
                RecursiveTriggerHandler.isFirstTime = false;
                QuoteTriggerController.Update_quote_when_synced_pos_neg_quote(trigger.new,trigger.oldmap);
                QuoteTriggerController.Update_quote_when_synced_Cost_Neutral(trigger.new,trigger.oldmap);
                QuoteTriggerController.Update_quote_when_synced_pos_neg_quote_ltl(trigger.new,trigger.oldmap);
                QuoteTriggerController.updateQuotecalc(trigger.new);
                QuoteTriggerController.If_Quote_Quoted_update_Opp_Proposal(trigger.new);
                
                
            }
            
        }
        if(trigger.isInsert && trigger.isAfter){
            QuoteTriggerController.If_Quote_Quoted_update_Opp_Proposal_on_update(trigger.new,trigger.oldmap);
            QuoteTriggerController.Auto_line_items_for_all_quotes(trigger.new);
             //   QuoteTriggerController.update_Quote_when_sync(trigger.new,trigger.old);
            
            
        }
        
        
    }
    
}