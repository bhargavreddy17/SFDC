trigger salesorder_trigger on Sales_Order__c (Before delete,after insert,after update,before update) {
    if(RecursiveTriggerHandler.skip_all_salesorder_trigger || label.salesorder_trigger_switch=='False')
    {
        return;
    }
    switch on Trigger.operationType 
    {        
        when BEFORE_UPDATE 
        {
            list<Sales_Order__c> list_of_new_salesorder = new list<Sales_Order__c>();
            map<id,Sales_Order__c> new_map_of_salesorder = new map<id,Sales_Order__c>();
            for(Sales_Order__c current_salesorder : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_salesorder_before_update.contains(current_salesorder.id)) 
                {
                    list_of_new_salesorder.add(current_salesorder);
                    new_map_of_salesorder.put(current_salesorder.id,current_salesorder);
                    RecursiveTriggerHandler.set_of_new_salesorder_before_update.add(current_salesorder.id);
                }
            }
            if(!list_of_new_salesorder.isempty()) 
            {
                salesorder_trigger_cntrl.beforeupdate(list_of_new_salesorder,new_map_of_salesorder,Trigger.Old,Trigger.Oldmap);
            } 
        }
        when BEFORE_DELETE 
        {
            salesorder_trigger_cntrl.beforedelete(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
        when AFTER_UPDATE 
        {
            list<Sales_Order__c> list_of_new_salesorder = new list<Sales_Order__c>();
            map<id,Sales_Order__c> new_map_of_salesorder = new map<id,Sales_Order__c>();
            for(Sales_Order__c current_salesorder : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_salesorder_after_update.contains(current_salesorder.id)) 
                {
                    list_of_new_salesorder.add(current_salesorder);
                    new_map_of_salesorder.put(current_salesorder.id,current_salesorder);
                    RecursiveTriggerHandler.set_of_new_salesorder_after_update.add(current_salesorder.id);
                }
            }
            if(!list_of_new_salesorder.isempty()) 
            {
                salesorder_trigger_cntrl.afterUpdate(list_of_new_salesorder,new_map_of_salesorder,Trigger.Old,Trigger.Oldmap);
            }
        }
    }
}