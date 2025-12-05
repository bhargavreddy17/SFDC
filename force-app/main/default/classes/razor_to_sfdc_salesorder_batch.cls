global class razor_to_sfdc_salesorder_batch implements Database.Batchable<sObject>, Database.AllowsCallouts{
    public list<Asset__c> listofAssetUpdate = new list<Asset__c>();
    public integer asset_Count;
    public integer i=0;
    public set<Id> set_salesorder_id =new set<Id>();
    public list<sObject> list_sObject =new list<sObject>();
    //public list<Database.upsertResult> uResults = New list<Database.upsertResult>();
    public map<Id,Asset__c> map_asset_razor_id =new map<Id,Asset__c>();
    public class torazorwrap{
        public string Object_name{get; set;}
        public String Record_id{get; set;}
        public String salesorder_id{get; set;}
        public String salesorder_package_id{get; set;}
        public String Razor_id{get; set;}
        public String Status{get; set;}
        public String error{get; set;}
    }
    public list<torazorwrap> torazor_list =new list<torazorwrap>();
    global	razor_to_sfdc_salesorder_batch(list<Asset__c> listofAssetUpdate,map<Id,Asset__c> map_asset_razor_id,set<Id>set_salesorder_id) {
        this.listofAssetUpdate = listofAssetUpdate;
        this.asset_Count = asset_Count;
        this.list_sObject = list_sObject;
        this.map_asset_razor_id =map_asset_razor_id;
        this.set_salesorder_id =set_salesorder_id;
    }
    global list<Asset__c> start(Database.BatchableContext BC) {      
        return listofAssetUpdate;
    }     
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) { 
        // upsert astList;
        i=-1;
        for(Database.upsertResult result:Database.upsert(astList,false)) {
            i++;
            torazorwrap to_razor_obj =new torazorwrap();
            if(result.isSuccess() && !result.isCreated()){
               			to_razor_obj.Record_id=result.Id;
                        to_razor_obj.Object_name=result.Id.getSObjectType().getDescribe().getName();
                        to_razor_obj.salesorder_id=map_asset_razor_id.get(result.Id).Sales_Order_Number__c;
                        to_razor_obj.salesorder_package_id=map_asset_razor_id.get(result.Id).Sales_Order_Number__c;
                		to_razor_obj.Razor_id=map_asset_razor_id.containskey(result.Id)?
                                map_asset_razor_id.get(result.getId()).Razor_Id__c:' ';
                        to_razor_obj.Status ='Updated';
            }else{
                system.debug('list_sObject -- '+list_sObject.size()+'--  i--' );
                
                sobject obj = astList[i];
                system.debug('obj.getSObjectType()'+obj.getSObjectType());
                to_razor_obj.Record_id='';
                to_razor_obj.Razor_id=(string)obj.get('Razor_Id__c');
                to_razor_obj.salesorder_id=result.Id;
                to_razor_obj.Status ='NA';
                to_razor_obj.error=result.errors[0].message;
                system.debug('result.errors[0] ---------------------------------------------'+result);
            }
        
            system.debug('to_razor_obj---'+to_razor_obj);
            torazor_list.add(to_razor_obj);
            system.debug('torazor_list---'+torazor_list);
        }
        Error_Log__c err =new Error_Log__c();
        err.Batch_Name__c =BC.getJobId();
        err.Object_Record_Id__c ='{  "asset":'+Json.serialize(torazor_list)+'}';
        err.Object_Name__c ='Asset';
        err.Error_Message__c ='To Razor';
        insert err;
     /*       set<String> set_id =new set<String>();
            for(torazorwrap ast:torazor_list){
                set_id.add(ast.Record_id);
            }
            map<Id,Asset__c> map_id_razor =new map<Id,Asset__c>();
            if(!set_id.IsEmpty()){
                map_id_razor =new map<Id,Asset__c>([Select id, Razor_Id__c from Asset__c where id in:set_id]);
            }
            
            for(torazorwrap ast:torazor_list){
                ast.Razor_id =map_id_razor.containsKey(ast.Record_id)?map_id_razor.get(ast.Record_id).Razor_Id__c:'';
            }
            system.debug('torazor_list-111111--'+torazor_list); */
        
    }     
    global void finish(Database.BatchableContext BC){
        SalesOrderAssetsCntrl.update_salesorder_total_sold_value(set_salesorder_id);
       	SalesOrderAssetsCntrl.update_salesorder_pending_package_of_asset(set_salesorder_id);
        //  AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email    from AsyncApexJob where Id =:BC.getJobId()];
           list<Error_Log__c> list_error_log =[Select id,Error_Message__c,Object_Name__c,Object_Record_Id__c from Error_Log__c
                                           where Batch_Name__c =:BC.getJobId()];
        system.debug('list_error_log---'+list_error_log);
        asset_to_razor_parser_salesorder torazor_list;
        list<asset_to_razor_parser_salesorder.asset> list_asset=new list<asset_to_razor_parser_salesorder.asset>();
        string string_json ='';
        for(Error_Log__c error:list_error_log){
            if(error.Error_Message__c =='To Razor' && error.Object_Name__c =='Asset'){
                string_json =error.Object_Record_Id__c;
                System.debug('string_json----'+string_json);
                torazor_list =asset_to_razor_parser_salesorder.parse(string_json);
                for(asset_to_razor_parser_salesorder.asset ast:torazor_list.asset){
                   list_asset.add(ast); 
                    System.debug('i-------');
                }
               
            }
        }
        list<torazorwrap> to_razor_list =new list<torazorwrap>();
        if(string_json!=''){
            set<String> set_id =new set<String>();
            for(asset_to_razor_parser_salesorder.asset ast:list_asset){
                set_id.add(ast.Record_id);
            }
            map<Id,Asset__c> map_id_razor =new map<Id,Asset__c>();
            if(!set_id.IsEmpty()){
                map_id_razor =new map<Id,Asset__c>([Select id, Razor_Id__c from Asset__c where id in:set_id]);
            }
            integer i=-1;
            for(asset_to_razor_parser_salesorder.asset ast:list_asset){
                if(ast.Status!='NA'){
                	ast.Razor_id =map_id_razor.containsKey(ast.Record_id)?map_id_razor.get(ast.Record_id).Razor_Id__c:' ';
                }
            }
            
            for(asset_to_razor_parser_salesorder.asset ast:list_asset){
                torazorwrap to_razor_obj =new torazorwrap();
                to_razor_obj.Record_id=ast.Record_id;
                to_razor_obj.Object_name=ast.Object_name;
                to_razor_obj.Razor_id=ast.Razor_id;
                to_razor_obj.Status =ast.Status;
                to_razor_obj.error=ast.error;
                to_razor_obj.salesorder_id =ast.salesorder_id;
                to_razor_obj.salesorder_package_id=ast.salesorder_package_id;
                to_razor_list.add(to_razor_obj);
            }
            
           
        }
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = label.razorEndpoint;
        system.debug(url);
        String Endpointurl = url.replace(' ', '%20');
        system.debug(Endpointurl);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+label.razor_bearer_token);
        request.setHeader('Content-Type', 'application/json');
        request.setMethod('POST');
        request.setBody(JSON.serialize(to_razor_list));
        system.debug(JSON.serialize(to_razor_list));
        if(!Test.isRunningTest()){
            HttpResponse response = http.send(request);   
            if (response.getStatusCode() == 200) {
                System.debug('DEBUFF-'+response.getBody());
            } else {
                System.debug('DEBUFF-'+response.getBody());
            }
        }     
    }
}