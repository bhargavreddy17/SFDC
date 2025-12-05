trigger lot_trigger on Lot__c (before delete, after delete, before insert, after insert, before update, after update) 
{
    if(RecursiveTriggerHandler.skip_all_lot_trigger || label.Lot_trigger_switch=='false')
    {
        return;
    }
    switch on Trigger.operationType 
    {        
        when BEFORE_INSERT 
        {
           
            if(RecursiveTriggerHandler.is_lot_before_insert) 
            {
                lot_trigger_controller.beforeInsert(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            list<lot__c> list_of_new_lot = new list<lot__c>();
            map<id,lot__c> new_map_of_lot = new map<id,lot__c>();
            for(lot__c current_lot : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot_before_update.contains(current_lot.id)) 
                {
                    list_of_new_lot.add(current_lot);
                    new_map_of_lot.put(current_lot.id,current_lot);
                    RecursiveTriggerHandler.set_of_new_lot_before_update.add(current_lot.id);
                }
            }
            if(!list_of_new_lot.isempty()) 
            {
                lot_trigger_controller.beforeupdate(list_of_new_lot,Trigger.Old,new_map_of_lot,Trigger.Oldmap);
            }
            
        }
        when BEFORE_DELETE 
        {
            lot_trigger_controller.beforedelete(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
        }
        when AFTER_INSERT
        {
            list<lot__c> list_of_new_lot = new list<lot__c>();
            map<id,lot__c> new_map_of_lot = new map<id,lot__c>();
            for(lot__c current_lot : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot.contains(current_lot.id)) 
                {
                    list_of_new_lot.add(current_lot);
                    new_map_of_lot.put(current_lot.id,current_lot);
                    RecursiveTriggerHandler.set_of_new_lot.add(current_lot.id);
                }
            }
            if(!list_of_new_lot.isempty()) 
            {
                lot_trigger_controller.afterInsert(list_of_new_lot,Trigger.Old,new_map_of_lot,Trigger.Oldmap);
            }
        } 
        when AFTER_UPDATE 
        {
            list<lot__c> list_of_new_lot = new list<lot__c>();
            map<id,lot__c> new_map_of_lot = new map<id,lot__c>();
            for(lot__c current_lot : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot_after_update.contains(current_lot.id)) 
                {
                    list_of_new_lot.add(current_lot);
                    new_map_of_lot.put(current_lot.id,current_lot);
                    RecursiveTriggerHandler.set_of_new_lot_after_update.add(current_lot.id);
                }
            }
            if(!list_of_new_lot.isempty()) 
            {
                lot_trigger_controller.afterUpdate(list_of_new_lot,Trigger.Old,new_map_of_lot,Trigger.Oldmap);
            }
            
        }
        when else 
        {
    
        }
    }
}