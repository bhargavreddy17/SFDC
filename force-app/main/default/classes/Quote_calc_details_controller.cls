public class Quote_calc_details_controller {
    @AuraEnabled
    public static quotedetails get_distinct_count(id oppid){
        set<id> category_set = new set<id>();
        quotedetails qot=new quotedetails();
        
        list<AggregateResult> quote_calc_aggregate = [select COUNT(id) unique_count,CategoryConfig__c from Quote_Calculation__c where opportunity__c =:oppid group by CategoryConfig__c];
       
        for(AggregateResult aggr:quote_calc_aggregate){
            category_set.add((string)aggr.get('CategoryConfig__c'));
        }
      
        list<Cat_Subcat_Config__c> list_of_category_config = [select id,name from Cat_Subcat_Config__c 
                                                              where id in:category_set];
        qot.quote_count=(integer)quote_calc_aggregate.size();
        qot.category_list= list_of_category_config;
        
        return qot;
    }
    public class quotedetails{
        
        @AuraEnabled public integer quote_count{get; set;}
        @AuraEnabled public list<Cat_Subcat_Config__c> category_list{get; set;}    
        
        
        
    }
    
    
}