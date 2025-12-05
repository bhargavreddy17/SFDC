global class BatchCreateCommision implements Schedulable,
    Database.Batchable<sObject> {
	Map<Id,CommissionSalesRep__c> CommisionlistforThisMonth= new Map<Id,CommissionSalesRep__c>();
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
       
        return Database.getQueryLocator(
            'Select id,IsSalesRep__c,Name from user where IsSalesRep__c=true and isActive= true '
        );
    }
    global void execute(Database.BatchableContext bc, List<user> scope){
         CommisionlistforThisMonth=CommisionlistforThisMonth();
		list<CommissionSalesRep__c> listtoCreate= new list<CommissionSalesRep__c>();
         system.debug('scope ' + scope.size());
        for(User user:scope){
            if(!CommisionlistforThisMonth.containsKey(user.Id))
            {
               listtoCreate.add(new CommissionSalesRep__c(Name=user.Name+' - '+System.now().format('MMM')+' '+System.now().year() ,Associated_User__c=user.id,Commision_Month__c= System.today()));
            }
        }
        system.debug('listtoCreate' + listtoCreate.size());
        if(listtoCreate.size()> 0){
            insert listtoCreate;
        }
        
    }    
    global void finish(Database.BatchableContext bc){

    } 
        
        global void execute(SchedulableContext scon) {
            Database.executeBatch(new BatchCreateCommision(),10);
        }
        
        private static Map<Id,CommissionSalesRep__c> CommisionlistforThisMonth(){
            Map<Id,CommissionSalesRep__c> mapOfCommision= new Map<Id,CommissionSalesRep__c>();
            for(CommissionSalesRep__c cs: [Select id ,Associated_User__c,CommisionPaid__c,SumOfAssetSoldPrice__c,SumOfLotFinancials__c from CommissionSalesRep__c
                                           where CreatedDate= THIS_MONTH ]){
                                               mapOfCommision.put(cs.Associated_User__c,cs )  ;
                                           }
            return mapOfCommision;
        }
}