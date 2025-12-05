trigger quote_calculation_trigger on Quote_Calculation__c (after insert,after update,Before Update,Before insert) {
    if(trigger.isbefore){
        if(trigger.isInsert || trigger.Isupdate){
        quote_calculation_trigger_cntrl.For_new_unit_price(trigger.new);
        }
    }
    if(trigger.isafter){
        if(trigger.isinsert){
        if(RecursiveTriggerHandler.isFirstTime){ 
            RecursiveTriggerHandler.isFirstTime = false;
            quote_calculation_trigger_cntrl.update_calc_fields(trigger.new);
            quote_calculation_trigger_cntrl.CalculateFMV(trigger.new);  
            quote_calculation_trigger_cntrl.update_unique_category_count_on_opportunity(trigger.new);
            quote_calculation_trigger_cntrl.quote_calculation_summary(trigger.new);
            quote_calculation_trigger_cntrl.update_quote_services(trigger.new);
           quote_calculation_trigger_cntrl.update_razor_last_updated_in_lot(trigger.new,Trigger.Oldmap,'Insert');
            quote_calculation_trigger_cntrl.update_asset_reporting(trigger.new,Trigger.Oldmap,'Insert');
        }
        }
        //  RecursiveTriggerHandler.isFirstTime = true;
        if(trigger.isupdate){
            if(RecursiveTriggerHandler.isFirstTime){ 
                RecursiveTriggerHandler.isFirstTime = false;
                quote_calculation_trigger_cntrl.update_calc_fields(trigger.new);
                quote_calculation_trigger_cntrl.CalculateFMV(trigger.new);    
                quote_calculation_trigger_cntrl.opp_update(trigger.new);
                quote_calculation_trigger_cntrl.quote_calculation_summary_on_update(Trigger.new,Trigger.Oldmap);
                quote_calculation_trigger_cntrl.update_unique_category_count_on_opportunity_on_update(Trigger.new,Trigger.Oldmap);
                quote_calculation_trigger_cntrl.update_quote_services(trigger.new);
                quote_calculation_trigger_cntrl.update_razor_last_updated_in_lot(trigger.new,Trigger.Oldmap,'Update'); 
               quote_calculation_trigger_cntrl.update_asset_reporting(trigger.new,Trigger.Oldmap,'Update');                
            }     
        }
    }
    
    
}