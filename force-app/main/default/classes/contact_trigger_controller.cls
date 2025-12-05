public class contact_trigger_controller {

    public static void Customer_to_Account_Portal_Access_insert(list<contact> contactlist){
        set<id> accnt_set = new set<id>();
        list<account> updated_acc_list = new list<account>();
        for(contact con:contactlist){
            if(con.Customer_Portal_Access__c == true && con.AccountId != null && con.Account.Internal_brand__c!='Teladvance'){
                accnt_set.add(con.AccountId);
                system.debug('info sent to portal');
                if(con.Customer_Portal_Access__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
                SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, con.OwnerId, con.Name, con.AccountId);              
            }
            }
        }
        if(accnt_set.size()>0){
        list<Account> accnt_list = [select id,CustomerPortalAccess__c from account where id in:accnt_set];
      
        for(account acc:accnt_list){
            if(acc.CustomerPortalAccess__c ==false){
                
                Account accObj = new Account();
                accObj.id = acc.id;
                accObj.CustomerPortalAccess__c = true;
                updated_acc_list.add(accObj); 
            }
        }
        }
        if(updated_acc_list.size()>0){
            update updated_acc_list;
        }
    }
    
    public static void Customer_to_Account_Portal_Access_update(list<contact> contactlist,map<id,contact> oldmap){
        set<id> accnt_set = new set<id>();
        list<account> updated_acc_list = new list<account>();
        for(contact con:contactlist){
            if(con.Customer_Portal_Access__c!= oldmap.get(con.id).Customer_Portal_Access__c 
               			&& con.Customer_Portal_Access__c == true 
               			&& con.AccountId != null
              			&& con.Account.Internal_brand__c!='Teladvance'){
                accnt_set.add(con.AccountId);
                if(con.Customer_Portal_Access__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
                SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, con.OwnerId, con.Name, con.AccountId);              
            }
            }
        }
        if(accnt_set.size()>0){
        list<Account> accnt_list = [select id,CustomerPortalAccess__c from account where id in:accnt_set];
      
        for(account acc:accnt_list){
            if(acc.CustomerPortalAccess__c ==false){
                
                Account accObj = new Account();
                accObj.id = acc.id;
                accObj.CustomerPortalAccess__c = true;
                updated_acc_list.add(accObj); 
            }
            
        }
        }
        if(updated_acc_list.size()>0){
            update updated_acc_list;
        }
    }
    
    public static void phone_format(list<Contact> conlist){
        for(Contact con:conlist){
            if(con.Phone !=null){
                
                string phn=con.Phone.replaceAll('[^a-zA-Z0-9]',' ');
                string phnstr =phn.replaceAll( '\\s+', '');
                system.debug('con.Phone.isAlphaSpace() '+phnstr+' '+phnstr.isAlphaNumeric()); 
                if(con.Phone.length()==10){
                    con.Phone_US__c=con.Phone;
                }
                else if(con.Phone.length()>10 && phnstr.isNumeric()){
                    
                    con.Phone_US__c=phnstr.right(10);
                }
                else if(con.Phone.length()<10 || phnstr.isAlphaNumeric()){
                    con.Phone_US__c='';
                }
            }
        }
        
    }
    
     public static void Blank_title(list<Contact> conlist){
         for(Contact con:conlist){
             if(con.Title==null){
                 con.Low_Grade_Title__c=true; 
             }
         }
     }
    
    public static void update_Completed_Marketing_Segment(list<Contact> conlist, map<id,contact> oldmap){
        list<contact> updated_contact_list = new list<contact>();
        list<string> Last_Quickmail_Checkpoint_contains_list = new list<string>();
        list<string> complete_marketing_list = new list<string>();
        set<string> original_values = new set<string>();
        
        complete_marketing_list.add('Avail (First Contact)');
        complete_marketing_list.add('Avail (Unresponsive)');
        complete_marketing_list.add('Teladvance (First Contact)');
        complete_marketing_list.add('Teladvance (Unresponsive)');
        complete_marketing_list.add('ITADUSA (First Contact)');
        complete_marketing_list.add('ITADUSA (Unresponsive)');
        
        integer i;
        string complete_marketing_value;
        String joinedString;
        
        for(contact con:conlist){
            if(con.Last_Quickmail_Checkpoint__c != oldmap.get(con.id).Last_Quickmail_Checkpoint__c 
               && con.Last_Quickmail_Checkpoint__c != null)
            {
                list<string> marketing_value = new list<string>();
                for(string str:complete_marketing_list){
                    string checkpoint = con.Last_Quickmail_Checkpoint__c.touppercase();
                    if(checkpoint.contains(str.touppercase())){
                        marketing_value.add(str);
                    }  
                }
                
                complete_marketing_value =  string.join(marketing_value,';');
                joinedString = complete_marketing_value;
                if(con.Completed_Marketing_Segment__c != null){
                    
                    complete_marketing_value = complete_marketing_value+';'+con.Completed_Marketing_Segment__c ;
                    List<String> lstAlpha = complete_marketing_value.split(';');
                    for(string str11:lstAlpha){
                        original_values.add(str11);
                    }
                    joinedString = String.join(new List<String>(original_values), ';');
                }

               // contact conobj = new contact();
                con.Completed_Marketing_Segment__c = joinedString;
              //  conobj.id = con.id;
              //  updated_contact_list.add(conobj);
            }
        }
        
        if(!updated_contact_list.isEmpty()){
         //   update updated_contact_list;
        }
    }
    
    public static void Interested_Date_Time_AND_Replied_Date_Time(list<contact> contactlist){
        for(contact con:contactlist){
            if(con.Outreach_Stage__c =='Interested'){
                con.Date_Time_Interested__c = system.now();
                
            }if(con.Outreach_Stage__c =='Replied'){
                con.Date_Time_Replied__c = system.now();
                
            } 
        }
    }
    public static void iswarm(list<contact> con_list){
        for(contact current_con:con_list){
            if(current_con.Outreach_stage__c =='Interested' || current_con.Outreach_stage__c =='Name Referral'
              || current_con.Warm__c=='Yes' || current_con.Have_Open_Tasks__c == true
              || current_con.IsCustomer__c==true || current_con.Customer_Portal_Access__c ==true 
              || current_con.Outreach_Stage__c =='Add to Warm Sequence'){
                current_con.IsWarm__c =true;
            }
        }
    }
    
    public static void update_outreach_stage(list<contact> con_list){
        for(contact current_con:con_list){
            if((current_con.Has_Open_Lot__c == true || current_con.Has_Open_Opportunity__c == true) 
               && current_con.Outreach_Stage__c !='Do Not Contact' 
                  && current_con.Outreach_Stage__c !='Exclude From Warm Sequences'){
               current_con.Outreach_Stage__c = 'Add to Warm Sequence'; 
            } 
        }
        
    }
    
 /*   public static void check_gravyard_email(list<Contact> conlist){
       set<string> email_set = new set<string>();
        for(contact con:conlist){
            if(con.Email != null){
               email_set.add(con.email); 
            }if(con.Email_2__c != null){
               email_set.add(con.Email_2__c); 
            }
        }
        
        list<Email_Graveyard__c> gravyard_list ;
        if(email_set.size()>0){
           gravyard_list = [select id,name from Email_Graveyard__c where name in:email_set];
        }
        
        if(gravyard_list.size()>0){
            for(contact con:conlist){
                con.adderror('please choose different email value');
            } 
        }
        
    }
 */
    
