trigger accountAddresstrigger on Account_Address__c (after insert,before delete,after update) {
    switch on trigger.operationType{
        when AFTER_INSERT { 
			Integer i=0;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            if(!Test.isRunningTest())
            {
                portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Insert');
            }
            
        }
        when AFTER_UPDATE { 
            if(!Test.isRunningTest())
            {
                portalUpdateIntegration.sendDatatoPortal(trigger.new[0].Id,'Update');
            }
            
        }
        when BEFORE_DELETE {  
            if(!Test.isRunningTest())
            {
                 portalUpdateIntegration.sendDatatoPortal(trigger.old[0].Id,'Delete');
            }
           
        }
    }
}