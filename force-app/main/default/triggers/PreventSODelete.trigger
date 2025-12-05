/*** 
   Trigger:                  Purpose ::  
Object :                       Action ::          Classs:PreventSOItemdeleteCntrl
EMP :: 1100
* **/
Trigger PreventSODelete on Sales_Order__c (Before delete,after insert,after update,before update) {
    if(label.salesorder_trigger_switch=='True'){
        return;
    }
if(Trigger.isBefore && Trigger.isDelete){
    PreventSODeletecntrl.PreventSODelete(Trigger.old);
}
    
    if(Trigger.isBefore && Trigger.isUpdate){
        PreventSODeletecntrl.soldpriceupdate(Trigger.New);
   
    }
    if (Trigger.isAfter){
        if (Trigger.isInsert){
            PreventSODeletecntrl.update_total_sold_value(Trigger.new);
     //       SalesOrderAssetsCntrl.update_asset_location(Trigger.new);
        }
        if (Trigger.isUpdate){
            if(RecursiveTriggerHandler.isFirstTime)
            {
                RecursiveTriggerHandler.isFirstTime = false;
             PreventSODeletecntrl.update_total_sold_value(Trigger.new);
            }
               //SalesOrderAssetsCntrl.update_stage(Trigger.new,Trigger.OldMap);
               PreventSODeletecntrl.update_sopackage_stage(Trigger.new);
               PreventSODeletecntrl.sales_order_package_details(Trigger.new,Trigger.Oldmap);
         //   PreventSODeletecntrl.update_asset_stage(Trigger.New,Trigger.oldMap);
        }
    }

}