trigger asset_trigger_switch on Asset__c (before insert, after insert, before update, after update, before delete, after delete) {
    if(RecursiveTriggerHandler.skip_all_asset_trigger || label.asset_trigger_switch=='false'){
        return;
    }
    
    if(RecursiveTriggerHandler.salesorder_methods_only && Trigger.isbefore && Trigger.isupdate) {
        asset_trigger_cntrl_switch.so_no_update(Trigger.Newmap,Trigger.Oldmap,Trigger.New);
        return;
    }
    switch on Trigger.operationType {        
        when BEFORE_INSERT {
            if(RecursiveTriggerHandler.is_Asset_Before_Insert) {
                asset_trigger_cntrl_switch.beforeInsert(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE {
            list<Asset__c> list_of_new_asset = new list<Asset__c>();
            map<id,Asset__c> new_map_of_asset = new map<id,Asset__c>();
            for(Asset__c current_asset : trigger.new) {
                if(!RecursiveTriggerHandler.set_of_new_asset_before_update.contains(current_asset.id)) {
                    list_of_new_asset.add(current_asset);
                    new_map_of_asset.put(current_asset.id,current_asset);
                    RecursiveTriggerHandler.set_of_new_asset_before_update.add(current_asset.id);
                }
            }
            if(!list_of_new_asset.isempty()) {
                asset_trigger_cntrl_switch.beforeupdate(list_of_new_asset,new_map_of_asset,Trigger.Old,Trigger.Oldmap);
            }
            
        }
        when BEFORE_DELETE {
            asset_trigger_cntrl_switch.beforedelete(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
        when AFTER_INSERT {
            list<Asset__c> list_of_new_asset = new list<Asset__c>();
            map<id,Asset__c> new_map_of_asset = new map<id,Asset__c>();
            for(Asset__c current_asset : trigger.new) {
                if(!RecursiveTriggerHandler.set_of_new_asset.contains(current_asset.id)) {
                    list_of_new_asset.add(current_asset);
                    new_map_of_asset.put(current_asset.id,current_asset);
                    RecursiveTriggerHandler.set_of_new_asset.add(current_asset.id);
                }
            }
            if(!list_of_new_asset.isempty()) {
                asset_trigger_cntrl_switch.afterInsert(list_of_new_asset,new_map_of_asset,Trigger.Old,Trigger.Oldmap);
            }
        } 
        when AFTER_UPDATE{
            list<Asset__c> list_of_new_asset = new list<Asset__c>();
            map<id,Asset__c> new_map_of_asset = new map<id,Asset__c>();
            for(Asset__c current_asset : trigger.new) {
                if(!RecursiveTriggerHandler.set_of_new_asset_after_update.contains(current_asset.id)) {
                    list_of_new_asset.add(current_asset);
                    new_map_of_asset.put(current_asset.id,current_asset);
                    RecursiveTriggerHandler.set_of_new_asset_after_update.add(current_asset.id);
                }
            }
            if(!list_of_new_asset.isempty()) {
                asset_trigger_cntrl_switch.afterUpdate(list_of_new_asset,new_map_of_asset,Trigger.Old,Trigger.Oldmap);
            }
        }
        when else{
            //do nothing for AFTER_UNDELETE, AFTER_DELETE
        }
    }
}