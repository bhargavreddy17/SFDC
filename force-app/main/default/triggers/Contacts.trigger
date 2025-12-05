trigger Contacts on Contact 
(before insert ,after insert, before update,after update) {
    if(RecursiveTriggerHandler.skip_all_contact_trigger || label.contact_trigger_switch=='true')
    {
        return;
    }
    if(Trigger.isbefore){
        if( Trigger.isInsert){
            Low_Grade_Title_Update.duplicate_email(Trigger.New); 
            //           contact_trigger_controller.check_gravyard_email(Trigger.New);
        }
        if (Trigger.isUpdate || Trigger.isInsert) {
            contact_trigger_controller.phone_format(Trigger.New);
            contact_trigger_controller.Blank_title(Trigger.New);
            contact_trigger_controller.Interested_Date_Time_AND_Replied_Date_Time(Trigger.New);
            contact_trigger_controller.iswarm(Trigger.New);
            contact_trigger_controller.update_outreach_stage(Trigger.New);
            
            if(Trigger.isUpdate)
            {
                contact_trigger_controller.update_Completed_Marketing_Segment(Trigger.New,Trigger.OldMap);
               
            }
            
            //  Low_Grade_Title_Update.duplicate_email(Trigger.New);
            //  Low_Grade_Title_Update.get_copy_of_current_sequence(Trigger.New);
            //  Low_Grade_Title_Update.contact_record_typedown(Trigger.New);
        }
    }
    
    if (Trigger.isAfter) {
        if ( Trigger.isInsert) {
            if(RecursiveTriggerHandler.isFirstTime){
                RecursiveTriggerHandler.isFirstTime = false;
                Low_Grade_Title_Update.grade_key(Trigger.New,Trigger.OldMap,'Insert');
            }
        }
        if(Trigger.isUpdate){
            if(RecursiveTriggerHandler.isFirstTime){
                RecursiveTriggerHandler.isFirstTime = false; 
                Low_Grade_Title_Update.grade_key(Trigger.New,Trigger.OldMap,'Trigger');
                Low_Grade_Title_Update.title_update_date(Trigger.New,Trigger.OldMap);
            }
        }
        if (Trigger.isInsert) {
            system.debug('inside after insert');
            contact_trigger_controller.Customer_to_Account_Portal_Access_insert(Trigger.New);
        } 
        if(Trigger.isUpdate){
            system.debug('inside after update');
            contact_trigger_controller.Customer_to_Account_Portal_Access_update(Trigger.New,Trigger.Oldmap);
        } 
        
        
        /*          Contact accObj = Trigger.New[0];
list<Id> accIdList = new list<id>();                                        
if(accObj.Customer_Portal_Access__c == true && accObj.AccountId != null){
accIdList.add(accObj.accountId);                                         
}
list<account> acc = [SELECT id, CustomerPortalAccess__c from Account WHERE Id =: accIdList];
for(Account a: acc){
a.CustomerPortalAccess__c = true;
}
update acc;
*/
        
        /*         if(accObj.Customer_Portal_Access__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
SendAccountinfotoPortal.SendContactinfotoPortal(accObj.Id, accObj.OwnerId, accObj.Name, accObj.AccountId);              
}
*/
        
        /*     
if (Trigger.isUpdate) {
for(contact con:trigger.new){
if(trigger.oldMap.get(con.Id).Customer_Portal_Access__c == True && qouteIntegrationServiceClass.sentFromQouteIntegration==false)
{
SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, con.OwnerId, con.Name, con.AccountId);              
}
*/
    }
}




/*trigger Contacts on Contact 
(before insert ,after insert , before update,after update) {
if(Trigger.isbefore){
if (Trigger.isUpdate || Trigger.isInsert) {
//  Low_Grade_Title_Update.duplicate_email(Trigger.New);
contact_trigger_controller.get_copy_of_current_sequence(Trigger.New);
contact_trigger_controller.Interested_Date_Time_AND_Replied_Date_Time(Trigger.New);
}
if(Trigger.isUpdate){
contact_trigger_controller.Alert_Rep_on_User_Login(Trigger.New,Trigger.OldMap);
}
}

if (Trigger.isAfter) {
if ( Trigger.isInsert) {
if(RecursiveTriggerHandler.isFirstTime){
RecursiveTriggerHandler.isFirstTime = false;
contact_trigger_controller.contact_record_typedown(Trigger.New);
Low_Grade_Title_Update.grade_key(Trigger.New,Trigger.OldMap,'Insert');
contact_trigger_controller.Customer_to_Account_Portal_Access(trigger.new);
}
}
if(Trigger.isUpdate){
if(RecursiveTriggerHandler.isFirstTime){
RecursiveTriggerHandler.isFirstTime = false; 
Low_Grade_Title_Update.grade_key(Trigger.New,Trigger.OldMap,'Trigger');
Low_Grade_Title_Update.title_update_date(Trigger.New,Trigger.OldMap);
contact_trigger_controller.Customer_to_Account_Portal_Access(trigger.new);
}
}
if (Trigger.isUpdate || Trigger.isInsert) {

Contact accObj = Trigger.New[0];
list<Id> accIdList = new list<id>();                                        
if(accObj.Customer_Portal_Access__c == true && accObj.AccountId != null){
accIdList.add(accObj.accountId);                                         
}
list<account> acc = [SELECT id, CustomerPortalAccess__c from Account WHERE Id =: accIdList];
for(Account a: acc){
a.CustomerPortalAccess__c = true;
}
update acc;

if(accObj.Customer_Portal_Access__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
SendAccountinfotoPortal.SendContactinfotoPortal(accObj.Id, accObj.OwnerId, accObj.Name, accObj.AccountId);              
}
}

if (Trigger.isUpdate) {
for(contact con:trigger.new){
if(trigger.oldMap.get(con.Id).Customer_Portal_Access__c == True && qouteIntegrationServiceClass.sentFromQouteIntegration==false)
{
SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, con.OwnerId, con.Name, con.AccountId);              
}
}
}
}
}*/