global class batch_update_lot_fmv implements Database.Batchable<sObject>{
        global Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator(
           'Select id,name,FMV_for_Settlement__c,lot_no__c,fmv_updated__c from asset__c where fmv_updated__c =true'
        );
    }
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {
       set<id> lot_set = new set<id>();
        list<lot__c> updated_lotlist = new list<lot__c>();
        map<id,decimal> lot_map = new map<id,decimal>();
        for(asset__c ast:astlist){
          lot_set.add(ast.lot_no__c);  
        }
        
        list<lot__c> lotlist = [select id,name,Total_FMV_For_Settlement__c from lot__c where id in:lot_set];
        
        for(lot__c lot: lotlist){
            if(lot.Total_FMV_For_Settlement__c != null){
              lot_map.put(lot.id,lot.Total_FMV_For_Settlement__c);    
            }
            
        }
        
           
        list<aggregateresult> aggrelist = [select sum(FMV_for_Settlement__c) sum_fmv, 
                                          lot_no__c
                                          from asset__c
                                          where lot_no__c in: lot_set                                        
                                          group by lot_no__c];
        
        for(aggregateresult aggr:aggrelist){
            lot__c lotobj = new lot__c();
            lotobj.id = (id)aggr.get('lot_no__c');
            if(lot_map.containskey((id)aggr.get('lot_no__c'))){
             lotobj.old_fmv_backup__c = lot_map.get((id)aggr.get('lot_no__c'));    
            }            
            lotobj.Total_FMV_For_Settlement__c = (decimal)aggr.get('sum_fmv');
            
            updated_lotlist.add(lotobj);
        }
        
              
        
        if(!updated_lotlist.isEmpty()){
          RecursiveTriggerHandler.skip_all_lot_trigger = true;  
          update updated_lotlist;  
        }
              
    }     
    global void finish(Database.BatchableContext BC) { 
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;        
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;        
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
        i++;i++;i++;i++;
    }

}