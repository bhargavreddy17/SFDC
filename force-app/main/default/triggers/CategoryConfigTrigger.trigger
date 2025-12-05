trigger CategoryConfigTrigger on Cat_Subcat_Config__c (before insert, before update,after insert,after update) {

    if(trigger.isBefore){
        CategoryConfigTriggerHandler.checkForDuplicates(trigger.new, trigger.oldMap);
        
        if(trigger.isUpdate){
            CategoryConfigTriggerHandler.verifyRelatedMasterItems(trigger.new, trigger.oldMap);
        }
    }
    
    if(trigger.isAfter){
        if(trigger.isInsert){
            CategoryConfigTriggerHandler.sendConfigToMagentoonCreate(trigger.new);
        }
        if(trigger.isUpdate){
            CategoryConfigTriggerHandler.sendConfigToMagento(trigger.new,trigger.oldMap);
        }
    }
    
}