/*    
    
    public static void Alert_Rep_on_User_Login(list<contact> contact_list,map<id,contact> oldmap){
        set<id> accnt_set = new set<id>();
        set<id> user_set = new set<id>();
        for(contact con:contact_list){
            accnt_set.add(con.AccountId);
            user_set.add(con.OwnerId);
           
        }
        map<id,account> accnt_map = new map<id,account>([select id,name,ownerid from account where id in:accnt_set]);
        
        map<id,user> user_map = new map<id,user>([select id,isactive from user where id in:user_set]);
        
        for(contact con:contact_list){
            
            if(con.Last_Login__c != oldmap.get(con.id).Last_Login__c && accnt_map.get(con.AccountId).name !='Test2 Quote Account' && user_map.get(con.OwnerId).isactive == true){
                set<string> recepient_set = new set<string>();
                recepient_set.add(accnt_map.get(con.AccountId).ownerid);
                notifyUsers(recepient_set,con.Id,con.FirstName,con.LastName,accnt_map.get(con.AccountId).name); 
            } 
        }
    }
    
     private static void notifyUsers(Set<String> recipientsIds, id targetId ,string firstname ,string lastname,string accountname) {

        // Get the Id for our custom notification type
        CustomNotificationType notificationType = 
            [SELECT Id, DeveloperName 
             FROM CustomNotificationType 
             WHERE DeveloperName='User_Portal_Login'];
        
        // Create a new custom notification
        Messaging.CustomNotification notification = new Messaging.CustomNotification();

        // Set the contents for the notification
        notification.setTitle(firstname+' '+lastname +' just logged into portal' );
         notification.setBody(firstname+' '+lastname+' '+accountname +' just now logged into the portal');

        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(targetId);
        
        // Actually send the notification
        try {
            notification.send(recipientsIds);
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }
    public static void contact_record_typedown(list<contact> conlist){
        set<id> user_set = new set<id>();
        list<contact> contact_list = new list<contact>();
        
        for(contact con :conlist){
            system.debug('created by '+con.CreatedById);
            user_set.add(con.CreatedById);
        } 
        
             map<id,user> user_map = new map<id,user>([select id,email from user where id in:user_set]);
        
             system.debug('inside record type down outside loop');
               for(contact con :conlist){  
               if(user_map.get(con.CreatedById).email == 'Aliyah.Drye@availrecovery.com' || user_map.get(con.CreatedById).email == 'emmeline.shoemaker@availrecovery.com'){
                           
                              }    
            system.debug('user email --'+user_map.get(con.CreatedById).email);
          /*  if(user_map.get(con.CreatedById).email == 'dpkarora@gmail.com'){ 
                
                contact conObj = new contact();
                conObj.id = con.id;
                conObj.RecordTypeId = '0122E0000008mQcQAI';
                contact_list.add(conObj);
            }
        }
        
        if(contact_list.size()>0){
            update contact_list;
        }
        
        
    }
   
    // Active on AM1,but inactive on production
    public static void get_copy_of_current_sequence(list<contact> conlist){
        
        for(contact con :conlist){
            if(con.Outreach_Initial_Sequence_Name__c ==null && con.Outreach_Current_Sequence_Name__c != null){
                con.Outreach_Initial_Sequence_ID__c = con.Outreach_Current_Sequence_ID__c;
                con.Outreach_Initial_Sequence_Name__c = con.Outreach_Current_Sequence_Name__c;
                con.Initial_Sequence_Date__c = system.Today();
            }
        }
    }
*/
}