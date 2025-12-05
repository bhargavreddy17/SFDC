trigger Opportunity_Services_trigger on Opportunity_Services__c (before update, after update,before insert,after insert,before delete) {
    switch on Trigger.operationType 
    {  
        when BEFORE_INSERT 
        {
           
           
            {
                Opportunity_Services_trigger_controller.beforeInsert(Trigger.new,Trigger.newMap,Trigger.Old,Trigger.Oldmap);
            }
        }
        when AFTER_UPDATE 
        {
          
            {
                RecursiveTriggerHandler.isFirstTime = false;
                Opportunity_Services_trigger_controller.afterUpdate(Trigger.new,Trigger.newMap,Trigger.Old,Trigger.Oldmap);
            }
        }
        when BEFORE_UPDATE 
        {
            
            RecursiveTriggerHandler.isFirstTime = false;
            Opportunity_Services_trigger_controller.beforeUpdate(Trigger.new,Trigger.newMap,Trigger.Old,Trigger.Oldmap);                        
        }

                
    }
}