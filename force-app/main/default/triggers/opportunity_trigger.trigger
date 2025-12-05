trigger opportunity_trigger on Opportunity (before update, after update,before insert,after insert,before delete) 
{
    if(RecursiveTriggerHandler.skip_all_opportunity_trigger || label.opportunity_trigger_switch =='False')
    {
        return;
    }
    Map<ID,Schema.RecordTypeInfo> rt_Map = Opportunity.sObjectType.getDescribe().getRecordTypeInfosById();
    switch on Trigger.operationType 
    {        
        when BEFORE_INSERT 
        {
            list<Opportunity> list_of_new_echo_opportunity = new list<Opportunity>();
            list<Opportunity> list_of_new_opportunity = new list<Opportunity>();
            for(Opportunity current_opportunity : trigger.new) 
            {
                if(rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('ITAD'))   // ITAD - record type
                {
                    list_of_new_opportunity.add(current_opportunity);
                }else if(rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('Echo')){
                    list_of_new_echo_opportunity.add(current_opportunity);
                }
            }
            if(RecursiveTriggerHandler.is_opportunity_before_insert) 
            {
                if(!list_of_new_opportunity.isEmpty()){
                    opportunity_trigger_controller.beforeInsert(list_of_new_opportunity,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
                }if(!list_of_new_echo_opportunity.isEmpty()){
                    opportunity_trigger_controller.before_insert_echo(list_of_new_echo_opportunity,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
                }
            }
        }
        when BEFORE_UPDATE 
        {
            list<Opportunity> list_of_new_echo_opportunity = new list<Opportunity>();
            list<Opportunity> list_of_new_opportunity = new list<Opportunity>();
            map<id,Opportunity> new_map_of_opportunity = new map<id,Opportunity>();
            for(Opportunity current_opportunity : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_opportunity_before_update.contains(current_opportunity.id) 
                   && (rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('ITAD') || current_opportunity.RecordTypeId ==null)) 
                {
                    list_of_new_opportunity.add(current_opportunity);
                    new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                    RecursiveTriggerHandler.set_of_new_opportunity_before_update.add(current_opportunity.id);
                }else if(!RecursiveTriggerHandler.set_of_new_opportunity_before_update.contains(current_opportunity.id) 
                         && rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('Echo')){
                             list_of_new_echo_opportunity.add(current_opportunity);
                             new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                             RecursiveTriggerHandler.set_of_new_opportunity_before_update.add(current_opportunity.id);   
                         }
            }
            if(!list_of_new_opportunity.isempty()) 
            {
                opportunity_trigger_controller.beforeupdate(list_of_new_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap);
            }if(!list_of_new_echo_opportunity.isEmpty()){
                opportunity_trigger_controller.before_update_echo(list_of_new_echo_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap);
            }
            
        }
        when BEFORE_DELETE 
        {
            list<Opportunity> list_of_old_echo_opportunity = new list<Opportunity>();  
            list<Opportunity> list_of_old_opportunity = new list<Opportunity>();
            for(Opportunity current_opportunity : trigger.old) 
            {
                if(rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('ITAD')) 
                {
                    list_of_old_opportunity.add(current_opportunity);
                }else if(rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('Echo')){
                    list_of_old_echo_opportunity.add(current_opportunity);
                }
            }
            if(!list_of_old_opportunity.isEmpty()){
                opportunity_trigger_controller.beforedelete(Trigger.New,Trigger.Newmap,list_of_old_opportunity,Trigger.Oldmap);  
            }if(!list_of_old_echo_opportunity.isEmpty()){
                opportunity_trigger_controller.before_delete_echo(Trigger.New,Trigger.Newmap,list_of_old_echo_opportunity,Trigger.Oldmap);
            }
            
        }
        when AFTER_INSERT
        {
            list<Opportunity> list_of_new_echo_opportunity = new list<Opportunity>();
            list<Opportunity> list_of_new_opportunity = new list<Opportunity>();
            map<id,Opportunity> new_map_of_opportunity = new map<id,Opportunity>();
            for(Opportunity current_opportunity : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_opportunity.contains(current_opportunity.id) 
                   && rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('ITAD'))
                {
                    list_of_new_opportunity.add(current_opportunity);
                    new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                    RecursiveTriggerHandler.set_of_new_opportunity.add(current_opportunity.id);
                }else if(!RecursiveTriggerHandler.set_of_new_opportunity.contains(current_opportunity.id) 
                         && rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('Echo')){
                             list_of_new_echo_opportunity.add(current_opportunity);
                             new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                             RecursiveTriggerHandler.set_of_new_opportunity.add(current_opportunity.id);   
                         }
            }
            if(!list_of_new_opportunity.isempty()) 
            {
                opportunity_trigger_controller.afterInsert(list_of_new_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap);
            }if(!list_of_new_echo_opportunity.isEmpty()){
               opportunity_trigger_controller.after_insert_echo(list_of_new_echo_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap); 
            }
        } 
        when AFTER_UPDATE 
        {
            list<Opportunity> list_of_new_echo_opportunity = new list<Opportunity>();
            list<Opportunity> list_of_new_opportunity = new list<Opportunity>();
            map<id,Opportunity> new_map_of_opportunity = new map<id,Opportunity>();
            for(Opportunity current_opportunity : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_opportunity_after_update.contains(current_opportunity.id)
                   && (rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('ITAD') || current_opportunity.RecordTypeId ==null)) 
                {
                    
                    list_of_new_opportunity.add(current_opportunity);
                    new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                    RecursiveTriggerHandler.set_of_new_opportunity_after_update.add(current_opportunity.id);
                }else if(!RecursiveTriggerHandler.set_of_new_opportunity_after_update.contains(current_opportunity.id) 
                         && rt_map.get(current_opportunity.recordTypeID).getName().containsIgnoreCase('Echo')){
                             list_of_new_echo_opportunity.add(current_opportunity);
                             new_map_of_opportunity.put(current_opportunity.id,current_opportunity);
                             RecursiveTriggerHandler.set_of_new_opportunity_after_update.add(current_opportunity.id);   
                         }
            }
            if(!list_of_new_opportunity.isempty()) 
            {
                opportunity_trigger_controller.afterUpdate(list_of_new_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap);
            }if(!list_of_new_echo_opportunity.isEmpty()){
                opportunity_trigger_controller.after_update_echo(list_of_new_echo_opportunity,new_map_of_opportunity,Trigger.Old,Trigger.Oldmap); 
            }
            
        }
        when else {
            //do nothing for AFTER_UNDELETE, AFTER_DELETE
        }
    }
    if(trigger.isAfter && trigger.isupdate){
        for(opportunity opp:trigger.new){
            if((rt_map.get(opp.recordTypeID).getName().containsIgnoreCase('ITAD')|| opp.RecordTypeId ==null) && (opp.Lot_Offer__c!=Trigger.Oldmap.get(opp.id).Lot_Offer__c
                                                                                        || opp.LTL_Customer_Price__c!=Trigger.Oldmap.get(opp.id).LTL_Customer_Price__c
                                                                                        || opp.LTL_Value_Items_Only_Customer_Price__c!=Trigger.Oldmap.get(opp.id).LTL_Value_Items_Only_Customer_Price__c
                                                                                        || opp.WHTGLV_Customer_Price__c!=Trigger.Oldmap.get(opp.id).WHTGLV_Customer_Price__c
                                                                                        || opp.Logistics_Service_Level__c!=Trigger.Oldmap.get(opp.id).Logistics_Service_Level__c
                                                                                        || opp.WHTGLV_Value_Items_Only_Customer_Price__c!=Trigger.Oldmap.get(opp.id).WHTGLV_Value_Items_Only_Customer_Price__c)){
                                                                                            opportunity_trigger_controller.update_opportunity_services( trigger.new,Trigger.Newmap,Trigger.Oldmap);
                                                                                        }
        }
    }
}