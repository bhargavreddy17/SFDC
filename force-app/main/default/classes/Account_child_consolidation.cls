public with sharing class Account_child_consolidation {
  
    @AuraEnabled(cacheable=true)
    public static summarised_revenue_and_gp sum_revenue_and_gp(id accid){
        system.debug('1111');
        list<AggregateResult> TotalAcquisitionCost = new list<AggregateResult>( [Select Sum(Gross_Profit__c) TotalGP
                                                                                        , Sum(Revenue__c) TotalSum
                                                                                        FROM Lot__c 
                                                                                        WHERE Account__c =:accid
                                                                                        GROUP BY Account__c]);
   system.debug('22222');
   system.debug(TotalAcquisitionCost);

       
    summarised_revenue_and_gp trgp = new summarised_revenue_and_gp();
    
    for(AggregateResult a :TotalAcquisitionCost){
            trgp.revenue=(decimal) a.get('TotalSum');
            trgp.gp= (decimal) a.get('TotalGP');
          } 
          return trgp;   
        }
    

        public class summarised_revenue_and_gp{
    
            @AuraEnabled public double revenue;
            @AuraEnabled public double gp;
         }  
    }