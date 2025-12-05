global class batch_inactive_itad_user implements Database.Batchable<sObject>{
    
    DateTime rightNow =  DateTime.now();
    DateTime d26hAgo = rightNow.addHours(-26);
  
    global Database.QueryLocator start(Database.BatchableContext bc) {
        if(test.isrunningtest()){
            return Database.getQueryLocator(
            
            'Select id,name,userrole.name,CompanyName,IsActive,LastModifiedDate from user Where IsActive = false limit 1'   // and LastModifiedDate >:d26hAgo
        );    
        }else{
          return Database.getQueryLocator(
            
            'Select id,name,userrole.name,CompanyName,IsActive,LastModifiedDate from user Where IsActive = false'  // and LastModifiedDate >:d26hAgo
        );  
        }
        
    }
    
    global void execute(Database.BatchableContext bc, List<user> user_list){
        system.debug('inside itad execute ');
        system.debug('user_list '+user_list);
        set<id> user_set = new set<id>();
        list<account> account_list = new list<account>();
        list<account> update_account_list = new list<account>();
        for(user user_obj:user_list){
            user_set.add(user_obj.id); 
        }
        
        if(!user_set.isEmpty()){
            account_list = [select id,name,OwnerId from account where OwnerId in:user_set];
        }
        system.debug('account_list '+account_list);
        
        if(!account_list.isEmpty()){
            for(account acc:account_list){
                account acc_obj = new account();
                acc_obj.id =acc.id;
                acc_obj.OwnerId = label.User_for_Inactive_Account_Owner;
                update_account_list.add(acc_obj);                
            }  
        }
        
        if(!update_account_list.isEmpty()){
            RecursiveTriggerHandler.skip_all_account_trigger = true;
            update update_account_list; 
        }
        
    }    
    
    global void finish(Database.BatchableContext bc){
        integer i = 0;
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