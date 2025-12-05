trigger Opportunity_quote_content_trigger on Opportunity_Quote_Content__c (after insert,after update,before update,before insert) {
    
    if(trigger.isafter){
        if(trigger.isupdate){
          
            {
                RecursiveTriggerHandler.isFirstTime =false;
                Opportunity_quote_content_trigger_cntrl.integration_send_quote_on_update(trigger.new,trigger.oldmap);
            }
        }
         if(trigger.isInsert){
             Opportunity_quote_content_trigger_cntrl.integration_send_quote_on_insert(trigger.new);
        }
    }
    
    if(trigger.isbefore){
        if(trigger.isupdate){
            if(RecursiveTriggerHandler.isFirstTime)
            {
                RecursiveTriggerHandler.isFirstTime =false;
                Opportunity_quote_content_trigger_cntrl.update_push_to_portal(trigger.new,trigger.oldmap);
                Opportunity_quote_content_trigger_cntrl.update_Active_PDF(trigger.new,trigger.oldmap);
            }
        }
    }
    
    if(trigger.isafter){
        if(trigger.isInsert){
               Opportunity_quote_content_trigger_cntrl.update_Active_PDF_insert(trigger.New);
                 Opportunity_quote_content_trigger_cntrl.update_push_to_portal_insert(trigger.New);
        }  
    }
}