public class asset_new_location {
    @AuraEnabled
    public static list<Asset__c> get_asset(string asst_name){
        
        list<Asset__c> asset_list=[select id,name,LocationName__c,Serial_Number__c 
        from asset__c where Name like:asst_name];
        String QUERY = 'select id,name,LocationName__c,Serial_Number__c,Asset_Stage__c from asset__c where Id =:asst_name';
        system.debug(Database.query(QUERY));
        return Database.query(QUERY);
    
    } 
    @AuraEnabled
    public static List<Location__c> findloc(String searchKey){
        String key = '%' + searchKey + '%';
        String QUERY = 'Select Id, Name From Location__c Where Id = :key Limit 10';
        return Database.query(QUERY);
    }   
    @AuraEnabled
    public static Integer asset_count(String loctionId){
        list<Asset__c> ast = [Select Id From Asset__c Where Location__c = :loctionId];
        Integer x=ast.size();
        return x;
    }   
    @AuraEnabled
    public static asset_info  update_asset(list<asset__c>assetlist, id locationid){
        list<asset__c> asstupdate = new list<asset__c>();
        list<asset__c> asstupdate1 = new list<asset__c>();
        System.debug(assetlist);
        set<Id> asset_ids = new set<Id>();
        for(asset__c ast:assetlist){
            asset__c astobj = new asset__c();
            astobj.id=ast.Id;
            astobj.Location__c=locationid;
            asstupdate.add(astobj);
            asset_ids.add(ast.Id);
        }
        system.debug(asstupdate);
        Integer x;
        string loc;
        if(asstupdate.size()>0){
            update asstupdate;
         list<Asset__c> ast = [Select Id,Location__r.name From Asset__c Where Location__c = :locationid];
            for(Asset__c astobj:ast){
               loc= astobj.Location__r.name;
            }
         x=ast.size();
        }
        asset_info ast=new asset_info();
        ast.asstcnt=x;
         ast.upadteno=asstupdate.size();
        ast.locatn=loc;
        return ast;
    } 
        public class asset_info{
        @AuraEnabled public integer asstcnt;
        @AuraEnabled public integer upadteno;
        @AuraEnabled public String locatn;
            
    }
    }