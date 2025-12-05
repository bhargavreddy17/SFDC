/*
*********************************************************
Apex Class Name    : InactiveUserReassignBatch
Created Date       : April 30, 2025
@description       : This class used for Inactivate Users Account and Contact to Default User
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   30-04-2025	Pradeep Barla							Initial Version
*********************************************************
*/
global class InactiveUserReassignBatch implements Database.Batchable<SObject>, Database.stateful{
    
   private String query;
    private String objectType;
    public Integer recordCount = 0;
    private static Boolean isAccountBatchFinished = false;
    private Set<Id> inactiveUserIds = new Set<Id>();
    
    global InactiveUserReassignBatch(String objectType) {
        if (objectType != 'Account' && objectType != 'Contact') {
            throw new IllegalArgumentException('Unsupported objectType: ' + objectType);
        }
        this.objectType = objectType;

        // Get all inactive users
        for (User u : [SELECT Id FROM User WHERE IsActive = false]) {
            inactiveUserIds.add(u.Id);
        }
        System.debug('Inactive User IDs: ' + inactiveUserIds.size());

        if (!inactiveUserIds.isEmpty()) {
            List<String> idStrings = new List<String>();
            for (Id uid : inactiveUserIds) {
                idStrings.add('\'' + String.valueOf(uid) + '\'');
            }
            String idListString = String.join(idStrings, ',');
            
            if (objectType == 'Account') {
                this.query = 'SELECT Id, OwnerId FROM Account WHERE OwnerId IN (' + idListString + ')';
            } else if (objectType == 'Contact') {
                this.query = 'SELECT Id, OwnerId FROM Contact WHERE OwnerId IN (' + idListString + ')';
            }
        } else {
            this.query = null;
        }
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {
        if (query == null) {
            return Database.getQueryLocator('SELECT Id FROM ' + objectType + ' WHERE Id = null');
        }
        Integer recordCount = Database.countQuery('SELECT COUNT() FROM ' + objectType + ' WHERE OwnerId IN :inactiveUserIds');
        System.debug('Total records expected: ' + recordCount);
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<SObject> records) {
 		qouteIntegrationServiceClass.sentFromQouteIntegration =true;
        Id defaultUserId = Label.DefaultUserId;
 
        for (SObject record : records) {
            record.put('OwnerId', defaultUserId);
        }
          
        if (!records.isEmpty()) {
        try {
            update records;
            recordCount += records.size();
        } catch (Exception e) {
            System.debug('Update failed for batch: ' + e.getMessage());
        }
    }
}
    global void finish(Database.BatchableContext bc) {
        System.debug(objectType + ' records reassigned: ' + recordCount);
        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems FROM AsyncApexJob WHERE Id = :bc.getJobId()];
        System.debug('Job Details: ' + job);
        if(recordCount >0){
        if (objectType == 'Account' && !isAccountBatchFinished) {
            isAccountBatchFinished = true;
            System.debug('Account batch finished. Starting Contact batch...');
            Database.executeBatch(new InactiveUserReassignBatch('Contact'), 200);
        } else if (objectType == 'Contact') {
            System.debug('Contact batch finished.');
        }
    }
}
}