global class SFDC2Portal_entity_count_Batch implements Database.Batchable<sObject>,Database.AllowsCallouts {
    global Database.QueryLocator start(Database.BatchableContext BC) {      
        String query = 'SELECT Id, Name FROM Account where CustomerPortalAccess__c =true';
        return Database.getQueryLocator(query);
    }     
    global void execute(Database.BatchableContext BC, List<Account> accList) {        
       List<Id> accId =New List<Id>();
        for(Account acc : accList) {        
           accId.add(acc.id);
        }
        SFDC2Portal_entity_count.Account_Entity(accId);         
    }     
    global void finish(Database.BatchableContext BC) {
    }
}