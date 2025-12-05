trigger Contact_trigger on Contact (before delete, after delete, before insert, after insert, before update, after update) 
{
    if(RecursiveTriggerHandler.skip_all_contact_trigger || label.contact_trigger_switch=='false')
    {
        return;
    }
    switch on Trigger.operationType 
    {        
        when BEFORE_INSERT 
        {
           
            if(RecursiveTriggerHandler.is_contact_before_insert) 
            {
                Contact_trigger_cntroller_switch.beforeInsert(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            list<contact> list_of_new_contact = new list<contact>();
            map<id,contact> new_map_of_contact = new map<id,contact>();
            for(contact current_contact : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_contact_before_update.contains(current_contact.id) && current_contact.Marketing_Suppression_Trigger__c == Trigger.Oldmap.get(current_contact.id).Marketing_Suppression_Trigger__c) 
                {                  
                    list_of_new_contact.add(current_contact);
                    new_map_of_contact.put(current_contact.id,current_contact);
                    RecursiveTriggerHandler.set_of_new_contact_before_update.add(current_contact.id);
                }
            }
            if(!list_of_new_contact.isempty()) 
            {
                Contact_trigger_cntroller_switch.beforeupdate(list_of_new_contact,Trigger.Old,new_map_of_contact,Trigger.Oldmap);
            }
            
        }
        when BEFORE_DELETE 
        {
            Contact_trigger_cntroller_switch.beforedelete(Trigger.New,Trigger.Old,Trigger.Newmap,Trigger.Oldmap);
        }
        when AFTER_INSERT
        {
            list<contact> list_of_new_contact = new list<contact>();
            map<id,contact> new_map_of_contact = new map<id,contact>();
            for(contact current_contact : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_contact.contains(current_contact.id)) 
                {
                    list_of_new_contact.add(current_contact);
                    new_map_of_contact.put(current_contact.id,current_contact);
                    RecursiveTriggerHandler.set_of_new_contact.add(current_contact.id);
                }
            }
            if(!list_of_new_contact.isempty()) 
            {
                Contact_trigger_cntroller_switch.afterInsert(list_of_new_contact,Trigger.Old,new_map_of_contact,Trigger.Oldmap);
            }
        } 
        when AFTER_UPDATE 
        {
            list<contact> list_of_new_contact = new list<contact>();
            map<id,contact> new_map_of_contact = new map<id,contact>();
            for(contact current_contact : trigger.new) 
            {
                if(!RecursiveTriggerHandler.set_of_new_contact_after_update.contains(current_contact.id) 
                  && current_contact.Marketing_Suppression_Trigger__c == Trigger.Oldmap.get(current_contact.id).Marketing_Suppression_Trigger__c) 
                {
                   
                    list_of_new_contact.add(current_contact);
                    new_map_of_contact.put(current_contact.id,current_contact);
                    RecursiveTriggerHandler.set_of_new_contact_after_update.add(current_contact.id);
                }
            }
            if(!list_of_new_contact.isempty()) 
            {
                Contact_trigger_cntroller_switch.afterUpdate(list_of_new_contact,Trigger.Old,new_map_of_contact,Trigger.Oldmap);
            }
            
        }
        when else 
        {
    
        }
    }
}