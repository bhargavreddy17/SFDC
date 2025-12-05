trigger data_destruction_trigger on Asset_Data_Destruction__c (before insert,before update) {
    
    switch on Trigger.operationType {        
        when BEFORE_INSERT {
            if(RecursiveTriggerHandler.is_Asset_Before_Insert) {
                data_destruction_trigger_cntrl.beforeInsert(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE {
            list<Asset_Data_Destruction__c> list_of_new_dd = new list<Asset_Data_Destruction__c>();
            map<id,Asset_Data_Destruction__c> new_map_of_dd = new map<id,Asset_Data_Destruction__c>();
            for(Asset_Data_Destruction__c current_dd : trigger.new) {
                if(!RecursiveTriggerHandler.set_of_new_asset_before_update.contains(current_dd.id)) {
                    list_of_new_dd.add(current_dd);
                    new_map_of_dd.put(current_dd.id,current_dd);
                    RecursiveTriggerHandler.set_of_new_data_destruction_before_update.add(current_dd.id);
                }
            }
            if(!list_of_new_dd.isempty()) {
                data_destruction_trigger_cntrl.beforeupdate(list_of_new_dd,new_map_of_dd,Trigger.Old,Trigger.Oldmap);
            }
            
        }
    }

}