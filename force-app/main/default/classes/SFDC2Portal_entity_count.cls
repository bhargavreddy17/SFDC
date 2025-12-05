public class SFDC2Portal_entity_count {
    @AuraEnabled
    public static Id executeBatchJob(){
        Id batchJobId = Database.executeBatch(new SFDC2Portal_entity_count_Batch(),10);
        return batchJobId;
    }
    @AuraEnabled
    public static void Account_Entity(list<Id> acclist){
     /*   List<Account> accId=[SELECT Id, Name FROM Account where CustomerPortalAccess__c =true];
        List<Id>  acclist =New List<Id>();
        for(Account acc : accId) {        
           acclist.add(acc.id);
        } */
       // recordWrap rcd =new recordWrap();
        map<id,recordWrapmap> map_to_portal =new map<id,recordWrapmap>();
        list<AggregateResult> Asslist =new list<AggregateResult>();
        list<AggregateResult> lotlist =new list<AggregateResult>();
        list<AggregateResult> data_destructuion_list =new list<AggregateResult>();
        list<AggregateResult> thirdparty_list =new list<AggregateResult>();
        list<AggregateResult> lot_services_list =new list<AggregateResult>();
     //   lotlist =[Select Count(id) datacount,sum(DataDestructionCount__c) lotdatadestruction_count, Account__c AccountId
     //             							From Lot__c 
     //             							where Account__c =:acclist
     //             							Group by Account__c];
        for(AggregateResult current_account:[Select Count(id) datacount,sum(DataDestructionCount__c) lotdatadestruction_count, Account__c AccountId
                  							From Lot__c 
                  							where Account__c =:acclist
                  							Group by Account__c]){
            recordWrapmap rcdmap =new recordWrapmap();
            rcdmap.account_Id =(id)current_account.get('AccountId');
            rcdmap.lot_count =(integer)current_account.get('datacount');
            map_to_portal.put((id)current_account.get('AccountId'),rcdmap);
        }
     //   Asslist =[Select Count(id) datacount,max(AccountID__c) AccountId
     //             							From Asset__c 
      //            							where AccountID__c =:acclist 
      //            							Group by Lot_No__r.Account__c];
        for(AggregateResult current_account:[Select Count(id) datacount,max(AccountID__c) AccountId
                  							From Asset__c 
                  							where AccountID__c =:acclist 
                                             Group by Lot_No__r.Account__c]){
            recordWrapmap rcdmap =new recordWrapmap();
            rcdmap.account_Id =(id)current_account.get('AccountId');
            rcdmap.asset_count =(integer)current_account.get('datacount');
            rcdmap.lot_count =map_to_portal.get((id)current_account.get('AccountId')).lot_count;
            map_to_portal.put((id)current_account.get('AccountId'),rcdmap);
        }
        
       // data_destructuion_list =[select count(id) datacount,Lot_No__r.account__c AccountId
       //                          from Asset_Data_Destruction__c
       //                         where Lot_No__r.account__c =:acclist
       //                         group by Lot_No__r.account__c ];
        for(AggregateResult current_account:[select count(id) datacount,Lot_No__r.account__c AccountId
                                 from Asset_Data_Destruction__c
                                where Lot_No__r.account__c =:acclist
                                group by Lot_No__r.account__c ]){
            recordWrapmap rcdmap =new recordWrapmap();
            rcdmap.account_Id =(id)current_account.get('AccountId');
            rcdmap.data_destructions_count =(integer)current_account.get('datacount');
            rcdmap.lot_count =map_to_portal.get((id)current_account.get('AccountId')).lot_count;
            rcdmap.asset_count =map_to_portal.get((id)current_account.get('AccountId')).asset_count;
            map_to_portal.put((id)current_account.get('AccountId'),rcdmap);
        }
      //  thirdparty_list =[select count(id) datacount, Lot_No__r.account__c AccountId 
      //                    from Third_Party_COD__c
      //                   where Lot_No__r.account__c =:acclist
      //                   group by Lot_No__r.account__c];
        for(AggregateResult current_account:[select count(id) datacount, Lot_No__r.account__c AccountId 
                          from Third_Party_COD__c
                         where Lot_No__r.account__c =:acclist
                         group by Lot_No__r.account__c]){
            recordWrapmap rcdmap =new recordWrapmap();
            rcdmap.account_Id =(id)current_account.get('AccountId');
            rcdmap.third_party_count = (integer)current_account.get('datacount');
            rcdmap.lot_count =map_to_portal.get((id)current_account.get('AccountId')).lot_count;
            rcdmap.asset_count =map_to_portal.get((id)current_account.get('AccountId')).asset_count;
            rcdmap.data_destructions_count =map_to_portal.get((id)current_account.get('AccountId')).data_destructions_count;
            map_to_portal.put((id)current_account.get('AccountId'),rcdmap);
        }
        
        for(AggregateResult current_account:[select count(id) datacount, Lot_Services__r.account__c AccountId 
                          from Lot_Service__c
                         where Lot_Services__r.Account__c =:acclist
                         group by Lot_Services__r.Account__c]){
 			recordWrapmap rcdmap =new recordWrapmap();
            rcdmap.account_Id =(id)current_account.get('AccountId');
            rcdmap.lot_services_count = (integer)current_account.get('datacount');
            rcdmap.lot_count =map_to_portal.get((id)current_account.get('AccountId')).lot_count;
            rcdmap.asset_count =map_to_portal.get((id)current_account.get('AccountId')).asset_count;
            rcdmap.data_destructions_count =map_to_portal.get((id)current_account.get('AccountId')).data_destructions_count;
            map_to_portal.put((id)current_account.get('AccountId'),rcdmap);
                             
           }
   /*     if(Asslist.size()>0){
            rcd.Asset_List=Asslist;
        }
        if(lotlist.size()>0){
            rcd.Lot_List=lotlist;
        }
        if(data_destructuion_list.size()>0){
            rcd.data_destructions_list=data_destructuion_list;
        }
        if(thirdparty_list.size()>0){
            rcd.third_party_list=thirdparty_list;
        } */
        if(map_to_portal.values()!=null){
            system.debug(map_to_portal.values());
        	AccountRelated2Portal(map_to_portal.values());
            AccountRelated2Portal_new(map_to_portal.values());
        }
    }
 //   public class recordWrap{
  //      public list<AggregateResult> Asset_List{get;set;}
  //      public list<AggregateResult> Lot_List{get;set;}
  //      public list<AggregateResult> data_destructions_list{get;set;}
  //      public list<AggregateResult> third_party_list{get;set;} 
 //  }
 public class recordWrapmap{
        public string account_Id{get;set;}
     	public integer lot_count{get;set;}
        public Integer asset_count{get;set;}
        public integer data_destructions_count{get;set;}
        public integer third_party_count{get;set;}
     	public integer lot_services_count{get;set;}
    }    
        
    public static void AccountRelated2Portal(list<recordWrapmap> rcd){
        system.debug('Test--');
        string  jsonforQouteRecords=Json.serialize(rcd);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        //request.setEndpoint('https://portal.availrecovery.com/api/portalsfdcmatch');
        request.setEndpoint(label.Sfdc2portal_entity_count);
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug('label.Availrecovery_Link  - ');
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug('Response-'+response.getBody());
        } else {
            System.debug('Failing');
        }
        
    }
    public static void AccountRelated2Portal_new(list<recordWrapmap> rcd){
        system.debug('Test--');
        string  jsonforQouteRecords=Json.serialize(rcd);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        //request.setEndpoint('https://portal.availrecovery.com/api/portalsfdcmatch');  https://portal.itadusa.com/api/portalsfdcmatch
        request.setEndpoint(label.New_portal_url +'api/portalsfdcmatch');
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        system.debug('label.Availrecovery_Link  - '+label.New_portal_url +'api/portalsfdcmatch');
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug('Response-'+response.getBody());
        } else {
            System.debug('Failing');
        }
        
    }
    
}