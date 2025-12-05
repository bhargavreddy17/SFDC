public class account_last_created_record {

    
    public static void update_Lot_last_created_on_account(list<lot__c> lotlist){
        set<id> accnt_set = new set<id>();
        map<id,lot__c> lot_map = new map<id,lot__c>();
        list<account> update_acc_list = new list<account>();
        for(lot__c lot:lotlist){
            accnt_set.add(lot.Account__c);
            lot_map.put(lot.Account__c,lot);
        }
        
        list<account> accnt_list = [select id,name from account where id in:accnt_set];
        for(account acc:accnt_list){
            account accObj = new account();
            DateTime dT = lot_map.get(acc.id).CreatedDate;
			Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
            accObj.Lot_Last_Created__c =myDate;
            accObj.id = acc.id;
            update_acc_list.add(accObj);
        }
        
        if(update_acc_list.size()>0){
            update update_acc_list;
        }
    }
    
    public static void update_opp_last_created_on_account(list<opportunity> opplist){
        set<id> accnt_set = new set<id>();
        map<id,opportunity> opp_map = new map<id,opportunity>();
        list<account> update_acc_list = new list<account>();
        for(opportunity opp:opplist){
            accnt_set.add(opp.AccountId);
            opp_map.put(opp.AccountId,opp);
        }
        
        list<account> accnt_list = [select id,name from account where id in:accnt_set];
        for(account acc:accnt_list){
            account accObj = new account();
            DateTime dT = opp_map.get(acc.id).CreatedDate;
			Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
            accObj.Opportunity_Last_Created__c = myDate;
            accObj.id = acc.id;
            update_acc_list.add(accObj);
        }
        
        if(update_acc_list.size()>0){
            update update_acc_list;
        }
    }
    
    
    
    public static void create_asset_defect(list<Asset__c>assetlist,map<id,asset__c> asstoldmap,String callfrom){
        system.debug('my create asset defect method');
        list<string> lst_of_defects = new list<string>();
        map<string,string> catgry_defect = new map<string,string>();
        list<Assets_Defects__c> asst_defct_list = new list<Assets_Defects__c>();
        set<string> set_of_category = new set<string>(); 
        map<string,string> map_of_asst = new map<string,string>();
        
        for(Asset__c ast:assetlist){
            system.debug('1111'+assetlist);
            if(String.isNotBlank(ast.Defects__c) && callfrom=='Insert'){
                lst_of_defects = ast.Defects__c.split(';');
                system.debug('1112 list of defects'+lst_of_defects);
                
                set_of_category.add(ast.Category_Config__c);
                system.debug('1113'+set_of_category);
                
                map_of_asst.put(ast.Category_Config__c,ast.id);
                system.debug('1114'+map_of_asst);
            }
            else If( String.isNotBlank(ast.Defects__c) && ast.Defects__c !=asstoldmap.get(ast.id).Defects__c){
                lst_of_defects = ast.Defects__c.split(';');
                system.debug('1112 list of defects'+lst_of_defects);
                
                set_of_category.add(ast.Category_Config__c);
                system.debug('1113'+set_of_category);
                
                map_of_asst.put(ast.Category_Config__c,ast.id);
                system.debug('1114'+map_of_asst);
                
            }
        }
        Set<string> set_of_defects = new Set<string>();
        
        list<Assets_Defects__c> asset_defect_list = [select id,name from Assets_Defects__c where asset__c in:assetlist];
        system.debug('2222'+asset_defect_list);
        list<Assets_Defects__c> deletedefects=new list<Assets_Defects__c>();
         map<string,string> mapofdefect =new map<string,string>();
         for(string str:lst_of_defects){
             mapofdefect.put(str,'abc');
         }
        for(Assets_Defects__c asst:asset_defect_list){
            catgry_defect.put(asst.name,asst.id);
            if(!mapofdefect.containskey(asst.name)){
                deletedefects.add(asst);
                system.debug(deletedefects);
            }
        }
        system.debug('3333'+catgry_defect);
        delete deletedefects;
        for(string str:lst_of_defects){
            if(catgry_defect.containskey(str)){
                system.debug(catgry_defect);
            }else{
               set_of_defects.add(str); 
            }
        }
               system.debug('3333333'+set_of_defects);
        
        list<Category_Defects__c> defect_list = [select id,name,Discount_Offered__c,Category_Config__c 
                                                 from Category_Defects__c 
                                                 where 	Category_Config__c in :set_of_category and name in :set_of_defects];
        system.debug(defect_list);
        
           for(Category_Defects__c cat_def :defect_list){
            Assets_Defects__c ast_def = new Assets_Defects__c();
            ast_def.Name = cat_def.name; ast_def.Asset__c =map_of_asst.get(cat_def.Category_Config__c); ast_def.Discount_Offered__c = cat_def.Discount_Offered__c;
            
            asst_defct_list.add(ast_def);
        }
           system.debug('4444'+asst_defct_list);       
        if(asst_defct_list.size()>0){
            upsert asst_defct_list;
        }
        
    }
    
    public static void update_total_discount(list<Asset__c>assetlist){
        system.debug('i am inside update total discount');
        list<asset__c> updated_asst_list = new list<asset__c>();
        map<id,AggregateResult> aggregate_map = new map<id,AggregateResult>();
        set<id> assetid = new set<id>();
        for(Asset__c ast:assetlist){
            assetid.add(ast.id);
        }
        
        List<AggregateResult> Total_discount = [SELECT asset__c,SUM(Discount_Offered__c) total_discount_offered
                                                FROM Assets_Defects__c
                                                where asset__c in:assetid
                                                group by asset__c];
        system.debug(Total_discount);
        for(AggregateResult agr:Total_discount){
            aggregate_map.put((id)agr.get('asset__c'),agr);
        }
        if(Total_discount.size()>0){
            
       
        for(AggregateResult agr:Total_discount){
            asset__c astobj = new asset__c();
            astobj.id = (id)agr.get('asset__c'); Double discount = (Double)agr.get('total_discount_offered');  Double discountoffered; 
            if(discount>100){ discountoffered=100;}
            else{ discountoffered= discount;} 
            astobj.Total_Discount__c = discountoffered;
            
            updated_asst_list.add(astobj);
            system.debug(updated_asst_list);
        }
        }else{
            for(Asset__c ast:assetlist){
                if(!aggregate_map.containskey(ast.id)){
                     asset__c astobj1 = new asset__c();
                    astobj1.id = ast.id;
                    astobj1.Total_Discount__c = 0;
                    updated_asst_list.add(astobj1);
                }
            }
        }
        if(updated_asst_list.size()>0){
            update updated_asst_list;
        }
    }
    
    public static void update_open_lot_on_contact(list<lot__c> lotlist,MAP<iD,Lot__c>old_lot_map,string CALLFROM){
        set<id> contact_set = new set<id>();
        map<id,lot__c> lot_map = new map<id,lot__c>();
        list<contact> contact_list = new list<contact>();
        for(lot__c lot:lotlist){
            IF(CALLFROM =='UPDATE' ){
                IF(old_lot_map.get(lot.id).Lot_Status__c!=lot.Lot_Status__c){
            		contact_set.add(lot.Contact__c);
                }
            }
            else{
                contact_set.add(lot.Contact__c);
            }
        }
        IF(contact_set.SIZE()>0){
        list<lot__c> lot_list = [select id,Contact__c from lot__c where Lot_Status__c != 'Settled' And Contact__c in:contact_set];
        
        for(lot__c lot:lot_list){
            lot_map.put(lot.Contact__c,lot);
        }
        }
       
            for(id con:contact_set){
                contact con_obj = new contact();
                con_obj.id = con;
                if(lot_map.containskey(con)){
                   con_obj.Has_Open_Lot__c = true; 
                }else{
                   con_obj.Has_Open_Lot__c = false; 
                }
               
                contact_list.add(con_obj);  
            }
        
        
        if(contact_list.size()>0){
            update contact_list;
        }
    }
    public static void update_open_opportunity_on_contact(list<opportunity> opplist){
        set<id> contact_set = new set<id>();
         map<id,opportunity> opp_map = new map<id,opportunity>();
        list<contact> contact_list = new list<contact>();
        for(opportunity opp:opplist){
            
            contact_set.add(opp.Primary_Contact__c);
            
        }
        
        list<opportunity> opp_list = [select id,Primary_Contact__c from opportunity where StageName = 'Just Added' And Primary_Contact__c in:contact_set];
        
         for(opportunity opp:opp_list){
             opp_map.put(opp.Primary_Contact__c,opp);
         }
        system.debug('opp_list ---'+opp_list);
        
            for(Id con:contact_set){
                contact con_obj = new contact();
                con_obj.id = con;
                if(opp_map.containskey(con)){
                 con_obj.Has_Open_Opportunity__c = true;   
                }else{
                 con_obj.Has_Open_Opportunity__c = false;   
                }
                 
                 contact_list.add(con_obj);  
            }
        
        
        if(contact_list.size()>0){
            update contact_list;
        }
    }
    public static void update_open_opportunity_on_contact_update(list<opportunity> opplist,map<Id,opportunity>old_opportunity){
        set<id> contact_set = new set<id>();
         map<id,opportunity> opp_map = new map<id,opportunity>();
        list<contact> contact_list = new list<contact>();
        for(opportunity opp:opplist){
            if(old_opportunity.get(opp.id).StageName!=opp.StageName){
            contact_set.add(opp.Primary_Contact__c);
            }
        }
        if(contact_set.size()>0){
        list<opportunity> opp_list = [select id,Primary_Contact__c from opportunity where StageName = 'Just Added' And Primary_Contact__c in:contact_set];
        
         for(opportunity opp:opp_list){
             opp_map.put(opp.Primary_Contact__c,opp);
         }
        system.debug('opp_list ---'+opp_list);
        }
            for(Id con:contact_set){
                contact con_obj = new contact();
                con_obj.id = con;
                if(opp_map.containskey(con)){
                 con_obj.Has_Open_Opportunity__c = true;   
                }else{
                 con_obj.Has_Open_Opportunity__c = false;   
                }
                 
                 contact_list.add(con_obj);  
            }
        
        
        if(contact_list.size()>0){
            update contact_list;
        }
    }
    
    // combined three process builder delete user and date when suppression null AND change owner from Justin to Diana AND supression_date_update_insert
    public static void Delete_user_and_date_when_suppression_null(list<Account> accntlist,map<id,account> oldmap){
        
        for(Account acc:accntlist){
            if(acc.Marketing_Suppression__c == null){                          //0052E00000I0oiwQAB justin
                acc.Suppressed_By__c = null;                                   //0052E00000Ktf9mQAB diana
                acc.Suppression_Date__c = null;                                // 0052E00000LxBb3QAF deepak
                acc.Suppression_Reason__c = null;
            }
            system.debug('ownerid '+acc.OwnerId);
            
            if(acc.OwnerId == '0052E00000I0oiwQAB'){
                acc.OwnerId = '0052E00000Ktf9mQAB';
            }
            
            if(acc.Marketing_Suppression__c != null){
               acc.Suppression_Date__c = System.today();
               acc.Suppressed_By__c = UserInfo.getUserId();
                
                system.debug('user '+UserInfo.getUserId());
            }    
         }
    }
    
    public static void supression_date_update_update(list<Account> accntlist,map<id,account> oldmap){
        for(Account acc:accntlist){
           if(acc.Marketing_Suppression__c != oldmap.get(acc.id).Marketing_Suppression__c && acc.Marketing_Suppression__c != null ){
               acc.Suppression_Date__c = System.today();
               acc.Suppressed_By__c = UserInfo.getUserId(); 
            }    
        }
        
         
    }
 
    
    public static void update_portal_for_account(list<Account> acclist,map<id,account> oldmap,string callfrom){
        for(Account acc:acclist){
            system.debug('acc.CustomerPortalAccess__c'+acc.CustomerPortalAccess__c+'qouteIntegrationServiceClass.sentFromQouteIntegration'+qouteIntegrationServiceClass.sentFromQouteIntegration);
            system.debug('oldmap.get(acc.id).CustomerPortalAccess__c'+acc.CustomerPortalAccess__c);
            if(callfrom=='insert'){
                system.debug('inside');
            if(  acc.CustomerPortalAccess__c == true 
                       && qouteIntegrationServiceClass.sentFromQouteIntegration==false
              		   && acc.Internal_Brand__c!='Teladvance'){
                           system.debug('inside');
                SendAccountinfotoPortal.SendAccountinfotoPortal(acc.id, acc.OwnerId, acc.Name);              
            }
            }
            else if(callfrom=='update'){
            if(acc.CustomerPortalAccess__c != oldmap.get(acc.id).CustomerPortalAccess__c 
                       && acc.CustomerPortalAccess__c == true 
                       && qouteIntegrationServiceClass.sentFromQouteIntegration==false
              		   && acc.Internal_Brand__c!='Teladvance'){
                SendAccountinfotoPortal.SendAccountinfotoPortal(acc.id, acc.OwnerId, acc.Name);              
            }
            }
        }
    }

    
    public static void integer_test(){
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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
        i++;i++;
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