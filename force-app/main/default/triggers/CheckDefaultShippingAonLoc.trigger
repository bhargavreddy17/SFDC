Trigger CheckDefaultShippingAonLoc on Location__c (Before insert , Before Update,after update) {
  
    HelperCheckDefaultShippingAonLoc.ShowError(Trigger.New); 
    if (Trigger.isBefore) {
        if (Trigger.isinsert) {
           HelperCheckDefaultShippingAonLoc.update_location_name(Trigger.New);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
           HelperCheckDefaultShippingAonLoc.update_assets_with_salesorder(Trigger.New,Trigger.Oldmap); 
        }
    }
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
           HelperCheckDefaultShippingAonLoc.parent_location_validation(Trigger.New,Trigger.Oldmap);
        //   HelperCheckDefaultShippingAonLoc.update_location_name_on_update(Trigger.New,Trigger.Oldmap); 
        }
    }
    
}