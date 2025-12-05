/* trigger OpportunityTrigger on Opportunity (before update, after update,after insert) {

    if(trigger.isbefore){

        if(trigger.isupdate){
            OpportunityTriggerHandler.checkQouteCalculation(trigger.new,trigger.oldmap);
        }
    }
    
    if(trigger.isAfter)
    {
        if(trigger.isupdate)
        {
            OpportunityTriggerHandler.updateQouteCalcforFMV(trigger.new,trigger.oldmap);
        }
        if(trigger.isInsert)
        {
          account_last_created_record.update_opp_last_created_on_account(trigger.new);   
        }
    }

}

*/

 trigger OpportunityTrigger on Opportunity (before update, after update,after insert,after delete) {

     if(label.opportunity_trigger_switch =='True'){
         return;
     }
    if(trigger.isbefore){

        if(trigger.isupdate){
            OpportunityTriggerHandler.checkQouteCalculation(trigger.new,trigger.oldmap);
        }
        
    }
    
    if(trigger.isAfter)
    {
        if(trigger.isupdate)
        {
            account_last_created_record.update_open_opportunity_on_contact_update(trigger.new,TRIGGER.OLDMAP);   
            OpportunityTriggerHandler.updateQouteCalcforFMV(trigger.new,trigger.oldmap);
        }
        if(trigger.isInsert)
        {
            account_last_created_record.update_open_opportunity_on_contact(trigger.new);   
          account_last_created_record.update_opp_last_created_on_account(trigger.new);   
        }
        if(trigger.isdelete)
        {
            account_last_created_record.update_open_opportunity_on_contact(trigger.old);   
        }
        
    }

}