trigger Account on Account (before delete , after delete , before insert ,after insert ,
                            before update,after update) 
{
    if(skipTriggers.skipAccountTriggerFromBrokerbin || RecursiveTriggerHandler.skip_all_account_trigger
      || label.contact_trigger_switch =='true'){
        return;
    }
    
    if(trigger.isbefore){
        if(trigger.isInsert){
            AccountTriggerCOntroller.phone_format(trigger.new);
            AccountTriggerCOntroller.GenerateWFHCode(trigger.new);
            AccountTriggerCOntroller.account_portal_access_to_upstream_type(trigger.new);
            account_last_created_record.Delete_user_and_date_when_suppression_null(Trigger.New,Trigger.Oldmap);
            //                 account_last_created_record.supression_date_update_insert(Trigger.New);
        }
        if(trigger.isUpdate){
            AccountTriggerCOntroller.phone_format(trigger.new);
            AccountTriggerCOntroller.updateGenerateWFHCode(trigger.new,trigger.oldmap);
            AccountTriggerCOntroller.account_portal_access_to_upstream_type(trigger.new);
            account_last_created_record.Delete_user_and_date_when_suppression_null(Trigger.New,Trigger.Oldmap);
            account_last_created_record.supression_date_update_update(Trigger.New,Trigger.oldmap);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            account_last_created_record.update_portal_for_account(Trigger.New,Trigger.Oldmap,'insert');
            //  AccountTriggerCOntroller.eventtest(Trigger.New);
        }
        
        if (Trigger.isUpdate) {
            account_last_created_record.update_portal_for_account(Trigger.New,Trigger.Oldmap,'update');
            //  AccountTriggerCOntroller.eventtest(Trigger.New);
            //                        Account accObj = Trigger.New[0];
            //                        if(accObj.CustomerPortalAccess__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
            //                           SendAccountinfotoPortal.SendAccountinfotoPortal(accObj.id, accObj.OwnerId, accObj.Name);              
            //                        }
        }
        
    }
    
}