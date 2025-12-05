trigger CaseComment_trigger on CaseComment (After insert,after Update) {
    for(CaseComment ccs:trigger.new){ 
        system.debug(ccs);
        if(trigger.isInsert){
            if(ccs.CommentBody.contains('[To Portal]')){
                portalUpdateIntegration.sendDatatoPortal(ccs.Id,'Insert');
            }
        }else if(trigger.isUpdate){
            if(ccs.CommentBody.contains('[To Portal]')){
                portalUpdateIntegration.sendDatatoPortal(ccs.Id,'Update');
            }
        }
    }
}