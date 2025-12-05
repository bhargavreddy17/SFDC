global class Batch_for_Case_feed implements Schedulable,
Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        datetime d = system.today().addDays(-4);
        String dtstring = d.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\''); 
        return Database.getQueryLocator(
            'SELECT Id,IsClosed,LastModifiedDate,Status FROM Case where IsClosed =false' // and CreatedDate <'+dtstring+'
        );
    }
    global void execute(Database.BatchableContext bc, List<Case> scope){
        List<Case> List_Case =New List<Case>();
        map<Id,DateTime> map_of_caseFeed_date =new map<Id,DateTime>();
        list<AggregateResult> caseFeed_list =[SELECT ParentId,max(CreatedDate) latestdate FROM CaseFeed where ParentId in:scope group by ParentId];
        list<AggregateResult> feedcomment_list =[SELECT max(CreatedDate) latestdate,ParentId FROM FeedComment where ParentId in:scope group by ParentId];
        for(AggregateResult aggr:caseFeed_list){
            map_of_caseFeed_date.put((Id)aggr.get('ParentId'),(DateTime)aggr.get('latestdate'));
        }
        for(AggregateResult aggr:feedcomment_list){
            if(map_of_caseFeed_date.get((Id)aggr.get('ParentId'))<(DateTime)aggr.get('latestdate')){
            	map_of_caseFeed_date.put((Id)aggr.get('ParentId'),(DateTime)aggr.get('latestdate'));
            }
        }
        for(Case case_loop_obj:scope){
            Case case_obj =New Case();
            case_obj.id=case_loop_obj.id;
            case_obj.LastModifiedDateActivity__c=map_of_caseFeed_date.get(case_loop_obj.id);
            List_Case.add(case_obj);
            system.debug('case_obj'+case_obj);
        }
        Update List_Case;
    }    
    global void finish(Database.BatchableContext bc){
        
    } 
    global void execute(SchedulableContext scon) {
        Database.executeBatch(new Batch_for_Case_feed(),200);
    }
}