trigger MasterItemTrigger on Master_Item__c (before insert,before update) {
    if(RecursiveTriggerHandler.skip_all_masteritem_trigger)
    {
        return;
    }
    
    switch on Trigger.operationType 
    {
        when BEFORE_INSERT 
        {
            
            if(RecursiveTriggerHandler.is_masteritem_before_insert) 
            {
                MasterItemTriggerCntrl.beforeInsert(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            list<Master_Item__c> list_of_new_masteritem = new list<Master_Item__c>();
            map<id,Master_Item__c> new_map_of_masteritem = new map<id,Master_Item__c>();
            for(Master_Item__c current_masteritem : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_masteritem_before_update.contains(current_masteritem.id)) 
                {
                    list_of_new_masteritem.add(current_masteritem);
                    new_map_of_masteritem.put(current_masteritem.id,current_masteritem);
                    RecursiveTriggerHandler.set_of_new_masteritem_before_update.add(current_masteritem.id);
                }
            }
            if(!list_of_new_masteritem.isempty()) 
            {
                MasterItemTriggerCntrl.beforeupdate(list_of_new_masteritem,Trigger.Old,new_map_of_masteritem,Trigger.Oldmap);
            }            
        }
    }    
}