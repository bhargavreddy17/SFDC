trigger contentdocumentlinktrigger on ContentDocumentLink (after insert, before delete, after delete, before insert) {
    system.debug('ContentDocumentLink trigger executed');
    
    switch on trigger.operationType {
        when AFTER_INSERT {     
            ContentdocumentlinkController.updateOpportunityField(trigger.new);
            ContentdocumentlinkController.updateInAccount(trigger.new);
        }
    }
}