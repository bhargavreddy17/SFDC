trigger account_trigger on Account (before delete , after delete , before insert ,after insert ,
                            before update,after update) {
    if(skipTriggers.skipAccountTriggerFromBrokerbin || RecursiveTriggerHandler.skip_all_account_trigger 
       || label.contact_trigger_switch =='false'){
        return;
    }
    switch on Trigger.operationType 
    {        
        when BEFORE_INSERT 
        {
            if(RecursiveTriggerHandler.is_account_before_insert) 
            {
                account_trigger_cntrl_switch.beforeInsert(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            list<Account> list_of_new_account = new list<Account>();
            map<id,Account> new_map_of_account = new map<id,Account>();
            for(Account current_account : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_account_before_update.contains(current_account.id)) 
                {
                    list_of_new_account.add(current_account);
                    new_map_of_account.put(current_account.id,current_account);
                    RecursiveTriggerHandler.set_of_new_account_before_update.add(current_account.id);
                }
            }
            if(!list_of_new_account.isempty()) 
            {
                account_trigger_cntrl_switch.beforeupdate(list_of_new_account,Trigger.Old,new_map_of_account,Trigger.Oldmap);
            }
        }
        when AFTER_INSERT
        {
            list<Account> list_of_new_account = new list<Account>();
            map<id,Account> new_map_of_account = new map<id,Account>();
            for(Account current_account : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_account.contains(current_account.id)) 
                {
                    list_of_new_account.add(current_account);
                    new_map_of_account.put(current_account.id,current_account);
                    RecursiveTriggerHandler.set_of_new_account.add(current_account.id);
                }
            }
            if(!list_of_new_account.isempty()) 
            {
                account_trigger_cntrl_switch.afterInsert(list_of_new_account,Trigger.Old,new_map_of_account,Trigger.Oldmap);
            }
        } 
        when AFTER_UPDATE 
        {
            list<Account> list_of_new_account = new list<Account>();
            map<id,Account> new_map_of_account = new map<id,Account>();
            for(Account current_account : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_account_after_update.contains(current_account.id)) 
                {
                    list_of_new_account.add(current_account);
                    new_map_of_account.put(current_account.id,current_account);
                    RecursiveTriggerHandler.set_of_new_account_after_update.add(current_account.id);
                }
            }
            if(!list_of_new_account.isempty()) 
            {
                account_trigger_cntrl_switch.afterUpdate(list_of_new_account,Trigger.Old,new_map_of_account,Trigger.Oldmap);
            }
        }
        when BEFORE_DELETE 
        {
            account_trigger_cntrl_switch.beforedelete(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
        }
        when else 
        {
            
        }
    }
}