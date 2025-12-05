global class batch_update_assets_of_master_item implements Database.Batchable<sObject>{
    public boolean update_all_assets = false; 
    public id master_item_id;
    public string master_disposition = '';
    public list<string> category_list = new list<string>();
    public list<string> asset_stage_list = new list<string>();    
    public decimal total_assets ;
    
    
    global	batch_update_assets_of_master_item(id master_id,
                                               string disposition,
                                               list<string> category_id, 
                                               list<string> selected_Asset_stage,
                                               decimal asset_count
                                              ) {
                                                  this.master_item_id=master_id;
                                                  this.master_disposition = disposition;
                                                  this.category_list = category_id;                                                  
                                                  this.total_assets = asset_count;
                                                  this.asset_stage_list = selected_Asset_stage;
                                                  
                                                  
                                              }  
    global Database.QueryLocator start(Database.BatchableContext BC) { 
        system.debug('inside batch start method');
        integer ctr = 0;
        string query ='select id,name from asset__c where model__c =:master_item_id AND Asset_stage__c in:asset_stage_list ';  
              
        system.debug('query'+Database.getQueryLocator(query));            
        return Database.getQueryLocator(query); 
        
    }
    
    global void execute(Database.BatchableContext BC, List<Asset__c> astList) {
        system.debug('astList '+astList);
        system.debug('astList size '+astList.size());
        system.debug('master_disposition '+master_disposition); 
        system.debug('category_list '+category_list.isEmpty());
        list<asset__c> updated_asset_list = new list<asset__c>();
        id master_category_config;
        if(!category_list.isEmpty()){
            for(string str:category_list){
                master_category_config = str;
            }    
        }
        
        for(asset__c ast: astList){
            asset__c astobj = new asset__c();
            astobj.id = ast.id;
            if(master_disposition != null){
                astobj.Asset_Stage__c = master_disposition;    
            }if(master_category_config != null){
                astobj.Category_Config__c = master_category_config;
            }
            updated_asset_list.add(astobj);
            
        }
        
        if(!updated_asset_list.isEmpty()){
            RecursiveTriggerHandler.skip_all_asset_trigger=true;
            update updated_asset_list;
        }
        
    }     
    global void finish(Database.BatchableContext BC) {
       system.debug('user id '+UserInfo.getUserId());
        master_item__c masterobj = [select id,name from master_item__c where id=:master_item_id];
        user userobj = [select id,name from user where id =:UserInfo.getUserId()];
        string logged_user_mail = UserInfo.getUserEmail();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
                 Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
                  system.debug('mail sender for');  
                  List<String> sendTo = new List<String>();      
                  sendTo.add(logged_user_mail);
       //           sendTo.add('vishalshrotriya@keenagile.com');
                  mail.setToAddresses(sendTo);
                  mail.setReplyTo('support@availrecovery.com');
                  mail.setSenderDisplayName('Salesforce Support');
        	
                  mail.setSubject('Asset Updated');
                  String body= total_assets+' Assets Updated of Master Item '+masterobj.name+ ' via User '+userobj.name; 
                  
              
                  mail.setHtmlBody(body);         
                  
                system.debug(body);
              mails.add(mail);
       
            Messaging.sendEmail(mails);
    }
    
    
    
}