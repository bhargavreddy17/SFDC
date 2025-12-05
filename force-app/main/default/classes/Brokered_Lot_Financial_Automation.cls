global class Brokered_Lot_Financial_Automation implements Schedulable,
    Database.Batchable<sObject> { 
  
  
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        system.debug('inside start');
        set<id> lot_set = new set<id>();
        lot_set.add('0122E000001A1pmQAC');
      
        Date myDate =system.today();
        
        String query = 'SELECT Id,RecordTypeID,New_Settlement_Amount__c,Pickup_Date__c,isSettled__c,Is_Placeholder__c,Actual_Price_to_Downstream__c,Ship_To__c,Account__c,Posted_Date__c,PO_No__c from lot__c where RecordTypeId in:lot_set AND Pickup_Date__c =:myDate';
        system.debug('at query'+query);
        return Database.getQueryLocator(query);
    }
   global void execute(Database.BatchableContext BC, List<lot__c> lotList) {
       system.debug('my list '+lotlist);
         
       Brokered_Lot_Automation_Controller.create_lot_financial(lotList);
               
          }
        
     global void finish(Database.BatchableContext BC) {
           
    }
        
        global void execute(SchedulableContext scon) {
            Database.executeBatch(new Brokered_Lot_Financial_Automation()); 
        }
}