trigger ContentVersionTrigger on ContentVersion (after insert,after update, before delete, after delete) {
    
    if(trigger.isInsert || trigger.isUpdate ){
        Set<Id> allQouteId= new Set<Id>();
        for(ContentVersion cv: trigger.new){
            if(cv.filetype!='SNOTE'){
                allQouteId.add(cv.Id);
            }
        } 
        if(allQouteId.size()>0){
            ContentVersionController.sendQouteToOtherSystem(allQouteId);
        }
        
    }
}