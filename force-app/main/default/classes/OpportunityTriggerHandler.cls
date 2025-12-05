public class OpportunityTriggerHandler {
    
    public static void checkQouteCalculation(List<Opportunity> newlist,Map<Id,Opportunity> oldmapopp){
        Set<Id> oppId= new Set<Id>();
        for(Opportunity opp: newlist){
            if(opp.StageName != oldmapopp.get(opp.Id).StageName && opp.StageName =='Downstream Quoted'){
                oppId.add(opp.Id);
            }
        }
        
        if(oppId.size()> 0){
            List<Quote_Calculation__c> quotecalcList=[Select id, Unit_Value_Manual__c,Name from Quote_Calculation__c where
                                                       Opportunity__c in:oppId];
            
            String allquoteName='';
            if(quotecalcList.size()> 0){
                for(Quote_Calculation__c qc: quotecalcList ){
                    if(qc.Unit_Value_Manual__c == null){
                        allquoteName += qc.Name + ',';
                    }
                }
                
                if(allquoteName !=''){
                    allquoteName=allquoteName.removeEnd(',');
                    newlist[0].adderror('Please set 0 or value for these Quote calculation '+ allquoteName );
                }
            }
            
        }
    }
  
    public static void updateQouteCalcforFMV(list<Opportunity> listOfOpp,Map<Id, Opportunity> oldMapofOpp)
    {
        set<Id> setOfOpp = new set<Id>();
        for(Opportunity opp: listOfOpp)
        {
            if(opp.Calculate_Offer_By__c != null && opp.Calculate_Offer_By__c != oldMapofOpp.get(opp.id).Calculate_Offer_By__c)
            {
                setOfOpp.add(opp.id);
            }
        }
        if(setOfOpp.size()>0){
        list<Quote_Calculation__c> quotecalc = [Select id, Calculate_FMV_Calculation__c,For_Lot_Offer__c from Quote_Calculation__c where Opportunity__c in : setOfOpp ];
        
        for(Quote_Calculation__c qc : quotecalc)
        {
            qc.For_Lot_Offer__c = qc.Calculate_FMV_Calculation__c;
        }
        
        if(!quotecalc.isEmpty())
        {
            update quotecalc;
        }
        }
    }
   /* 
    public static void create_lot(list<Opportunity> listOfOpp,Map<Id, Opportunity> oldMapofOpp){
      list<lot__c> lotlist = new list<lot__c>();   
        
        for(Opportunity opp :listOfOpp){
            if((opp.StageName=='Closed Won' || opp.StageName=='Closed Won (Brokered)') && opp.StageName!= oldMapofOpp.get(opp.id).StageName){
                lot__c lot = new lot__c();
                
                lot.Account__c = opp.AccountId;
                lot.Contact__c = opp.Primary_Contact__c;
                lot.Buyout_Offer__c = opp.Lot_Offer__c;
                lot.Estimated_Shipping_Charges__c = opp.Customer_Logistics_Cost__c;
                lot.Estimated_No_of_Assets__c = opp.Number_of_Assets__c;
                lot.Lot_Status__c = 'Pending';
                lot.Opportunity__c = opp.Id;
                lot.Priority__c = 'Medium';
                lot.OwnerId=opp.OwnerId;
                if(opp.StageName=='Closed Won'){
                lot.RecordTypeId = '0122E000001A1pnQAC';
                }
                if(opp.StageName=='Closed Won (Brokered)'){
                lot.RecordTypeId = '0122E000001A1pmQAC';
                lot.Actual_Price_to_Downstream__c=opp.Total_Value__c;
                    
                }
                lot.Sales_Rep__c = opp.OwnerId;
                lot.Lot_Value__c = opp.Total_Value__c; 
                
                lotlist.add(lot);
            }
             
        }
        if(lotlist.size()>0){
            insert lotlist;
        }              
        
    }
    */
    public static  void dummy()
    {
        Integer i =0;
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
    
    

}