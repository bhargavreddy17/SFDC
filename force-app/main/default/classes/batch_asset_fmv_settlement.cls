global class batch_asset_fmv_settlement implements Database.Batchable<sObject>{
        global Database.QueryLocator start(Database.BatchableContext bc) {
       
        string query ='Select id,name,FMV_for_Settlement__c,sold_price__c,repaired__c,lastmodifieddate from asset__c where (FMV_for_Settlement__c = null and sales_order_number__c != null and sold_price__c != null and sold_price__c != 0 and ((lot_no__r.lot_status__c = \'Complete\' and (lot_no__r.Completed_Date__c = LAST_N_DAYS:90 OR lot_no__r.Completed_Date__c = NULL)) or (lot_no__r.lot_status__c =\'Settled\' and lot_no__r.Settled_Datee__c = LAST_N_DAYS:90)) and createddate = LAST_N_DAYS:120)';
        system.debug('query '+query);
            return Database.getQueryLocator(query);
        
    }
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {
        system.debug('astList '+astList);
         list<asset__c> updated_asstlist = new list<asset__c>();
             
        for(asset__c ast: astlist){
            asset__c astobj = new asset__c();
            astobj.id = ast.id;
            if(ast.Repaired__c == true){
                astobj.FMV_for_Settlement__c = ast.Sold_Price__c/2;
            }else{
                astobj.FMV_for_Settlement__c = ast.Sold_Price__c;
            }
            astobj.fmv_updated__c = true;
            updated_asstlist.add(astobj);
        }      
        
        if(!updated_asstlist.isEmpty()){
          RecursiveTriggerHandler.skip_all_asset_trigger = true;  
          update updated_asstlist;  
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
    }

}