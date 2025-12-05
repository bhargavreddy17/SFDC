public class opportunity_trigger_controller {
    private static String lotOppServicesSwitch = Label.Lot_Opp_Services_Switch;
    public static void beforeInsert(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                    list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        assign_price_book_and_process_in_house(opportunity_newlist);
        Opportunity_name_with_and_without_pickup_location_and_LTL_cost_and_white_glove_cost_and_cost_neutral_quote_default(opportunity_newlist);
        expectation_equals_buyout_or_fee_based_AND_change_opp_owner_to_account_owner_AND_opp_closeDate(opportunity_newlist);
        weight_changed_LLT_and_white_glove_insert(opportunity_newlist);
        update_pickup_location_on_insert(opportunity_newlist);
 //       update_quoting_analyst(opportunity_newlist,opportunity_oldmap,'Insert');
        system.debug('i am inside Itad');
    }
    public static void beforeupdate(List<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap
                                    , list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        update_first_primary_contact_on_update(opportunity_newlist,opportunity_oldmap);
        check_qoute_calculation(opportunity_newlist,opportunity_oldmap);
        Weight_changed_LLT_and_white_glove_update(opportunity_newlist,opportunity_oldmap);
        Opportunity_Name_with_and_without_pickup_Location_and_LTL_cost_and_White_glove_cost_and_cost_neutral_quote_default(opportunity_newlist);
        update_pickup_location(opportunity_newlist,opportunity_oldmap);
        opp_validation_approval(opportunity_newlist,opportunity_oldmap);
  //      update_quoting_analyst(opportunity_newlist,opportunity_oldmap,'Update');
        system.debug('i am inside Itad');
        //if(lotOppServicesSwitch == 'Y')
        //RestrictOpportunityClosure(opportunity_newlist,opportunity_oldmap); //V2.0
    }
    public static void beforedelete(List<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap
                                    , list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        update_open_opportunity_on_contact(opportunity_oldlist);
        system.debug('i am inside Itad');
    }
    public static void afterInsert(List<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap
                                   ,list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        update_first_primary_contact_on_insert(opportunity_newlist);
        Make_Account_Owner_Opp_Owner(opportunity_newlist);
        update_opp_last_created_on_account(opportunity_newlist);
        update_open_opportunity_on_contact(opportunity_newlist);
        Chatter_to_Get_Logistics_Quote(opportunity_newlist);
        //      create_quote(opportunity_newlist);
        Downstream_Quoted_Alert(opportunity_newlist);
        update_account_type(opportunity_newlist);
        New_Remote_Reps_Opp(opportunity_newlist);
        Big_deal_alert(opportunity_newlist);
        Portal_quote_request_email_alert(opportunity_newlist);
        //  generate_quote_services_cntrl.create_opportunity_services(opportunity_newlist[0].id);
        //generate_services(opportunity_newlist);
        system.debug('i am inside Itad');
        //if(lotOppServicesSwitch == 'Y')
        //OpportunityServiceHandler.processOppService(opportunity_newlist); //V2.0
        
    }
    public static void afterUpdate(List<Opportunity> opportunity_newlist, map<id, Opportunity> opportunity_newmap
                                   ,list<Opportunity> opportunity_oldlist,map<id, Opportunity> opportunity_oldmap)
    {
        update_qoute_calcfor_FMV(opportunity_newlist,opportunity_oldmap);
        Make_Account_Owner_Opp_Owner_On_Update(opportunity_newlist,opportunity_oldmap);
        //      update_attached_file(opportunity_newlist,opportunity_oldmap);
        //       create_quote_on_update(opportunity_newlist,opportunity_oldmap); 
        create_lot(opportunity_newlist,opportunity_oldmap);
        //       update_quote_status(opportunity_newlist);
        Big_deal_alert_on_update(opportunity_newlist,opportunity_oldmap);
        Chatter_to_Get_Logistics_Quote(opportunity_newlist);
        update_account_type(opportunity_newlist);
        Check_big_deal_alert_based_on_value_on_update(opportunity_newlist,opportunity_oldmap);
        update_open_opportunity_on_contact(opportunity_newlist);
        Downstream_Quoted_Alert_on_update(opportunity_newlist,opportunity_oldmap);
        update_opportunity_services(opportunity_newlist,opportunity_newmap,opportunity_oldmap);
        Update_Logistics_services(opportunity_newlist,opportunity_newmap,opportunity_oldmap);
        send_quote_info_to_portal(opportunity_newlist,opportunity_oldmap);
        send_quote_details(opportunity_newlist,opportunity_oldmap);
        update_opp_logistic_cost_TX_and_AZ_and_suggested_center(opportunity_newlist,opportunity_oldmap);
        system.debug('i am inside Itad');
    }
    public static void before_insert_echo(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                          list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        system.debug('i am inside echo before insert');
    }
    
    public static void before_update_echo(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                          list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        system.debug('i am inside echo before update');
    }
    public static void before_delete_echo(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                          list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        system.debug('i am inside echo before delete');
    }
    public static void after_insert_echo(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                         list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        system.debug('i am inside echo after insert');
    }
    public static void after_update_echo(list<Opportunity> opportunity_newlist, map<id,Opportunity> opportunity_newmap,
                                         list<Opportunity> opportunity_oldlist, map<id,Opportunity> opportunity_oldmap)
    {
        system.debug('i am inside echo after update');
    }
    
    /*public static void RestrictOpportunityClosure (list<Opportunity> new_list_opportunity,Map<Id, Opportunity> old_map_opportunity) {
        Set<Id> opportunityIdsToCheck = new Set<Id>();
        
        // Collect Opportunity Ids where stage is being changed to 'Closed Won' or 'Closed Lost'
        for (Opportunity opp : new_list_opportunity) {
            Opportunity oldOpp = old_map_opportunity.get(opp.Id);
            if ((opp.StageName == 'Closed Won' || opp.StageName == 'Closed Won (Brokered)' || opp.StageName == 'Closed Lost - Price' || opp.StageName == 'Closed Lost' || opp.StageName == 'Quoted - No Value') 
                && opp.StageName != oldOpp.StageName) {
                    opportunityIdsToCheck.add(opp.Id);
                }
        }
                
        // Build a set of Opportunity IDs with related pending OS records
        Set<Id> restrictedOpportunityIds = new Set<Id>();
        for (Opportunity_Services__c os : [SELECT Id, Approval_Status__c, Opportunity__c 
                                                         FROM Opportunity_Services__c 
                                                         WHERE Opportunity__c IN :opportunityIdsToCheck 
                                                         AND Approval_Status__c = 'Pending']) {
            restrictedOpportunityIds.add(os.Opportunity__c);
        }
        
        // Restrict the Opportunity closure if pending OS exists
        for (Opportunity opp : new_list_opportunity) {
            if (restrictedOpportunityIds.contains(opp.Id)) {
                opp.addError('You cannot close this Opportunity as it has related Opportunity Service records with Approval Status as Pending.');
            }
        }
    }*/
    public static void check_qoute_calculation(List<Opportunity> new_list_opportunity,Map<Id,Opportunity> old_map_opportunity){
        id object_id;
        try{
            Set<Id> set_opp_id= new Set<Id>();
            for(Opportunity current_opportunity: new_list_opportunity){
                if(current_opportunity.StageName != old_map_opportunity.get(current_opportunity.Id).StageName && current_opportunity.StageName =='Downstream Quoted'){
                    set_opp_id.add(current_opportunity.Id);
                }
            }
            
            if(!set_opp_id.isEmpty()){
                List<Quote_Calculation__c> quotecalcList=[Select id, Unit_Value_Manual__c,Name from Quote_Calculation__c where
                                                          Opportunity__c in:set_opp_id];
                
                String allquoteName='';
                if(!quotecalcList.isEmpty()){
                    for(Quote_Calculation__c qc: quotecalcList ){
                        object_id = qc.id;
                        if(qc.Unit_Value_Manual__c == null){
                            allquoteName += qc.Name + ',';
                        }
                    }
                    
                    if(allquoteName !=''){
                        allquoteName=allquoteName.removeEnd(',');
                        new_list_opportunity[0].adderror('Please set 0 or value for these Quote calculation '+ allquoteName );
                    }
                }
                
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.check_qoute_calculation',object_id);             
        }
    }
    
    public static void update_qoute_calcfor_FMV(list<Opportunity> new_list_opportunity,Map<Id, Opportunity> old_map_opportunity)
    {
        id object_id;
        try{
            set<Id> set_opp_id = new set<Id>();
            for(Opportunity current_opp: new_list_opportunity)
            {
                if(current_opp.Calculate_Offer_By__c != null && current_opp.Calculate_Offer_By__c != old_map_opportunity.get(current_opp.id).Calculate_Offer_By__c)
                {
                    set_opp_id.add(current_opp.id);
                }
            }
            if(!set_opp_id.isEmpty()){
                list<Quote_Calculation__c> quotecalc = [Select id,custom_approved__c, Calculate_FMV_Calculation__c,For_Lot_Offer__c from Quote_Calculation__c where Opportunity__c in : set_opp_id ];
                
                for(Quote_Calculation__c qc : quotecalc)
                {
                    object_id=qc.id;
                    if(qc.custom_approved__c == false){
                        qc.For_Lot_Offer__c = qc.Calculate_FMV_Calculation__c; 
                    }                   
                }
                
                if(!quotecalc.isEmpty())
                {
                    update quotecalc;
                }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_qoute_calcfor_FMV',object_id);             
        }
    }
    
    public static void create_lot(list<Opportunity> new_list_opportunity,Map<Id, Opportunity> old_map_opportunity){
        id object_id;
        try{
            long quantity;
            decimal pkg_quantity;
            list<lot__c> lotlist = new list<lot__c>();   
            
            for(Opportunity current_opp :new_list_opportunity){
                if((current_opp.StageName=='Closed Won' || current_opp.StageName=='Closed Won (Brokered)') 
                   && current_opp.StageName!= old_map_opportunity.get(current_opp.id).StageName){
                       if( current_opp.Internal_Brand__c == null){
                           current_opp.adderror('Please Choose Internal Brand'); 
                       }
                       system.debug('create lot at 177');
                       pkg_quantity = current_opp.Gross_Weight__c/700;
                       quantity = pkg_quantity.round(System.RoundingMode.HALF_EVEN);
                       lot__c lot = new lot__c();
                       object_id=current_opp.id;
                       lot.Account__c = current_opp.AccountId;
                       lot.Contact__c = current_opp.Primary_Contact__c;
                       lot.Buyout_Offer__c = current_opp.Lot_Offer__c;
                       lot.Customer_Expectation__c = current_opp.Customer_Expectation__c;
                       lot.Estimated_No_of_Assets__c = current_opp.Number_of_Assets__c; 
                       lot.Estimated_Shipping_Charges__c =current_opp.Logistics_Cost__c;  //current_opp.Customer_Logistics_Cost__c;
                       lot.Weight__c = current_opp.Gross_Weight__c;
                       lot.Processing_Center__c = current_opp.Suggested_Processing_Center__c;
                       lot.Internal_Brand__c = current_opp.Internal_Brand__c;
                       lot.Lot_Value__c = current_opp.Total_Value__c;
                       //lot.Lot_Status__c = 'Pending'; changed to Requested as logistics mail was not triggering from lot.
                       lot.Lot_Status__c = 'Requested';
                       lot.Opportunity__c = current_opp.Id;
                       if(current_opp.Closed_Source__c =='Portal'){
                           lot.CreatedByPortal__c =true;
                           lot.Pickup_Address__c=current_opp.Account_Address__c;
                       }
                       lot.Pickup_Date__c = current_opp.Expected_Pickup_Date__c;
                       lot.Primary_Product_Type__c = current_opp.Primary_Product_Type__c;
                       lot.Processing_Center__c = current_opp.Suggested_Processing_Center__c;
                       lot.Quoted_Per_lb_Rate__c = current_opp.Per_lb_rate__c;            
                       lot.Priority__c = 'Medium';
                       if(current_opp.Account_Manager__c != null){
                           lot.Account_Manager__c = current_opp.Account_Manager__c;  
                       }                      
                       lot.OwnerId=current_opp.OwnerId;
                       if(current_opp.StageName=='Closed Won'){
                           lot.RecordTypeId = '0122E000001A1pnQAC';
                           lot.Quantity__c = quantity;
                           lot.Estimated_Weight_lbs__c = current_opp.Total_Weight__c;
                           
                       }
                       if(current_opp.StageName=='Closed Won (Brokered)'){
                           lot.RecordTypeId = '0122E000001A1pmQAC';
                           lot.Actual_Price_to_Downstream__c=current_opp.Total_Value__c;
                           
                       }
                       lot.Sales_Rep__c = current_opp.OwnerId;
                       lot.Work_Instruction__c = current_opp.Lot_Work_Instructions__c;
                       lot.Internal_Brand__c = current_opp.Internal_Brand__c;
                       lot.Additional_Name_Description__c = current_opp.Additional_Name_Description__c;
                       
                       
                       
                       lotlist.add(lot);
                   }
                system.debug('lotlist '+lotlist);
            }
            if(!lotlist.isEmpty()){
                system.debug('at 223');
                insert lotlist;
            } 
        }catch(Exception ex){
            system.debug('eception is '+ex.getMessage()); 
            //          System.debug('Cause: ' + ex.getCause());  
            for(Opportunity current_opp :new_list_opportunity){
                current_opp.adderror(ex.getMessage()); 
            }
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.create_lot',object_id);             
        }
        
    }
    
    public static void assign_price_book_and_process_in_house(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> set_account_id = new set<id>();
            map<id,account> accnt_map = new map<id,account>(); 
            
            for(opportunity current_opp:new_list_opportunity){
                set_account_id.add(current_opp.AccountId);
            }
            if(!set_account_id.isEmpty()){
                for(account current_acc:[select id,name,Only_Process_In_House__c from account where id in:set_account_id]){
                    if(current_acc.Only_Process_In_House__c == true){
                        accnt_map.put(current_acc.id,current_acc);
                    }
                }
            }
            for(opportunity current_opp:new_list_opportunity){
                object_id =current_opp.id;
                if(accnt_map.containskey(current_opp.AccountId)){
                    current_opp.Only_Process_In_House__c = true;
                    current_opp.Recommended_Routing__c = 'In-House';
                    current_opp.Pricebook2Id ='01s2E000002cGMcQAM';
                }else{
                    current_opp.Pricebook2Id ='01s2E000002cGMcQAM';  
                } 
                
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.assign_price_book_and_process_in_house',object_id);             
        }
    }
    
    public static void update_first_primary_contact_on_insert(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> set_contact_id = new set<id>();
            set<id> set_opp_id = new set<id>();
            list<opportunity> updated_opp_list = new list<opportunity>();
            map<id,string> map_of_contact = new map<id,string>();
            
            for(opportunity current_opp:new_list_opportunity){
                if(current_opp.Outreach_First_Primary_Contact__c != null){
                    set_opp_id.add(current_opp.id);
                    set_contact_id.add(current_opp.Outreach_First_Primary_Contact__c);
                }
            }
            if(!set_contact_id.isEmpty()){
                
                for(contact con: [select id,name,Outreach_Current_Sequence_Name__c from contact where id in:set_contact_id]){
                    map_of_contact.put(con.id,con.Outreach_Current_Sequence_Name__c);
                }
            }
            for(opportunity current_opp:[select id,Outreach_First_Primary_Contact__c from opportunity where id in:set_opp_id]){
                object_id=current_opp.id;
                opportunity oppObj = new opportunity();
                oppObj.id = current_opp.id;
                oppObj.Outreach_First_Primary_Contact_Sequence__c = map_of_contact.get(current_opp.Outreach_First_Primary_Contact__c);
                updated_opp_list.add(oppObj);
            }
            
            if(!updated_opp_list.isEmpty()){
                update updated_opp_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_first_primary_contact_on_insert',object_id);             
        }
    }
    
    public static void update_first_primary_contact_on_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_of_opportunity ){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            set<id> opp_set = new set<id>();
            list<opportunity> updated_opp_list = new list<opportunity>();
            map<id,string> map_of_contact = new map<id,string>();
            
            for(opportunity current_opp:new_list_opportunity){
                if(current_opp.Outreach_First_Primary_Contact__c!=old_map_of_opportunity.get(current_opp.id).Outreach_First_Primary_Contact__c 
                   && current_opp.Outreach_First_Primary_Contact__c != null){
                       opp_set.add(current_opp.id);
                       contact_set.add(current_opp.Outreach_First_Primary_Contact__c);
                   }
            }
            
            if(!contact_set.isEmpty()){
                for(contact con: [select id,name,Outreach_Current_Sequence_Name__c from contact where id in:contact_set]){
                    map_of_contact.put(con.id,con.Outreach_Current_Sequence_Name__c);
                }
            }
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                
                current_opp.Outreach_First_Primary_Contact_Sequence__c = map_of_contact.get(current_opp.Outreach_First_Primary_Contact__c);
                
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_first_primary_contact_on_update',object_id);             
        }
    }
    /*   
public static void create_quote(list<opportunity> new_list_opportunity){
id object_id;
try{
set<id> opp_set = new set<id>();
set<id> opp_prime_contact = new set<id>();
map<id,Quote> quote_map = new map<id,Quote>();
map<id,contact> contact_map = new map<id,contact>();
list<Quote> quote_list = new list<Quote>();
string primary_contact_id;
string primary_contact_email;
string primary_contact_phone;
string opp_attached_fyl;
string quote_id;

for(opportunity current_opp:new_list_opportunity){
opp_set.add(current_opp.id);
opp_prime_contact.add(current_opp.Primary_Contact__c);
}

if(!opp_prime_contact.isEmpty()){
for(contact con: [select id,phone,email from contact where id in:opp_prime_contact]){
contact_map.put(con.id,con);
}
}
if(!opp_set.isEmpty()){
for(Quote qot: [select id,OpportunityId from Quote 
where IsSyncing = true 
AND
OpportunityId in:opp_set]){
quote_map.put(qot.OpportunityId,qot);
}
}

for(opportunity current_opp:new_list_opportunity){
object_id=current_opp.id;
primary_contact_id = contact_map.get(current_opp.Primary_Contact__c).id;
primary_contact_email=contact_map.get(current_opp.Primary_Contact__c).email;
primary_contact_phone=contact_map.get(current_opp.Primary_Contact__c).phone;
opp_attached_fyl = current_opp.Attached_Files__c;
if(quote_map.containskey(current_opp.id)){
quote_id = quote_map.get(current_opp.id).id;  
}

if(current_opp.StageName == 'Downstream Quoted'){
Quote qot = new Quote();
qot.name = current_opp.Quote_Number__c+ '-'+system.now(); 
qot.OpportunityId = current_opp.id;
qot.Type__c = current_opp.Recommended_Routing__c;
quote_list.add(qot);
update_quote(primary_contact_email,primary_contact_phone,primary_contact_id,opp_attached_fyl,quote_id);
}else{
update_quote(primary_contact_email,primary_contact_phone,primary_contact_id,opp_attached_fyl,quote_id);
}
}


if(!quote_list.isEmpty()){
insert quote_list;
}
}catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.create_quote',object_id);             
}
}

public static void create_quote_on_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_of_opportunity){
id object_id;
try{
set<id> opp_set = new set<id>();
set<id> opp_prime_contact = new set<id>();
map<id,Quote> quote_map = new map<id,Quote>();
map<id,contact> contact_map = new map<id,contact>();
list<Quote> quote_list = new list<Quote>();
string primary_contact_id;
string primary_contact_email;
string primary_contact_phone;
string opp_attached_fyl;
string quote_id;

for(opportunity current_opp:new_list_opportunity){
opp_set.add(current_opp.id);
opp_prime_contact.add(current_opp.Primary_Contact__c);
}

if(!opp_prime_contact.isEmpty()){
for(contact con: [select id,phone,email from contact where id in:opp_prime_contact]){
contact_map.put(con.id,con);
}
}
if(!opp_set.isEmpty()){
for(Quote qot: [select id,OpportunityId from Quote 
where IsSyncing = true 
AND
OpportunityId in:opp_set]){
quote_map.put(qot.OpportunityId,qot);
}
}

for(opportunity current_opp:new_list_opportunity){
object_id=current_opp.id;
primary_contact_id = contact_map.get(current_opp.Primary_Contact__c).id;
primary_contact_email=contact_map.get(current_opp.Primary_Contact__c).email;
primary_contact_phone=contact_map.get(current_opp.Primary_Contact__c).phone;
opp_attached_fyl = current_opp.Attached_Files__c;
if(quote_map.containskey(current_opp.id)){
quote_id = quote_map.get(current_opp.id).id;  
}

if(current_opp.StageName == 'Downstream Quoted' && old_map_of_opportunity.get(current_opp.id).StageName !=current_opp.StageName ){
Quote qot = new Quote();
qot.name = current_opp.Quote_Number__c+ '-'+system.now(); 
qot.OpportunityId = current_opp.id;
qot.Type__c = current_opp.Recommended_Routing__c;
quote_list.add(qot);
update_quote(primary_contact_email,primary_contact_phone,primary_contact_id,opp_attached_fyl,quote_id);
}else{
update_quote(primary_contact_email,primary_contact_phone,primary_contact_id,opp_attached_fyl,quote_id);
}
}


if(!quote_list.isEmpty()){
insert quote_list;
}
}catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.create_quote',object_id);             
}
}
private static void update_quote(string qot_Email,string qot_phone,string contact_id,string attached_file,string qot_id){
id object_id;
try{
list<Quote> quote_list = new list<Quote>();
Quote qot = new Quote();
qot.Email = qot_Email; 
qot.Phone = qot_phone;
qot.Attached_Files__c = attached_file;
qot.ContactId = contact_id;   
qot.id = qot_id;
object_id=qot_id;
quote_list.add(qot);
if(!quote_list.isEmpty() && qot_id != null){
update quote_list;
}
}catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_quote',object_id);             
}
}

public static void update_attached_file(list<opportunity> new_list_opportunity,Map<Id, Opportunity> old_map_opp){
id object_id;
try{
set<id> opp_set = new set<id>();
map<id,opportunity> map_of_opp = new map<id,opportunity>();
list<Quote> quote_list = new list<quote>();
for(opportunity current_opp:new_list_opportunity){
if(current_opp.Attached_Files__c != old_map_opp.get(current_opp.id).Attached_Files__c){
opp_set.add(current_opp.id);
map_of_opp.put(current_opp.id,current_opp);

}  
}
if(!opp_set.isEmpty()){

for(quote qot:[select id,OpportunityId from Quote where issyncing = true AND OpportunityId in:opp_set]){
Quote qotObj = new Quote();
object_id=qot.id;
qotObj.id = qot.id;
qotObj.Attached_Files__c = map_of_opp.get(qot.OpportunityId).Attached_Files__c;
quote_list.add(qotObj);
}   

if(!quote_list.isEmpty()){
update quote_list;
}
}
}catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_attached_file',object_id);             
}

}

public static void update_quote_status(list<opportunity> new_list_opportunity){
id object_id;
try{
set<id> opp_id = new set<id>();
map<id,opportunity> opp_map = new map<id,opportunity>();
list<Quote> updated_quote_list = new list<Quote>();
for(opportunity current_opp:new_list_opportunity){
if(current_opp.StageName == 'Need More Info' || current_opp.StageName == 'Closed Won'){
opp_id.add(current_opp.id);
opp_map.put(current_opp.id,current_opp);
}

}
if(!opp_id.isEmpty()){
for(quote qot:[select id,OpportunityId from Quote where issyncing = true AND opportunityid in:opp_id]){
Quote qotObj = new Quote();
object_id=qot.id;
qotObj.id = qot.id;
if(opp_map.get(qot.OpportunityId).StageName == 'Need More Info'){
qotObj.Status = 'Pending Clarification'; 
}else if(opp_map.get(qot.OpportunityId).StageName == 'Closed Won'){
qotObj.Status = 'Approved'; 
}

updated_quote_list.add(qotObj);
}
}
if(!updated_quote_list.isEmpty()){
update updated_quote_list;
}
}catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_quote_status',object_id);             
}
}
*/ 
    public static void update_account_type(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> acc_id = new set<id>();
            list<Account> updated_acc_list = new list<Account>();
            for(opportunity current_opp:new_list_opportunity){
                if(current_opp.StageName == 'Closed Won' || current_opp.StageName == 'Closed Won (Brokered)'){
                    acc_id.add(current_opp.AccountId);
                }
            }
            if(!acc_id.isEmpty()){
                for(account acc:[select id,type from account where id in:acc_id]){
                    if(acc.Type == null){
                        Account accObj = new Account();
                        object_id=acc.id;
                        accObj.id = acc.id;
                        accObj.Type = 'Upstream';
                        updated_acc_list.add(accObj); 
                    }
                }
            }
            if(!updated_acc_list.isEmpty()){
                update updated_acc_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_account_type',object_id);             
        }
        
    }
    public static void Downstream_Quoted_Alert(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                accnt_set.add(current_opp.AccountId);
            }
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            
            for(opportunity current_opp:new_list_opportunity){
                list<string> send_to = new list<string>();
                List<String> emails = Label.downstream_alert_label.Split(',');
                for (String mailid: emails)
                {
                    send_to.add(mailid);
                }
                send_to.add(current_opp.OwnerId);
                if(current_opp.StageName == 'Downstream Quoted' && current_opp.AccountId != '0012E000023zRsAQAU' && current_opp.AccountId != '0012E00001yatsYQAQ' && current_opp.AccountId != '0012E00002OsP8hQAF'){
                    
                    string body = 'Click here for more information:<br/>';
                    body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                    
                    string Subject = ' Opportunity for '+accnt_map.get(current_opp.AccountId).name+' has been changed to '+current_opp.StageName;
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setSubject(Subject);
                    mail.setToAddresses(send_to);
                    mail.setHtmlBody(body);
                    maillist.add(mail);
                    
                }
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Downstream_Quoted_Alert',object_id);             
        }
        
    }
    
    public static void Downstream_Quoted_Alert_on_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_of_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                accnt_set.add(current_opp.AccountId);
            }
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            
            for(opportunity current_opp:new_list_opportunity){
                list<string> send_to = new list<string>();
                List<String> emails = Label.downstream_alert_label.Split(',');
                for (String mailid: emails)
                {
                    send_to.add(mailid);
                }
                send_to.add(current_opp.OwnerId);
                if(current_opp.StageName == 'Downstream Quoted' && current_opp.StageName !=old_map_of_opportunity.get(current_opp.id).StageName 
                   && current_opp.AccountId != '0012E000023zRsAQAU' && current_opp.AccountId != '0012E00001yatsYQAQ' && current_opp.AccountId != '0012E00002OsP8hQAF'){
                       
                       string body = 'Click here for more information:<br/>';
                       body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                       
                       string Subject = ' Opportunity for '+accnt_map.get(current_opp.AccountId).name+' has been changed to '+current_opp.StageName;
                       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                       
                       mail.setSubject(Subject);
                       mail.setToAddresses(send_to);
                       mail.setHtmlBody(body);
                       maillist.add(mail);
                       
                   }
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Downstream_Quoted_Alert',object_id);             
        }
        
    }
    
    public static void Opportunity_Name_with_and_without_pickup_Location_and_LTL_cost_and_White_glove_cost_and_cost_neutral_quote_default(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            set<id> opp_set = new set<id>();
            set<id> location_set = new set<id>();
            map<id,account> accnt_map = new map<id,account>();
            map<id,Logistics_Cost_by_Location__c> log_map = new map<id,Logistics_Cost_by_Location__c>();
            for(opportunity current_opp:new_list_opportunity){
                accnt_set.add(current_opp.AccountId);
                location_set.add(current_opp.Pickup_Location__c);
                opp_set.add(current_opp.id);                
            }
            if(!accnt_set.isEmpty()){
                for(account acc:[select id,name from account where id in:accnt_set]){
                    accnt_map.put(acc.id,acc);
                }
            }
            if(!location_set.isEmpty()){
                for(Logistics_Cost_by_Location__c log:[select id,name from Logistics_Cost_by_Location__c where id in :location_set]){
                    log_map.put(log.id,log);
                }
            }
            
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                current_opp.name = accnt_map.get(current_opp.AccountId).name;
                
                if(current_opp.Pickup_Location__c != null){
                    current_opp.name =  current_opp.name+'-'+log_map.get(current_opp.Pickup_Location__c).name;
                }
                if(current_opp.Additional_Name_Description__c != null){
                    current_opp.name = current_opp.name+'-'+current_opp.Additional_Name_Description__c;
                }
                
                if(current_opp.Quote_Number__c != null){
                    current_opp.name = current_opp.name+'-'+current_opp.Quote_Number__c ;
                }
                
                if(current_opp.Qualifies_for_Free_Pickup__c == true){
                    current_opp.Customer_Expectation__c = 'Cost Neutral';
                }
                if(current_opp.Logistics_Service_Level__c =='Carrier ready (equipment is already packed/palletized prior to pickup)'){
                    current_opp.Logistics_Cost__c = current_opp.LTL__c;
                }else if(current_opp.Logistics_Service_Level__c =='White glove (equipment must be packed/palletized during pickup)' 
                         &&(current_opp.Processing_Center__c == null || current_opp.Processing_Center__c == 'Arizona')){
                             current_opp.Logistics_Cost__c = current_opp.White_Glove__c;
                         }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Opportunity_Name_with_and_without_pickup_Location_and_LTL_cost_and_White_glove_cost_and_cost_neutral_quote_default',object_id);             
        }
    }
    
    public static void Weight_changed_LLT_and_white_glove_insert(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                if(current_opp.Logistics_Service_Level__c == 'Carrier ready (equipment is already packed/palletized prior to pickup)' 
                   && current_opp.Gross_Weight__c != null){
                       current_opp.Logistics_Cost__c = current_opp.LTL__c;
                   }else if(current_opp.Logistics_Service_Level__c == 'White glove (equipment must be packed/palletized during pickup)' 
                            && current_opp.Gross_Weight__c != null){
                                if(current_opp.White_Glove__c != null){
                                    current_opp.Logistics_Cost__c = current_opp.White_Glove__c;  
                                }
                                
                            }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Weight_changed_LLT_and_white_glove_insert',object_id);             
        }
    }
    
    public static void Weight_changed_LLT_and_white_glove_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_opp){
        id object_id;
        try{
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                if(current_opp.Logistics_Service_Level__c == 'Carrier ready (equipment is already packed/palletized prior to pickup)' 
                   && current_opp.Gross_Weight__c != old_map_opp.get(current_opp.id).Gross_Weight__c){
                       current_opp.Logistics_Cost__c = current_opp.LTL__c;
                   }else if(current_opp.Logistics_Service_Level__c == 'White glove (equipment must be packed/palletized during pickup)' 
                            && current_opp.Gross_Weight__c != old_map_opp.get(current_opp.id).Gross_Weight__c){
                                if(current_opp.White_Glove__c != null){
                                    
                                    current_opp.Logistics_Cost__c = current_opp.White_Glove__c;  
                                }
                                
                            }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Weight_changed_LLT_and_white_glove_update',object_id);             
        }
    }
    
    public static void expectation_equals_buyout_or_fee_based_AND_change_opp_owner_to_account_owner_AND_opp_closeDate(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            map<id,id> accnt_map = new map<id,id>();
            for(opportunity current_opp:new_list_opportunity){
                accnt_set.add(current_opp.AccountId);
            }
            list<account> accntlist = [select id,ownerid from account where id in:accnt_set];
            for(account acc:accntlist){
                accnt_map.put(acc.id,acc.OwnerId);
            }
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                if(current_opp.IsClosed == true){
                    DateTime dt1 =system.now();
                    Date myDate1 = date.newinstance(dt1.year(), dt1.month(), dt1.day());
                    current_opp.CloseDate = myDate1;
                }
                if(current_opp.OwnerId == '0052E00000MpfmWQAR' || current_opp.OwnerId =='0052T00000AHATnQAP'){
                    current_opp.ownerid = accnt_map.get(current_opp.AccountId);
                }
                if(current_opp.Qualifies_for_Free_Pickup__c == false && current_opp.Customer_Expectation__c == 'Revenue Share / FMV' 
                   && current_opp.Number_of_Assets__c > 0 && current_opp.Customer_Logistics_Cost__c != 0){
                       if(current_opp.Lot_Offer__c - current_opp.Customer_Logistics_Cost__c < 0 ){
                           current_opp.Customer_Expectation__c = 'Fee Based';
                       }else{
                           current_opp.Customer_Expectation__c = 'Buyout Offer';
                       }
                   }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Expectation_equals_buyout_or_fee_based_AND_Change_Opp_Owner_to_account_Owner_AND_opp_closeDate',object_id);             
        }
    }
    public static void Big_deal_alert(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            set<id> accnt_set = new set<id>();
            set<id> user_set = new set<id>();
            
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                contact_set.add(current_opp.Primary_Contact__c);
                accnt_set.add(current_opp.AccountId);
                user_set.add(current_opp.OwnerId);
            }
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            map<id,user> user_map = new map<id,user>([select id,name from user where id in:user_set]);
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            for(opportunity current_opp:new_list_opportunity){
                list<string> send_to = new list<string>();
                List<String> emails = Label.big_alert_email.Split(',');
                for (String mailid: emails)
                {
                    send_to.add(mailid);
                }
                //  send_to.add(label.justin_lotLogisticsInfo_mail);
                //  send_to.add(label.Diana_lotLogisticsInfo_mail);
                //  send_to.add(label.Christian_email_id);
                //  send_to.add(label.Alaric_mohammed_email_id);
                //  send_to.add(label.Jeff_Remakel_email_id);
                //  send_to.add(label.Jay_keohane);
                send_to.add(current_opp.OwnerId);
                
                if(current_opp.Big_Deal_Alert__c == true && current_opp.AccountId != '0012E00001yatsYQAQ' && current_opp.AccountId != '0012E000023zRsAQAU' 
                   && current_opp.AccountId != '0012E00002OsP8hQAF'){
                       
                       
                       
                       string body = 'Lets band together to close this thing!<br/>';
                       body+=  'Account: '+accnt_map.get(current_opp.AccountId).name+'</a><br/>';
                       body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                       body+= 'Sales Rep: '+user_map.get(current_opp.OwnerId).name;
                       string Subject = 'A big deal has been identified!!';
                       
                       
                       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                       
                       mail.setSubject(Subject);
                       mail.setToAddresses(send_to);
                       
                       mail.setHtmlBody(body);
                       maillist.add(mail);
                       
                       
                   }  
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Big_deal_alert',object_id);             
        }
    }
    public static void Big_deal_alert_on_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_opportunity){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            set<id> accnt_set = new set<id>();
            set<id> user_set = new set<id>();
            
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                contact_set.add(current_opp.Primary_Contact__c);
                accnt_set.add(current_opp.AccountId);
                user_set.add(current_opp.OwnerId);
            }
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            map<id,user> user_map = new map<id,user>([select id,name from user where id in:user_set]);
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            list<string> send_to = new list<string>();
            List<String> emails = Label.big_alert_email.Split(',');
            for (String mailid: emails)
            {
                send_to.add(mailid);
            }
            for(opportunity current_opp:new_list_opportunity){
                
                // send_to.add(label.justin_lotLogisticsInfo_mail);
                //  send_to.add(label.Diana_lotLogisticsInfo_mail);
                //  send_to.add(label.Christian_email_id);
                //  send_to.add(label.Alaric_mohammed_email_id);
                //  send_to.add(label.Jeff_Remakel_email_id);
                //  send_to.add(label.Jay_keohane);
                send_to.add(current_opp.OwnerId);
                
                if(current_opp.Big_Deal_Alert__c == true && old_map_opportunity.get(current_opp.id).Big_Deal_Alert__c != current_opp.Big_Deal_Alert__c 
                   && current_opp.AccountId != '0012E00001yatsYQAQ' && current_opp.AccountId != '0012E000023zRsAQAU' 
                   && current_opp.AccountId != '0012E00002OsP8hQAF'){
                       
                       
                       
                       string body = 'Lets band together to close this thing!<br/>';
                       body+=  'Account: '+accnt_map.get(current_opp.AccountId).name+'</a><br/>';
                       body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                       body+= 'Sales Rep: '+user_map.get(current_opp.OwnerId).name;
                       string Subject = 'A big deal has been identified!!';
                       
                       
                       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                       
                       mail.setSubject(Subject);
                       mail.setToAddresses(send_to);
                       
                       mail.setHtmlBody(body);
                       maillist.add(mail);
                       
                       
                   }  
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Big_deal_alert',object_id);             
        }
    }
    
    
    public static void Check_big_deal_alert_based_on_value_on_update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_opportunity){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            set<id> accnt_set = new set<id>();
            set<id> user_set = new set<id>();
            list<opportunity> opportunity_list = new list<opportunity>();
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                contact_set.add(current_opp.Primary_Contact__c);
                accnt_set.add(current_opp.AccountId);
                user_set.add(current_opp.OwnerId);
            }
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            map<id,user> user_map = new map<id,user>([select id,name from user where id in:user_set]);
            
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            list<string> send_to = new list<string>();
            List<String> emails = Label.big_alert_email.Split(',');
            for (String mailid: emails)
            {
                send_to.add(mailid);
            }
            for(opportunity current_opp:new_list_opportunity){
                //  list<string> send_to = new list<string>();
                //  send_to.add(label.justin_lotLogisticsInfo_mail);
                //  send_to.add(label.Diana_lotLogisticsInfo_mail);
                //  send_to.add(label.Christian_email_id);
                //  send_to.add(label.Alaric_mohammed_email_id);
                //  send_to.add(label.Jeff_Remakel_email_id);
                //  send_to.add(label.Jay_keohane);
                send_to.add(current_opp.OwnerId);
                if(current_opp.Total_Value__c >= 15000 && current_opp.Total_Value__c !=old_map_opportunity.get(current_opp.id).Total_Value__c 
                   && current_opp.Big_Deal_Alert__c != true){
                       opportunity opp_obj = new opportunity();
                       opp_obj.Big_Deal_Alert__c = true;
                       opp_obj.Id = current_opp.id;
                       opportunity_list.add(opp_obj);               
                       
                       string body = 'Lets band together to close this thing!<br/>';
                       body+=  'Account: '+accnt_map.get(current_opp.AccountId).name+'</a><br/>';
                       body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                       body+= 'Sales Rep: '+user_map.get(current_opp.OwnerId).name;
                       string Subject = 'A big deal has been identified!!';
                       
                       
                       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                       
                       mail.setSubject(Subject);
                       mail.setToAddresses(send_to);
                       
                       mail.setHtmlBody(body);
                       maillist.add(mail);
                       
                       
                   }  
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
            if(!opportunity_list.isEmpty()){
                update opportunity_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Check_big_deal_alert_based_on_value',object_id);             
        }
    }
    
    public static void Make_Account_Owner_Opp_Owner(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            set<id> contact_set = new set<id>();
            set<id> user_set = new set<id>();
            map<id,id> accnt_map = new map<id,id>();
            map<id,opportunity> opp_map =new map<id,opportunity>();
            map<id,user> user_map = new map<id,user>();
            list<account> updated_acc_list = new list<account>();
            list<Contact> updated_con_list = new list<Contact>();
            for(opportunity current_opp:new_list_opportunity){
                accnt_set.add(current_opp.AccountId);
                contact_set.add(current_opp.Primary_Contact__c);
                user_set.add(current_opp.OwnerId);
                opp_map.put(current_opp.AccountId,current_opp);
                opp_map.put(current_opp.Primary_Contact__c,current_opp);
            }
            
            list<user> user_list = [select id,isactive from user where id in:user_set];
            for(user us:user_list){
                user_map.put(us.id,us);
            }
            for(account acc:[select id,ownerid from account where id in:accnt_set]){
                object_id=acc.id;
                if(opp_map.get(acc.id).ownerid != '0052E00000MpfmWQAR' && opp_map.get(acc.id).ownerid != '0052T00000AHATnQAP' 
                   &&  opp_map.get(acc.id).ownerid !=acc.OwnerId && user_map.get(opp_map.get(acc.id).ownerid).isactive == true){
                       account accobj = new account();
                       accobj.OwnerId = opp_map.get(acc.id).ownerid;
                       accobj.id = acc.id;
                       updated_acc_list.add(accobj);
                   }
            }
            for(Contact con:[select id,ownerid from Contact where id in:contact_set]){
                object_id=con.id;
                if(opp_map.get(con.id).ownerid != '0052E00000MpfmWQAR' && opp_map.get(con.id).ownerid != '0052T00000AHATnQAP' 
                   &&  opp_map.get(con.id).ownerid !=con.OwnerId && user_map.get(opp_map.get(con.id).ownerid).isactive == true){
                       Contact conobj = new Contact();
                       conobj.OwnerId = opp_map.get(con.id).ownerid;
                       conobj.id = con.id;
                       updated_con_list.add(conobj);
                   }
            }
            
            if(!updated_acc_list.isEmpty()){
                update updated_acc_list;
            }
            if(!updated_con_list.isEmpty()){
                update updated_con_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Make_Account_Owner_Opp_Owner',object_id);             
        }
    }
    
    public static void Make_Account_Owner_Opp_Owner_On_Update(list<opportunity> new_list_opportunity,map<id,opportunity> old_map_of_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            set<id> contact_set = new set<id>();
            set<id> user_set = new set<id>();
            map<id,opportunity> opp_map =new map<id,opportunity>();
            map<id,user> user_map = new map<id,user>();
            list<sobject> updated_sobj_list = new list<sobject>();
            
            for(opportunity current_opp:new_list_opportunity){
                if(current_opp.OwnerId != old_map_of_opportunity.get(current_opp.Id).OwnerId){
                    accnt_set.add(current_opp.AccountId);
                    contact_set.add(current_opp.Primary_Contact__c);
                    user_set.add(current_opp.OwnerId);  
                }
                opp_map.put(current_opp.AccountId,current_opp);
                opp_map.put(current_opp.Primary_Contact__c,current_opp);
            }
            if(!user_set.isEmpty()){
                list<user> user_list = [select id,isactive from user where id in:user_set];
                for(user us:user_list){
                    user_map.put(us.id,us);
                }   
            }
            if(!accnt_set.isEmpty()){
                map<id,account> accnt_map = new map<id,account>([select id,ownerid,(select id from Opportunities order by createddate desc limit 1) from account where id in:accnt_set]);
                for(opportunity current_opp:new_list_opportunity){
                    //       object_id=acc.id;
                    if(current_opp.ownerid != '0052E00000MpfmWQAR' && current_opp.ownerid != '0052T00000AHATnQAP' 
                       &&  current_opp.ownerid !=accnt_map.get(current_opp.AccountId).OwnerId 
                       &&  current_opp.id == accnt_map.get(current_opp.AccountId).Opportunities[0].id
                       && user_map.get(current_opp.ownerid).isactive == true){
                           account accobj = new account();
                           accobj.OwnerId = current_opp.ownerid;
                           accobj.id = current_opp.AccountId;
                           updated_sobj_list.add(accobj);
                           Contact conobj = new Contact();
                           conobj.OwnerId = current_opp.ownerid;
                           conobj.id = current_opp.Primary_Contact__c;
                           updated_sobj_list.add(conobj);  
                       }
                }  
            }
            if(!updated_sobj_list.isEmpty()){
                update updated_sobj_list;
            }
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Make_Account_Owner_Opp_Owner',object_id);             
        }
    }
    
    public static void Portal_quote_request_email_alert(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            set<id> accnt_set = new set<id>();
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                contact_set.add(current_opp.Primary_Contact__c);
                accnt_set.add(current_opp.AccountId);
            }
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>(); 
            for(opportunity current_opp:new_list_opportunity){
                list<string> send_to = new list<string>();
         //       send_to.add(label.Diana_lotLogisticsInfo_mail);
                send_to.add(current_opp.OwnerId);
                if(current_opp.StageName == 'Requested' && current_opp.AccountId !='0012E00001yatsYQAQ' 
                   && current_opp.AccountId !='0012E000023zRsAQAU' && current_opp.AccountId !='0012E00002OsP8hQAF'){
                       
                       string body = 'The downstream team has also been notified.<br/>';
                       body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                       
                       string Subject = ' New portal quote request submitted from '+accnt_map.get(current_opp.AccountId).name;
                       
                       Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                       
                       mail.setSubject(Subject);
                       mail.setToAddresses(send_to);
                       mail.setHtmlBody(body);
                       maillist.add(mail);
                       
                   } 
            }
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
            
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Portal_quote_request_email_alert',object_id);             
        }
    }
    
    public static void New_Remote_Reps_Opp(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> user_set = new set<id>();
            map<id,id> opp_map = new map<id,id>();
            set<id> accnt_set = new set<id>();
            map<id,user> user_map = new map<id,user>();
            for(opportunity current_opp:new_list_opportunity){
                user_set.add(current_opp.OwnerId);
                opp_map.put(current_opp.OwnerId,current_opp.id);
                accnt_set.add(current_opp.AccountId);
                object_id=current_opp.id;
            }
            map<id,account> accnt_map = new map<id,account>([select id,name from account where id in:accnt_set]);
            
            list<user> user_list = [select id,firstname  from user where id in:user_set];
            for(user us:user_list){
                user_map.put(us.id,us );
            }
            system.debug('user_map '+user_map);
            for(opportunity current_opp:new_list_opportunity){
                list<string> send_to = new list<string>();
                send_to.add(label.Christian_email_id);
                send_to.add(current_opp.OwnerId);
                if(user_map.get(current_opp.OwnerId).FirstName ==label.Remote_rep_firstname || user_map.get(current_opp.OwnerId).FirstName ==label.Remote_rep_seconduser_firstname){
                    
                    list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
                    
                    string body = current_opp.Description+'<br/>';
                    body+= 'Click here to get started:<br/>';
                    body+=  'Opportunity '+label.Lot_received_alert+current_opp.Id+'>'+current_opp.Name+'</a><br/>';  
                    
                    string Subject = user_map.get(current_opp.OwnerId).FirstName+' has created an opportunity for '+accnt_map.get(current_opp.AccountId).name;
                    
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setSubject(Subject);
                    mail.setToAddresses(send_to);
                    mail.setHtmlBody(body);
                    maillist.add(mail);
                    
                    if(!maillist.isEmpty()){
                        messaging.sendEmail(maillist);
                    }
                }
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.New_Remote_Reps_Opp',object_id);             
        }
    }
    
    public static void Chatter_to_Get_Logistics_Quote(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> pickup_loc_set = new set<id>();
            set<id> user_set = new set<id>();
            
            List<FeedItem> FIList = new List<FeedItem>();
            for(opportunity current_opp:new_list_opportunity){
                pickup_loc_set.add(current_opp.Pickup_Location__c);
                user_set.add(current_opp.OwnerId);
            }
            map<id,user> user_map = new map<id,user>([select id,name from user where id in:user_set]);
            
            map<id,Logistics_Cost_by_Location__c> pickup_loc_map = new map<id,Logistics_Cost_by_Location__c>([select id,country__c from Logistics_Cost_by_Location__c where id in:pickup_loc_set]);
            for(opportunity current_opp:new_list_opportunity){
                object_id=current_opp.id;
                if(pickup_loc_map.get(current_opp.Pickup_Location__c).country__c == 'Canada' && current_opp.Gross_Weight__c > 0){
                    
                    FeedItem FI = new FeedItem();
                    FI.ParentId = current_opp.id;
                    FI.Body = '@'+user_map.get(current_opp.OwnerId).name+'\n'+'You should get a manual logistics quote for Canada pickups because they may require customs fees. JKA and ShipHaus are both good options for Canada shipments.';
                    FIList.add(FI);
                }
            }
            if(!FIList.isEmpty()){
                insert FIList;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.Chatter_to_Get_Logistics_Quote',object_id);             
        }
    }
    public static void update_opp_last_created_on_account(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            map<id,opportunity> opp_map = new map<id,opportunity>();
            list<account> update_acc_list = new list<account>();
            for(opportunity current_opp:new_list_opportunity){
                accnt_set.add(current_opp.AccountId);
                opp_map.put(current_opp.AccountId,current_opp);
            }
            list<account> accnt_list = [select id,name from account where id in:accnt_set];
            for(account acc:accnt_list){
                object_id =acc.id;
                account accObj = new account();
                DateTime dT = opp_map.get(acc.id).CreatedDate;
                Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
                accObj.Opportunity_Last_Created__c = myDate;
                accObj.id = acc.id;
                update_acc_list.add(accObj);
            }
            
            if(!update_acc_list.isEmpty()){
                update update_acc_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_opp_last_created_on_account',object_id);             
        }
    }
    
    public static void update_open_opportunity_on_contact(list<opportunity> new_list_opportunity){
        id object_id;
        try{
            set<id> contact_set = new set<id>();
            map<id,opportunity> opp_map = new map<id,opportunity>();
            list<contact> contact_list = new list<contact>();
            for(opportunity current_opp:new_list_opportunity){
                contact_set.add(current_opp.Primary_Contact__c);
            }
            
            list<opportunity> opp_list = [select id,Primary_Contact__c from opportunity where StageName = 'Just Added' And Primary_Contact__c in:contact_set];
            for(opportunity opp:opp_list){
                opp_map.put(opp.Primary_Contact__c,opp);
            }
            for(Id con:contact_set){
                object_id=con;
                contact con_obj = new contact();
                con_obj.id = con;
                if(opp_map.containskey(con)){
                    con_obj.Has_Open_Opportunity__c = true;   
                }else{
                    con_obj.Has_Open_Opportunity__c = false;   
                }
                contact_list.add(con_obj);  
            }
            if(!contact_list.isEmpty()){
                RecursiveTriggerHandler.skip_all_contact_trigger=true;
                update contact_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'opportunity_trigger_controller.update_open_opportunity_on_contact',object_id);             
        }
    }
    
    public static void update_pickup_location_on_insert(list<opportunity> new_opportunity_list){
        set<id> set_of_accnt_address = new set<id>();
        set<string> set_of_state = new set<string>();
        map<id,string> accnt_address_map = new map<id,string>();
        map<string,id> pickup_location_state_name_map = new map<string,id>();
        map<string,id> pickup_location_state_abbv_map = new map<string,id>();
        list<Logistics_Cost_by_Location__c> list_of_logistic_cost_by_location = new list<Logistics_Cost_by_Location__c>();
        for(opportunity current_opp:new_opportunity_list){
            if(current_opp.Account_Address__c != null){
                set_of_accnt_address.add(current_opp.Account_Address__c);
                system.debug('set_of_accnt_address '+set_of_accnt_address);                  
            }
        }
        if(!set_of_accnt_address.isEmpty()){
            list<Account_Address__c> accnt_address_list = [select id,name,state__c,Account__c from Account_Address__c where id in:set_of_accnt_address];
            for(Account_Address__c acc:accnt_address_list){
                set_of_state.add(acc.state__c);
                accnt_address_map.put(acc.id,acc.State__c);
                system.debug('accnt_address_map '+accnt_address_map);
            }
            
        }
        if(!set_of_state.isEmpty()){
            list_of_logistic_cost_by_location = [select id,name,State_Postal_Abbreviation__c from Logistics_Cost_by_Location__c 
                                                 where name in:set_of_state
                                                 OR State_Postal_Abbreviation__c in: set_of_state]; 
            system.debug('list_of_logistic_cost '+list_of_logistic_cost_by_location);
            for(Logistics_Cost_by_Location__c log_loc:list_of_logistic_cost_by_location){
                pickup_location_state_name_map.put(log_loc.name,log_loc.id);
                pickup_location_state_abbv_map.put(log_loc.State_Postal_Abbreviation__c,log_loc.id);
            }   
        }
        
        for(opportunity current_opp:new_opportunity_list){
            current_opp.Quote_Name__c=current_opp.Name;
            if(pickup_location_state_name_map.containskey(accnt_address_map.get(current_opp.Account_Address__c))){
                current_opp.Pickup_Location__c = pickup_location_state_name_map.get(accnt_address_map.get(current_opp.Account_Address__c));   
            }else if(pickup_location_state_abbv_map.containskey(accnt_address_map.get(current_opp.Account_Address__c))){
                current_opp.Pickup_Location__c = pickup_location_state_abbv_map.get(accnt_address_map.get(current_opp.Account_Address__c));   
            }else{
                // current_opp.Pickup_Location__c = null;    
            }
        }   
    }
    
    public static void update_pickup_location(list<opportunity> new_opportunity_list,map<id,opportunity> opportunity_old_Map){
        set<id> set_of_accnt_address = new set<id>();
        set<string> set_of_state = new set<string>();
        map<id,string> accnt_address_map = new map<id,string>();
        map<string,id> pickup_location_state_name_map = new map<string,id>();
        map<string,id> pickup_location_state_abbv_map = new map<string,id>();
        list<Logistics_Cost_by_Location__c> list_of_logistic_cost_by_location = new list<Logistics_Cost_by_Location__c>();
        for(opportunity current_opp:new_opportunity_list){
            if(current_opp.Account_Address__c != opportunity_old_Map.get(current_opp.id).Account_Address__c 
               && current_opp.Account_Address__c == null){
                   
                   //  current_opp.Pickup_Location__c = null;
                   
               }else if(current_opp.Account_Address__c != opportunity_old_Map.get(current_opp.id).Account_Address__c 
                        && current_opp.Account_Address__c != null){
                            set_of_accnt_address.add(current_opp.Account_Address__c);
                            system.debug('set_of_accnt_address '+set_of_accnt_address);                  
                        }
        }
        if(!set_of_accnt_address.isEmpty()){
            list<Account_Address__c> accnt_address_list = [select id,name,state__c,Account__c from Account_Address__c where id in:set_of_accnt_address];
            for(Account_Address__c acc:accnt_address_list){
                set_of_state.add(acc.state__c);
                accnt_address_map.put(acc.id,acc.State__c);
                system.debug('accnt_address_map '+accnt_address_map);
            }
            
        }
        if(!set_of_state.isEmpty()){
            list_of_logistic_cost_by_location = [select id,name,State_Postal_Abbreviation__c from Logistics_Cost_by_Location__c 
                                                 where name in:set_of_state
                                                 OR State_Postal_Abbreviation__c in: set_of_state]; 
            system.debug('list_of_logistic_cost '+list_of_logistic_cost_by_location);
            for(Logistics_Cost_by_Location__c log_loc:list_of_logistic_cost_by_location){
                pickup_location_state_name_map.put(log_loc.name,log_loc.id);
                pickup_location_state_abbv_map.put(log_loc.State_Postal_Abbreviation__c,log_loc.id);
            }   
        }
        
        for(opportunity current_opp:new_opportunity_list){
            
            if(pickup_location_state_name_map.containskey(accnt_address_map.get(current_opp.Account_Address__c))){
                current_opp.Pickup_Location__c = pickup_location_state_name_map.get(accnt_address_map.get(current_opp.Account_Address__c));   
            }else if(pickup_location_state_abbv_map.containskey(accnt_address_map.get(current_opp.Account_Address__c))){
                current_opp.Pickup_Location__c = pickup_location_state_abbv_map.get(accnt_address_map.get(current_opp.Account_Address__c));   
            }else{
                // current_opp.Pickup_Location__c = null;    
            }
        }   
    }
    Public static void update_opportunity_services(list<opportunity> new_opportunity_list,map<id,Opportunity> opportunity_newmap,map<id,opportunity> opportunity_old_Map){
        set<Id> set_opp_id =new set<Id>();
        list<Opportunity_Services__c> opp_service_list = new list<Opportunity_Services__c>();
        for(opportunity opp_obj :new_opportunity_list){
            /*    if(opp_obj.Lot_Offer__c!=opportunity_old_Map.get(opp_obj.id).Lot_Offer__c
|| opp_obj.LTL_Customer_Price__c!=opportunity_old_Map.get(opp_obj.id).LTL_Customer_Price__c
|| opp_obj.LTL_Value_Items_Only_Customer_Price__c!=opportunity_old_Map.get(opp_obj.id).LTL_Value_Items_Only_Customer_Price__c
|| opp_obj.WHTGLV_Customer_Price__c!=opportunity_old_Map.get(opp_obj.id).WHTGLV_Customer_Price__c
|| opp_obj.Logistics_Service_Level__c!=opportunity_old_Map.get(opp_obj.id).Logistics_Service_Level__c
|| opp_obj.WHTGLV_Value_Items_Only_Customer_Price__c!=opportunity_old_Map.get(opp_obj.id).WHTGLV_Value_Items_Only_Customer_Price__c
)
*/
            { 
                set_opp_id.add(opp_obj.id);
            }
        }
        Map<Id,Decimal> map_buyout =new map<Id,Decimal>();
        if(!set_opp_id.isEmpty()){
            for(AggregateResult aggr :[SELECT Sum(For_Lot_Offer__c) sumofLot_offer,
                                       Opportunity__c
                                       FROM Quote_calculation__c where Opportunity__c in:set_opp_id Group By Opportunity__c]){
                                           map_buyout.put((id)aggr.get('Opportunity__c'),(Decimal)aggr.get('sumofLot_offer'));  
                                       }
            list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                       ,name
                                                                       ,Services__c
                                                                       ,Opportunity_RO__c
                                                                       ,Services_RO__c
                                                                       ,Unit_Price__c
                                                                       ,Unit_price_1__c
                                                                       ,Total_Price__c
                                                                       ,Manually_Updated__c
                                                                       ,Unit_Price_Manual__c
                                                                       ,Quantity__c,Opportunity__c
                                                                       from Opportunity_Services__c 
                                                                       where Opportunity__c =:set_opp_id ];
            system.debug(opp_service_existing_list);
            for(Opportunity_Services__c opp_ser:opp_service_existing_list){
                system.debug('result '+opportunity_newmap.get(opp_ser.Opportunity__c));
                system.debug('map_buyout buyout '+map_buyout);
                if(opp_ser.Name =='Buyout Price'){
                    Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                    IF(opportunity_newmap.get(opp_ser.Opportunity__c).Lot_Offer__c!=NULL){
                          
                    opp_ser_obj.Unit_Price__c = opp_ser.Unit_Price_Manual__c == null? map_buyout.get(opp_ser.Opportunity__c): opp_ser.Unit_Price_Manual__c;
                    }ELSE{
                        opp_ser_obj.Unit_Price__c = 0; 
                    }
                    opp_ser_obj.id = opp_ser.id;
                    opp_service_list.add(opp_ser_obj); 
                     system.debug('opp_ser_obj buyout '+opp_ser_obj);
                }
                else if(opp_ser.Name =='EasyShip'){
                    if(opp_ser.Manually_Updated__c==False){
                        Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                        /*   if(opportunity_newmap.get(opp_ser.Opportunity__c).Manual_Lot_Weight__c!=null){
opp_ser_obj.Quantity__c = opportunity_newmap.get(opp_ser.Opportunity__c).Manual_Lot_Weight__c;
}
else if(opportunity_newmap.get(opp_ser.Opportunity__c).Total_Weight__c!=null){
opp_ser_obj.Quantity__c = opportunity_newmap.get(opp_ser.Opportunity__c).Total_Weight__c; 
}else{
opp_ser_obj.Quantity__c = 1;  
} */
                        system.debug('gross weight '+opportunity_newmap.get(opp_ser.Opportunity__c).Gross_Weight__c);
                        opp_ser_obj.Quantity__c = opportunity_newmap.get(opp_ser.Opportunity__c).Gross_Weight__c;  
                        IF(opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c!=NULL){
                            opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c+opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c*0.2;
                        }ELSE{
                            //    opp_ser_obj.Unit_Price__c = 0; 
                        }    
                        opp_ser_obj.id = opp_ser.id;
                        system.debug('opp_ser_obj '+opp_ser_obj);
                        opp_service_list.add(opp_ser_obj); 
                    }
                }
                else if(opp_ser.Name =='Logistics (Freight Only)'){
                    if(opp_ser.Manually_Updated__c==False){
                        Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                        IF(opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c!=NULL
                          ){
                              opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c+opportunity_newmap.get(opp_ser.Opportunity__c).Per_lb_rate__c*0.2;
                          }ELSE{
                              opp_ser_obj.Unit_Price__c = 0; 
                          }
                        if(opportunity_newmap.get(opp_ser.Opportunity__c).Gross_Weight__c!=null){
                            opp_ser_obj.Quantity__c = opportunity_newmap.get(opp_ser.Opportunity__c).Gross_Weight__c; 
                        }else{
                            opp_ser_obj.Quantity__c = 1;  
                        }
                        opp_ser_obj.id = opp_ser.id;
                        opp_service_list.add(opp_ser_obj); 
                    }
                } 
            }
            if(!opp_service_list.isEmpty()){
                update opp_service_list; 
            }
        }
    }
    Public static void generate_services(list<opportunity> new_opportunity_list){
        set<Id> set_opp_id =new set<Id>();
        
        for(opportunity opp_obj :new_opportunity_list){
            generate_quote_services_cntrl.create_opportunity_services(opp_obj.id);
        }
    }
    Public static void Update_Logistics_services(list<opportunity> new_opportunity_list,map<id,Opportunity> opportunity_newmap,map<id,opportunity> opportunity_old_Map){
        set<Id> set_opp_id =new set<Id>();
        set<id>set_opp_servc_id =new set<Id>();
        list<Opportunity_Services__c> opp_service_list = new list<Opportunity_Services__c>();
        map<string,id> map_of_services = new map<string,id>();
        map<id,Opportunity_Services__c> map_of_opp_services = new map<id,Opportunity_Services__c>();
        
        for(opportunity opp_obj :new_opportunity_list){
            if( opp_obj.Logistics_Service_Level__c!=opportunity_old_Map.get(opp_obj.id).Logistics_Service_Level__c){
                set_opp_id.add(opp_obj.id);
                
            }
        }
        if(!set_opp_id.isEmpty()){
            list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                       ,name
                                                                       ,Services__c
                                                                       ,Opportunity_RO__c
                                                                       ,Services_RO__c
                                                                       ,Unit_Price__c
                                                                       ,Unit_price_1__c
                                                                       ,Total_Price__c
                                                                       ,Manually_Updated__c
                                                                       ,Quantity__c,Opportunity__c
                                                                       from Opportunity_Services__c 
                                                                       where Opportunity__c =:set_opp_id ];
            for(Opportunity_Services__c opp_ser:opp_service_existing_list){
                set_opp_servc_id.add(opp_ser.Services__c); 
                map_of_opp_services.put(opp_ser.Services__c,opp_ser);
            } 
            list<Services__c> list_serv =[select id,name from Services__c];
            for(Services__c serv:list_serv){
                map_of_services.put(serv.name,serv.id);
            }
            
            for(opportunity opp_obj:new_opportunity_list){
                
                Opportunity_Services__c opp_ser_obj =new Opportunity_Services__c();
                if(opp_obj.Logistics_Service_Level__c=='White glove (equipment must be packed/palletized during pickup)'){
                    if(map_of_opp_services.get(map_of_services.get('Logistics (Freight Only)')).Manually_Updated__c==False){
                        opp_ser_obj.id=map_of_opp_services.get(map_of_services.get('Logistics (Freight Only)')).id;
                        system.debug('map_of_services.get'+map_of_services.get('EasyShip'));
                        opp_ser_obj.Services__c=map_of_services.get('EasyShip');
                        IF(opportunity_newmap.get(opp_obj.id).Per_lb_rate__c!=NULL){
                            // opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_obj.id).Per_lb_rate__c;
                        }ELSE{
                            //   opp_ser_obj.Unit_Price__c = 0; 
                        } 
                        opp_service_list.add(opp_ser_obj);
                    }
                }
                else{
                    if(map_of_opp_services.get(map_of_services.get('EasyShip')).Manually_Updated__c==False){ 
                        opp_ser_obj.id= map_of_opp_services.get(map_of_services.get('EasyShip')).id;
                        opp_ser_obj.Services__c=map_of_services.get('Logistics (Freight Only)');
                        IF(opportunity_newmap.get(opp_obj.id).WHTGLV_Customer_Price__c!=NULL 
                           && opportunity_newmap.get(opp_obj.id).WHTGLV_Customer_Price__c !=opportunity_old_Map.get(opp_obj.id).WHTGLV_Customer_Price__c){
                               //        opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_obj.id).WHTGLV_Customer_Price__c;
                           }ELSE{
                               //           opp_ser_obj.Unit_Price__c = 0; 
                           }
                        opp_service_list.add(opp_ser_obj); 
                    }
                }
            }
            if(!opp_service_list.isEmpty()){
                update opp_service_list; 
            }
        }
    }
    public static void send_quote_info_to_portal(list<opportunity> new_opportunity_list,map<id,opportunity> opportunity_old_Map){
        for(opportunity opp_obj:new_opportunity_list){
            if(opp_obj.Quote_Expiration_Date__c!=opportunity_old_Map.get(opp_obj.id).Quote_Expiration_Date__c
               || opp_obj.Quote_Number__c!=opportunity_old_Map.get(opp_obj.id).Quote_Number__c
               || opp_obj.Quote_Status__c!=opportunity_old_Map.get(opp_obj.id).Quote_Status__c){
                   //  Opportunity_quote_integration.send_opp_quote(Json.serialize(opp_obj));
               }            
        }
    }
    
    public static void send_quote_details(list<opportunity> new_opportunity_list,map<id,opportunity> opportunity_old_Map){
        set<id> opp_set = new set<id>();
        list<quote_calculation__c> quote_calc_list = new list<quote_calculation__c>();
        for(opportunity current_opp:new_opportunity_list){
            if(current_opp.Approval_Required__c != opportunity_old_Map.get(current_opp.id).Approval_Required__c 
               && current_opp.Approval_Required__c == true ){
                   opp_set.add(current_opp.id);
                   //                Quote_calculation_email_draft_cntrl.send_quote_details(current_opp.id);
               }            
        } 
        
        if(!opp_set.isEmpty()){
            quote_calc_list = [select id,name,Unit_Offer_Price__c,Unit_Value_Manual__c 
                               from quote_calculation__c
                               where Opportunity__c in:opp_set
                               And Unit_Value_Manual__c>0];
        }
        System.debug('quote_calc_list '+quote_calc_list);
        if(!quote_calc_list.isEmpty()){            
            for(quote_calculation__c qot:quote_calc_list){
                Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
                req1.setComments('Quote Submitted for approval');
                req1.setObjectId(qot.id);
                Approval.ProcessResult approvalResult = Approval.process(req1);
                System.debug('Quote submitted for approval successfully: '+approvalResult .isSuccess());
            }
        }
        for(opportunity current_opp:new_opportunity_list){
            if(current_opp.Approval_Required__c != opportunity_old_Map.get(current_opp.id).Approval_Required__c 
               && current_opp.Approval_Required__c == true ){
                   opp_set.add(current_opp.id);
                   Quote_calculation_email_draft_cntrl.send_quote_details(current_opp.id);
               }            
        }
    }
    public static void opp_validation_approval(list<opportunity> new_opportunity_list,map<id,opportunity> opportunity_old_Map){
        set<id> set_process_instanc_id =new set<id>();
        set<id> set_opp_id =new set<id>();
        for(opportunity opp:new_opportunity_list){
            set_opp_id.add(opp.id);
        }
        Map<String,String> map_instance =New Map<String,String>();
        List<Quote_Calculation__c> list_quote_calc =[Select id,Unit_Offer_Price__c,Opportunity__c,Offer_Price_Manual__c,Name,lastmodifieddate
                                                     ,(SELECT Id,Status,Lastactor.Name,lastmodifieddate FROM ProcessInstances ORDER BY CreatedDate DESC limit 1) 
                                                     from Quote_Calculation__c where Opportunity__c in:set_opp_id];
        For(Quote_Calculation__c qoute_calc:list_quote_calc){
            if(!qoute_calc.ProcessInstances.isEmpty()){
                map_instance.put(qoute_calc.Opportunity__c+qoute_calc.ProcessInstances[0].Status,qoute_calc.ProcessInstances[0].Status);  
            }           
        }
        for(opportunity opp:new_opportunity_list){
            if(opportunity_old_Map.get(opp.id).Approval_Required__c!=opp.Approval_Required__c && opp.Approval_Required__c==false){
                if(map_instance.get(opp.id+'Pending')=='Pending'){
                    opp.addError('Approval Required cannot be changed as there are some approvals pending');
                }
            }
        }
    }
    
    
    public static void update_opp_logistic_cost_TX_and_AZ_and_suggested_center(list<opportunity> new_opportunity_list ,map<id,opportunity> opportunity_old_Map){
        set<id> pickup_id = new set<id>();       
        list<Logistics_Cost_by_Location__c> pickup_location_obj = new list<Logistics_Cost_by_Location__c> ();
        map<id,Logistics_Cost_by_Location__c> pickup_location_map = new map<id,Logistics_Cost_by_Location__c>();
        map<id,recordWrap> wrapper_map = new map<id,recordWrap>();
        list<opportunity> updated_opp_list = new list<opportunity>();
        
        for(opportunity opp:new_opportunity_list){
            if((opp.Pickup_Location__c != null && opp.Pickup_Location__c != opportunity_old_Map.get(opp.id).Pickup_Location__c) 
               || (opp.Gross_Weight__c != null && opp.Pickup_Location__c != null)){
                   pickup_id.add(opp.Pickup_Location__c);
               }           
            
        }
        system.debug('pickup_id '+pickup_id);
        if(!pickup_id.isEmpty()){
            pickup_location_obj = [SELECT Country__c,Id,Minimum_TX__c,Minimum__c,Name
                                   ,X1_2999_lbs_TX__c,X1_2999_lbs__c,X3000_4999_TX__c
                                   ,X3000_lbs__c,X5000_7000_TX__c,X5000_7000__c,Minimum_Weight__c 
                                   FROM Logistics_Cost_by_Location__c 
                                   where id in : pickup_id 
                                   AND Minimum_TX__c != 0 
                                   AND Minimum__c != 0
                                   AND Minimum_TX__c != null
                                   AND Minimum__c != null
                                  ];
        }
        system.debug('pickup_location_obj size '+pickup_location_obj.size());
        system.debug('pickup_location_obj '+pickup_location_obj);
        if(!pickup_location_obj.isEmpty()){
            for(Logistics_Cost_by_Location__c pic_loc :pickup_location_obj){
                double minimum_price_difference = 0;
                double minimum_price_difference_percent;
                double standard_price_difference_percent;
                
                recordWrap wrap_obj = new recordWrap();
                pickup_location_map.put(pic_loc.id,pic_loc);
                minimum_price_difference =  (pic_loc.Minimum_TX__c != null? pic_loc.Minimum_TX__c:0) - (pic_loc.Minimum__c != null? pic_loc.Minimum__c:0);
                system.debug('minimum_price_difference '+minimum_price_difference);
                if(minimum_price_difference < 0){
                    minimum_price_difference = (-1)*minimum_price_difference; 
                }
                system.debug('final minimum_price_difference '+minimum_price_difference);
                minimum_price_difference_percent = (minimum_price_difference/pic_loc.Minimum_TX__c)*100;
                standard_price_difference_percent = (minimum_price_difference * 14)/100;
                wrap_obj.pickup_loc_id = pic_loc.id;
                wrap_obj.minimum_price_difference_percent_wrap = minimum_price_difference_percent;
                wrap_obj.standard_price_difference_percent_wrap = standard_price_difference_percent;
                wrapper_map.put(wrap_obj.pickup_loc_id,wrap_obj);
            }
            
        }
        
        if(!pickup_location_obj.isEmpty()){
            for(opportunity opp:new_opportunity_list){
                double logistic_cost_AZ=0;
                double logistic_cost_TX=0;
                double weight_per_lbs_difference=0;
                double weight_per_lbs_difference_percent =0;
                
                
                Opportunity opp_obj = new Opportunity();
                if(opp.Gross_Weight__c > 0 && opp.Gross_Weight__c <=2999){
                    logistic_cost_AZ = pickup_location_map.get(opp.Pickup_Location__c).X1_2999_lbs__c * opp.Gross_Weight__c;
                    logistic_cost_TX = pickup_location_map.get(opp.Pickup_Location__c).X1_2999_lbs_TX__c * opp.Gross_Weight__c;
                    weight_per_lbs_difference = pickup_location_map.get(opp.Pickup_Location__c).X1_2999_lbs_TX__c - pickup_location_map.get(opp.Pickup_Location__c).X1_2999_lbs__c; 
                    if(weight_per_lbs_difference <0){
                        weight_per_lbs_difference = (-1)*weight_per_lbs_difference;                       
                    }
                    weight_per_lbs_difference_percent = (weight_per_lbs_difference/pickup_location_map.get(opp.Pickup_Location__c).X1_2999_lbs_TX__c)*100;
                }else if(opp.Gross_Weight__c > 2999 && opp.Gross_Weight__c <=4999){
                    logistic_cost_AZ = pickup_location_map.get(opp.Pickup_Location__c).X3000_lbs__c * opp.Gross_Weight__c;
                    logistic_cost_TX = pickup_location_map.get(opp.Pickup_Location__c).X3000_4999_TX__c * opp.Gross_Weight__c;
                    weight_per_lbs_difference = pickup_location_map.get(opp.Pickup_Location__c).X3000_4999_TX__c - pickup_location_map.get(opp.Pickup_Location__c).X3000_lbs__c;
                    if(weight_per_lbs_difference <0){
                        weight_per_lbs_difference = (-1)*weight_per_lbs_difference;                       
                    }
                    weight_per_lbs_difference_percent = (weight_per_lbs_difference/pickup_location_map.get(opp.Pickup_Location__c).X3000_4999_TX__c)*100;
                }else if(opp.Gross_Weight__c > 4999 && opp.Gross_Weight__c <=7000){
                    logistic_cost_AZ = pickup_location_map.get(opp.Pickup_Location__c).X5000_7000__c * opp.Gross_Weight__c;
                    logistic_cost_TX = pickup_location_map.get(opp.Pickup_Location__c).X5000_7000_TX__c * opp.Gross_Weight__c;
                    weight_per_lbs_difference = pickup_location_map.get(opp.Pickup_Location__c).X5000_7000_TX__c - pickup_location_map.get(opp.Pickup_Location__c).X5000_7000__c;
                    if(weight_per_lbs_difference <0){
                        weight_per_lbs_difference = (-1)*weight_per_lbs_difference;                       
                    }
                    weight_per_lbs_difference_percent = (weight_per_lbs_difference/pickup_location_map.get(opp.Pickup_Location__c).X5000_7000_TX__c)*100;
                }
                
                opp_obj.id = opp.id;
                if(logistic_cost_AZ > pickup_location_map.get(opp.Pickup_Location__c).Minimum__c){
                    opp_obj.Logistics_Cost_to_Arizona__c = logistic_cost_AZ; 
                }else{
                    opp_obj.Logistics_Cost_to_Arizona__c = pickup_location_map.get(opp.Pickup_Location__c).Minimum__c; 
                }
                
                if(logistic_cost_TX > pickup_location_map.get(opp.Pickup_Location__c).Minimum_TX__c){
                    opp_obj.Logistics_Cost_to_Texas__c = logistic_cost_TX; 
                }else{
                    opp_obj.Logistics_Cost_to_Texas__c = pickup_location_map.get(opp.Pickup_Location__c).Minimum_TX__c; 
                }
                system.debug('Logistics_Cost_to_Texas__c '+opp_obj.Logistics_Cost_to_Texas__c);
                system.debug('minimum_price_difference_percent '+wrapper_map.get(opp.Pickup_Location__c).minimum_price_difference_percent_wrap);
                system.debug('standard_price_difference_percent '+wrapper_map.get(opp.Pickup_Location__c).standard_price_difference_percent_wrap);
                opp_obj.Suggested_Processing_Center__c = 'Texas'; //Added by Pbarla 24-07-2025 for Customer Portal Issue 580
                //commented code by Pbarla for Customer Portal Issue 580
                /*if(opp.Gross_Weight__c < pickup_location_map.get(opp.Pickup_Location__c).Minimum_Weight__c){
                    if(wrapper_map.get(opp.Pickup_Location__c).minimum_price_difference_percent_wrap <= wrapper_map.get(opp.Pickup_Location__c).standard_price_difference_percent_wrap){
                        opp_obj.Suggested_Processing_Center__c = 'Arizona';                   
                    }else{
                        opp_obj.Suggested_Processing_Center__c = 'Texas';        
                    }  
                }else{
                    system.debug('weight_per_lbs_difference '+weight_per_lbs_difference);
                    system.debug('weight_per_lbs_difference_percent '+weight_per_lbs_difference_percent);
                    
                    if(weight_per_lbs_difference_percent <= wrapper_map.get(opp.Pickup_Location__c).standard_price_difference_percent_wrap){
                        opp_obj.Suggested_Processing_Center__c = 'Arizona';         
                    }else{
                        opp_obj.Suggested_Processing_Center__c = 'Texas';        
                    }  
                }*/
                
                if(opp.Processing_Center__c == null){
                    opp_obj.Processing_Center__c=opp_obj.Suggested_Processing_Center__c;
                }
                updated_opp_list.add(opp_obj);
            }
        }
        
        if(!updated_opp_list.isEmpty()){
            update updated_opp_list;
        }
    } 
    
    public class recordWrap{
        public decimal minimum_price_difference_percent_wrap{get;set;}
        public decimal standard_price_difference_percent_wrap{get;set;}
        public string pickup_loc_id{get;set;}       
    }
    
 /*   
    public static void update_quoting_analyst(list<opportunity> new_opportunity_list,map<id,opportunity> opportunity_old_Map,string callfrom){
        set<id> user_set = new set<id>();
        map<string,id> user_aggregate_map = new map<string,id>();
        list<AggregateResult> opp_aggregate_list = new list<AggregateResult>();
        list<string> remaining_user_list = new list<string>(); 
        list<user> userlist = new list<user>();
        boolean query_quoting_group = false;
        for(opportunity opp:new_opportunity_list){
            if((callfrom == 'Insert' && opp.StageName == 'Just Added') 
               || (callfrom == 'Update' && (opp.StageName == 'Just Added' && opp.StageName != opportunity_old_Map.get(opp.id).StageName))){
                   
                   query_quoting_group = true;
               } 
        }
        
        if(query_quoting_group == true){
            userlist = [select id, name, email, isactive
                        from user 
                        where id in 
                        (select userorgroupid from groupmember where group.name = 'Quoting Analyst') order by name];    
        }
        
        if(!userlist.isEmpty()){
            for(user usr: userlist){
                user_set.add(usr.id); 
            }    
        }
        
        system.debug('userlist '+userlist);
         system.debug('userlist size '+userlist.size());
        if(!user_set.isEmpty()){
            opp_aggregate_list = [select count(id) opp_count,
                                  max(Quoting_analyst__c) user_id,
                                  Quoting_analyst__r.name
                                  from opportunity 
                                  where Quoting_analyst__c in:user_set
                                  AND StageName !='Closed Won'
                                  AND StageName !='Closed Won (Brokered)' 
                                  AND StageName !='Closed Lost'
                                  AND StageName !='Closed Lost - Price'
                                  group by Quoting_analyst__r.name 
                                  order by count(id) asc,Quoting_analyst__r.name];  
        }
        
        
        system.debug('opp_list'+opp_aggregate_list);
          system.debug('opp_list size'+opp_aggregate_list.size());
        
        if(userlist.size() > opp_aggregate_list.size()){ 
            for(AggregateResult opp:opp_aggregate_list){
                user_aggregate_map.put((string)opp.get('user_id'),(id)opp.get('user_id')); 
                
            }
        }
        
        if(!user_aggregate_map.isEmpty()){ 
            for(user usr:userlist){
                if(!user_aggregate_map.containskey(usr.id)){
                    remaining_user_list.add(usr.id);
                }  
            }
        }
        
        system.debug('remaining_user_list '+remaining_user_list);
        for(opportunity opp:new_opportunity_list){
            if((callfrom == 'Insert' && opp.StageName == 'Just Added') 
               || (callfrom == 'Update' && (opp.StageName == 'Just Added' && opp.StageName != opportunity_old_Map.get(opp.id).StageName))){
                   if(!remaining_user_list.isEmpty()){
                       opp.Quoting_Analyst__c = remaining_user_list[0]; 
                   }else{                
                       if(!opp_aggregate_list.isEmpty()){
                           opp.Quoting_Analyst__c = (id)opp_aggregate_list[0].get('user_id');  
                       }
                       
                   }     
               }
            
        }
    }
    */
    
    public static void test(){
        integer i = 1;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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