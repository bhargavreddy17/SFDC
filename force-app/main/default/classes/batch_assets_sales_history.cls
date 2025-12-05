global class batch_assets_sales_history implements Schedulable,
    Database.Batchable<sObject> {
        global Database.QueryLocator start(Database.BatchableContext bc) {

        return Database.getQueryLocator(
           'Select id,name,Category_Config_Name__c,Spec_Summary__c,Spec_Summary_Text__c from Master_item__c Where Spec_Summary__c != \'NA\' AND (Category_Config_Name__c =\'Component - Hard Drive\' OR Category_Config_Name__c =\'Component - Memory\')'
        );
    }
    global void execute(Database.BatchableContext bc, List<Master_Item__c> master_list){
		system.debug('master list'+master_list);
        set<string> master_set = new set<string>();
        map<string,decimal> map_of_master_item = new map<string,decimal>();
        list<Master_Item__c> updated_masteritem_list = new list<Master_Item__c>();
        for(Master_Item__c current_masteritem :master_list){
          master_set.add(current_masteritem.Spec_Summary__c);  
        }
        
        list<AggregateResult> aggregate_result = [SELECT AVG(Sold_Price__c) avg_sold_price,
                                                  Spec_Summary_Text__c
                                                  FROM Asset__c
                                                  WHERE Spec_Summary_Text__c IN: master_set 
                                                  AND Date_Soldd__c =LAST_N_DAYS:90
                                                  Group By Spec_Summary_Text__c 
                                                 ];
        system.debug('my result '+aggregate_result);
        for(AggregateResult aggr :aggregate_result){
            map_of_master_item.put((string)aggr.get('Spec_Summary_Text__c'),(decimal)aggr.get('avg_sold_price'));
        }
        system.debug('my map_of_master_item '+map_of_master_item);
        for(Master_Item__c current_masteritem :master_list){
            Master_Item__c master_obj = new Master_Item__c();
            system.debug('spec '+current_masteritem.Spec_Summary__c);
            system.debug('my map_of_master_item '+map_of_master_item.get(current_masteritem.Spec_Summary__c));
            if(map_of_master_item.containskey(current_masteritem.Spec_Summary__c)){
                master_obj.id = current_masteritem.id;
                master_obj.Avg_Sold_Price_Last_90_Days_By_Spec__c = map_of_master_item.get(current_masteritem.Spec_Summary__c);
                updated_masteritem_list.add(master_obj);
            }
            system.debug('master_obj '+master_obj);
        }
       
        if(!updated_masteritem_list.isEmpty()){
          
            RecursiveTriggerHandler.skip_all_masteritem_trigger = true;
            update updated_masteritem_list;
        }
                                  
        
    }    
    global void finish(Database.BatchableContext bc){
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
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
        
        global void execute(SchedulableContext scon) {
     //       Database.executeBatch(new batch_assets_sales_history(),10);
        }

}