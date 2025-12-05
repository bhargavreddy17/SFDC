trigger commisionSalesRepTrigger on CommissionSalesRep__c (before update) {
    if(trigger.isbefore ){
        if(trigger.isUpdate){
            commisionSalesRepController.commisionCheckBoxCheck(trigger.new,trigger.oldmap);
        }
    }
}