trigger Attachment_trigger on Attachment (After insert) {
 switch on trigger.operationType{
        when AFTER_INSERT {     
           Attachment_trigger_cntrl.after_insert(trigger.new);
        }
 }
}