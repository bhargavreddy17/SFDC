public with sharing class create_lot_financial_manual_cntrl {
   
    @AuraEnabled
    public static list<lot__c> Get_lot_details(id lotid){
        try {
        
        list<lot__C> lot_list = [select Id,Name,Account__c,RecordTypeId,RecordTypeName__c from Lot__c where id =:lotid];
        return lot_list;    
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static string create_lot_financial(string type,id lotid,id accntid,decimal amount,date pickup_date,string PO_number,string LF_notes){
        try {
           list<Lot_Financial_Item__c> financialItemList= new list<Lot_Financial_Item__c>(); 
    /*       
           list<Lot_Financial__c> existing_financial = [select id from Lot_Financial__c 
                                                         where Account__c =:accntid 
                                                         AND Lot_No__c =:lotid];
           if(existing_financial.size()>0){
              return 'Existing';
           }                                              
    */
           system.debug('LF_notes '+LF_notes);
           list<Lot_Financial__c> lot_finanicial_list = new list<Lot_Financial__c>();
            Lot_Financial__c LF = new Lot_Financial__c();
            LF.Type__c = type;
            LF.Lot_No__c = lotid;
            LF.Account__c = accntid;
            LF.LF_Date__c = pickup_date;
            LF.Manual__c = true;
            LF.PO_No__c = PO_number;
            LF.Lot_Financial_Notes__c = LF_notes;
            LF.LotAdjustmentTo__c = 'Manual Adjusted';
            lot_finanicial_list.add(LF);
            
            insert lot_finanicial_list;
            financialItemList = create_lot_financial_item(lot_finanicial_list,amount);
            insert financialItemList;
            update_lot_third_party_services(lotid);
            return 'success';
              
            
        } catch (Exception e) {
            system.debug('Exception'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
          
        }
    }

    private static list<Lot_Financial_Item__c> create_lot_financial_item(list<Lot_Financial__c> lot_fiinanicial_list,decimal LF_amount){

        system.debug('inside my private item method');
        
        list<Lot_Financial_Item__c> financialItemList= new list<Lot_Financial_Item__c>();

        for(Lot_Financial__c lotfindata: lot_fiinanicial_list){
            Lot_Financial_Item__c financialItem = new Lot_Financial_Item__c();
            financialItem.Lot_Financial__c = lotfindata.Id ;
            financialItem.Quantity__c = 1;
            financialItem.Lot_Services__c = 'Lot Commercial - Manual Adjusted' ;
            financialItem.Unit_Price__c = LF_amount;

            financialItemList.add(financialItem);

           }
           return financialItemList; 

}

   private static void update_lot_third_party_services(id lot_number){
    list<lot__c> lot_list = new list<lot__c>();
    list<AggregateResult>  aggregate_lot_financial = [select sum(Total_Amount__c) total_sum
                                                      from Lot_Financial__c 
                                                      where Lot_No__c =:lot_number
                                                      AND Manual__c = true And Type__c='Purchase Order'];

    for(AggregateResult aggr:aggregate_lot_financial){
        lot__c lotObj = new lot__c();
        lotObj.id = lot_number;
        lotObj.Other_Third_Party_Services__c = (decimal)aggr.get('total_sum');
        lot_list.add(lotObj);
    }                                                  
    if(lot_list.size()>0){
      update lot_list;
    }
    
   }
}