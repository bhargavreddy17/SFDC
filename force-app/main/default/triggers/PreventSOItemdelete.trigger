/*** 
Trigger:                  Purpose ::  
Object :                       Action ::          Classs:PreventSOItemdeleteCntrl
* **/
Trigger PreventSOItemdelete on Sales_Order_Item__c (before delete , after delete , before insert ,after insert ,
                                                    before update,after update , after undelete)
{
    if (Trigger.isbefore) {
        if (Trigger.isdelete) {
            PreventSOItemdeleteCntrl.BeforedeteleSOitem(trigger.old);
        }
        if(Trigger.isInsert){
            
        }
        if(Trigger.isupdate){
        }
    }
    
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            PreventSOItemdeleteCntrl.CalculateRevenue(Trigger.New);
        }
        if (Trigger.isUpdate) {
            PreventSOItemdeleteCntrl.RoolupAmountfromSOItem(Trigger.New);
            //  PreventSOItemdeleteCntrl.CalcRevOldNewvCompare(Trigger.New ,Trigger.oldMap);
        }
        if (Trigger.isDelete) {
        }
        if (Trigger.isunDelete) {
            PreventSOItemdeleteCntrl.CalculateRevenue(Trigger.New);
        }
    }   
    
    
}