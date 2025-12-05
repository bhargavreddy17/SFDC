trigger Contracts on Contract__c (before insert ,after insert ,
                                  before update,after update,after delete) {
                                      
   if (Trigger.isbefore) { 
        if (Trigger.isInsert) {
    		 ContractTrigger_cntrl.contractname(Trigger.New);
            ContractTrigger_cntrl.markupvalidation(Trigger.New); 
        }
        if (Trigger.isUpdate) {
    		 ContractTrigger_cntrl.contractname(Trigger.New);
            ContractTrigger_cntrl.markupvalidation(Trigger.New); 
        }    
    }    
                                      
                                      if (Trigger.isAfter) {
                                          if (Trigger.isInsert) {
                                          	if(!test.isRunningTest())
                                          	{
                                              portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Insert');
                                          	}
                                          }
                                          if (Trigger.isUpdate) {
                                              if(!test.isRunningTest())
                                              {
                                                  portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Update');
                                              }
                                              
                                          }
                                          if (Trigger.isDelete) {
                                              if(!test.isRunningTest())
                                              {
                                                  portalUpdateIntegration.sendDatatoPortal(trigger.old[0].Id,'Delete');
                                              }
                                              
                                          } 
                                      }
                                      
                                      
                                  }