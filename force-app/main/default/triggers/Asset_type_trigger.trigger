trigger Asset_type_trigger on Asset_Types__c (before delete, after delete, before insert, after insert, before update, after update) {
    
   switch on Trigger.operationType 
    {        
        when BEFORE_INSERT 
        {
           
            if(RecursiveTriggerHandler.is_lot_before_insert) 
            {
                Asset_type_trigger_cntrl.beforeInsert(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            list<Asset_Types__c> list_of_new_ast_typ = new list<Asset_Types__c>();
            map<id,Asset_Types__c> new_map_of_ast_typ = new map<id,Asset_Types__c>();
            for(Asset_Types__c current_ast_typ : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot_before_update.contains(current_ast_typ.id)) 
                {
                    list_of_new_ast_typ.add(current_ast_typ);
                    new_map_of_ast_typ.put(current_ast_typ.id,current_ast_typ);
                    RecursiveTriggerHandler.set_of_new_lot_before_update.add(current_ast_typ.id);
                }
            }
            if(!list_of_new_ast_typ.isempty()) 
            {
                Asset_type_trigger_cntrl.beforeupdate(list_of_new_ast_typ,Trigger.Old,new_map_of_ast_typ,Trigger.Oldmap);
            }
            
        }
        when BEFORE_DELETE 
        {
            Asset_type_trigger_cntrl.beforedelete(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
        }
        when AFTER_INSERT
        {
            list<Asset_Types__c> list_of_new_ast_typ = new list<Asset_Types__c>();
            map<id,Asset_Types__c> new_map_of_ast_typ = new map<id,Asset_Types__c>();
            for(Asset_Types__c current_ast_typ : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot.contains(current_ast_typ.id)) 
                {
                    list_of_new_ast_typ.add(current_ast_typ);
                    new_map_of_ast_typ.put(current_ast_typ.id,current_ast_typ);
                    RecursiveTriggerHandler.set_of_new_lot.add(current_ast_typ.id);
                }
            }
            if(!list_of_new_ast_typ.isempty()) 
            {
                Asset_type_trigger_cntrl.afterInsert(list_of_new_ast_typ,Trigger.Old,new_map_of_ast_typ,Trigger.Oldmap);
            }
        } 
        when AFTER_UPDATE 
        {
            list<Asset_Types__c> list_of_new_ast_typ = new list<Asset_Types__c>();
            map<id,Asset_Types__c> new_map_of_ast_typ = new map<id,Asset_Types__c>();
            for(Asset_Types__c current_ast_typ : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_lot_after_update.contains(current_ast_typ.id)) 
                {
                    list_of_new_ast_typ.add(current_ast_typ);
                    new_map_of_ast_typ.put(current_ast_typ.id,current_ast_typ);
                    RecursiveTriggerHandler.set_of_new_lot_after_update.add(current_ast_typ.id);
                }
            }
            if(!list_of_new_ast_typ.isempty()) 
            {
                Asset_type_trigger_cntrl.afterUpdate(list_of_new_ast_typ,Trigger.Old,new_map_of_ast_typ,Trigger.Oldmap);
            }
            
        }
        when else 
        {
    
        }
    } 

}