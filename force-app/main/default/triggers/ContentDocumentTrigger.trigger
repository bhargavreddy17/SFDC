trigger ContentDocumentTrigger on ContentDocument (before delete) {
    system.debug('I am in ContentDocumentTrigger');
    
    try {
        // Bulkified: Get all ContentDocumentIds
        Set<Id> contentDocIds = new Set<Id>();
        for (ContentDocument cd : trigger.old) {
            contentDocIds.add(cd.Id);
        }
        
        // Query with IN operator (required by Salesforce)
        List<ContentDocumentLink> listOfContentdoclinkId = [
            SELECT Id, ContentDocument.Title, LinkedEntityId
            FROM ContentDocumentLink
            WHERE ContentDocumentId IN :contentDocIds  // Changed to IN
        ];
        
        if (!listOfContentdoclinkId.isEmpty()) {
            ContentdocumentlinkController.deletefile(listOfContentdoclinkId);
        }
        
    } catch (QueryException qe) {
        System.debug('QueryException in ContentDocumentTrigger: ' + qe.getMessage());
    } catch (Exception e) {
        System.debug('General Exception in ContentDocumentTrigger: ' + e.getMessage());
    }
}