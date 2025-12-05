trigger masterItemSKUTrigger on Master_Item_SKU__c (after insert,after update, before insert,before update) {
	
    if(trigger.isBefore){
        if(trigger.isInsert){
            masterItemSKUController.GenerateSKUAsset(trigger.new);
        }
        if(trigger.isUpdate){
            masterItemSKUController.GenerateSKUAsset(trigger.new);
        }
    }
    
    if(trigger.isAfter){
         if(trigger.isInsert){
            //Call all afterInsertMethod
        }
        if(trigger.isUpdate){
            masterItemSKUController.afterUpdateMethod(trigger.new,trigger.Oldmap);
        }
    }
}