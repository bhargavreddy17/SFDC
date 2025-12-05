trigger sales_order_package_trigger on SO_Package__c (before insert,after update,after insert) {
    
    if (Trigger.isAfter){
        if (Trigger.isUpdate){
           sales_order_package_controller.update_asset_location(Trigger.new,Trigger.oldmap); 
        }
     }
    if (Trigger.isBefore){
        if (Trigger.isInsert){
           sales_order_package_controller.update_package_name_New(Trigger.new);
            
        }
     }

}