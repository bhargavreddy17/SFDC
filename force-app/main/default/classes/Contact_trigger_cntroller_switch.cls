public class Contact_trigger_cntroller_switch {

    public static void beforeInsert(list<contact> new_list_contact, list<contact> old_list_contact
                                    , map<id,contact> new_map_contact, map<id,contact> old_map_contact)
    {
        phone_format(new_list_contact);
        Blank_title(new_list_contact);
        Interested_Date_Time_AND_Replied_Date_Time(new_list_contact);
        iswarm(new_list_contact);
        update_outreach_stage(new_list_contact);
        duplicate_email(new_list_contact);
        contact_validation(new_list_contact);
        update_outreach_stage_based_on_open_task(new_list_contact);
    }
    
    public static void beforeupdate(list<contact> new_list_contact, list<contact> old_list_contact
                                    , map<id,contact> new_map_contact, map<id,contact> old_map_contact)
    {
        
        phone_format(new_list_contact);
        Blank_title(new_list_contact);
        Interested_Date_Time_AND_Replied_Date_Time(new_list_contact);
        iswarm(new_list_contact);
        update_outreach_stage(new_list_contact);
        update_Completed_Marketing_Segment(new_list_contact,old_map_contact);
        contact_validation(new_list_contact);
        update_outreach_stage_based_on_open_task(new_list_contact);
        
    }
    
    public static void beforedelete(list<contact> new_list_contact, list<contact> old_list_contact
                                    , map<id,contact> new_map_contact, map<id,contact> old_map_contact)
    {
        portalUpdateIntegration.sendDatatoPortal(old_list_contact[0].Id,'Delete');
       
    }
    
    public static void afterInsert(list<contact> new_list_contact, list<contact> old_list_contact
                                   , map<id,contact> new_map_contact, map<id,contact> old_map_contact)
    {
        Customer_to_Account_Portal_Access_insert(new_list_contact);
        grade_key(new_list_contact,old_map_contact,'Insert');
      
            }
    
    public static void afterUpdate(list<contact> new_list_contact, list<contact> old_list_contact
                                   , map<id,contact> new_map_contact, map<id,contact> old_map_contact)
    {
        Customer_to_Account_Portal_Access_update(new_list_contact,old_map_contact);
         grade_key(new_list_contact,old_map_contact,'Trigger');
        title_update_date(new_list_contact, old_map_contact);
        
    }
    
    public static void phone_format(list<contact> new_list_contact)
    {
        for(Contact con:new_list_contact){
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

               con.Completed_Marketing_Segment__c = joinedString;
           }
        }
     }
    
    public static void Customer_to_Account_Portal_Access_insert(list<contact> contactlist){
        set<id> accnt_set = new set<id>();
        list<account> updated_acc_list = new list<account>();
        for(contact con:contactlist){
            if(con.Customer_Portal_Access__c == true && con.AccountId != null && con.Account.Internal_brand__c!='Teladvance'){
                accnt_set.add(con.AccountId);
                system.debug('info sent to portal');
                if(con.Customer_Portal_Access__c==True && qouteIntegrationServiceClass.sentFromQouteIntegration==false){
                SendAccountinfotoPortal.SendContactinfotoPortal(con.Id, con.OwnerId, con.Name, con.AccountId); 
                    SendAccountinfotoPortal.SendContactinfotoPortal_new_portal(con.Id, con.OwnerId, con.Name, con.AccountId);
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
                    SendAccountinfotoPortal.SendContactinfotoPortal_new_portal(con.Id, con.OwnerId, con.Name, con.AccountId); 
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
    
    public static void duplicate_email(list<contact> con_list){
        system.debug('inside dup chek');
        set<id> contact_set = new set<id>();
        set<string> set_first_email = new set<string>();
        set<string> set_second_email = new set<string>();
        for(contact con :con_list){
            contact_set.add(con.id);
            if(con.Email !=null ){
                set_first_email.add(con.Email);
            }
            if(con.Email_2__c !=null ){
                set_second_email.add(con.Email_2__c); 
            }
            
        }
        system.debug('set_first_email size '+set_first_email.size());
        system.debug('set_second_email size '+set_second_email.size());
        list<contact> list_of_contact; 
        system.debug('Inside Both IF');
        list_of_contact = [select id,name,Email,Email_2__c from contact 
                           where id not in:contact_set
                           AND (((Email in:set_first_email  OR Email in:set_second_email) AND Email !=null) 
                                OR 
                                ((Email_2__c in:set_second_email OR Email_2__c in:set_first_email) AND Email_2__c !=null))];
                
        map<string,contact> map_of_contact = new map<string,contact>();
        
        system.debug('list_of_contact --'+list_of_contact);
     
        if(list_of_contact !=null){
            for(contact conobj :list_of_contact){
                if(conobj.Email!=null){
                    map_of_contact.put(conobj.Email,conobj); 
                }if(conobj.Email_2__c!=null){
                    map_of_contact.put(conobj.Email_2__c,conobj);
                }
            }
        }
        
        if(list_of_contact !=null){
            for(contact con :con_list){
              //system.debug('map_of_contact.containskey(con.Email) - '+map_of_contact.containskey(con.Email)+' , map_of_contact.get(con.Email_2__c).id - '+map_of_contact.get(con.Email_2__c).id);
                if(con.AccountId!='0012E00001yaurmQAA'){
                    if(map_of_contact.containskey(con.Email)){
                        con.adderror('Email already associated with '+map_of_contact.get(con.Email).id);
                    }else if(map_of_contact.containskey(con.Email_2__c)){
                        con.adderror('Email-2 already associated with '+map_of_contact.get(con.Email_2__c).id);
                    }
                }
                
            }
        }
    }
    
    public static void grade_key(list<Contact> con_list, Map<Id,Contact> Con_map,string update_source){
        set<Id> Grade_title =New set<Id>();
        string contactid='';
        for(Contact con:con_list){
            if(update_source=='Insert'){
                Grade_title.add(con.ID);
                if(contactid==''){
                    contactid='Id =\''+con.ID+'\'';
                     system.debug('contactid at insert '+contactid);
                }else{
                    contactid=contactid+' or Id =\''+con.ID+'\'';
                    system.debug('contactid '+contactid);
                } 
            }
            else if(Con_map.get(con.id).Title!=con.Title){
                Grade_title.add(con.ID);
                if(contactid==''){
                    contactid='Id =\''+con.ID+'\'';
                    system.debug('contactid ----'+contactid);
                }else{
                    contactid=contactid+' or Id =\''+con.ID+'\'';
                    system.debug('contactid --'+contactid);
                }
            } 
        }
        if(contactid !=''){
            
            
            List<Contact> contact_List_contains=New List<Contact>();
            List<Contact> contact_List_equals=New List<Contact>();
            List<Contact> contact_List=New List<Contact>();
            set<Id> Set_con =new Set<Id>();
            list<Low_Grade_Title_Keywords__c> grade_contains =new list<Low_Grade_Title_Keywords__c>();
            list<Low_Grade_Title_Keywords__c> grade_equals =new list<Low_Grade_Title_Keywords__c>();
            list<Low_Grade_Title_Keywords__c> count_grade_contains =[Select id From Low_Grade_Title_Keywords__c where type__c='Contains'];
            Decimal count_dec=count_grade_contains.size();
            Decimal count_title =count_dec/50;
            system.debug('count_grade_contains'+count_grade_contains.size());
            system.debug('count_title'+count_title);
            integer count_for=Integer.valueOf(count_title.round(System.RoundingMode.CEILING));
            for(Integer i = 0; i < count_for; i++){
                list<Low_Grade_Title_Keywords__c> list_low_grade_title_contains;
                Integer offsetnumber =i*50;
                system.debug('update_source'+update_source);
                if(update_source=='Batch'){
                    list_low_grade_title_contains =[Select Id, 
                                                    Name 
                                                    From Low_Grade_Title_Keywords__c 
                                                    where type__c='Contains'];
                }
                else{
                    list_low_grade_title_contains =[Select Id, 
                                                    Name 
                                                    From Low_Grade_Title_Keywords__c 
                                                    where type__c='Contains'
                                                    limit 50 
                                                    offset :offsetnumber];
                }
                
                string Low_grade_contains='';
                for(Low_Grade_Title_Keywords__c lgt:list_low_grade_title_contains){
                    if(Low_grade_contains==''){
                        Low_grade_contains='Title like \'% '+lgt.Name+' %\'';
                    }else{
                        Low_grade_contains=Low_grade_contains+' Or Title like \'% '+lgt.Name+' %\'';
                    }
                }
                system.debug('Low_grade_contains'+Low_grade_contains);
                string Query_contains;
                if(contactid!=''){
                    system.debug('contactid'+contactid);
                    Query_contains='Select Id From Contact where ('+contactid+') and ('+Low_grade_contains+')' ;
                    contact_List_contains=Database.query(Query_contains);
                }
                system.debug('Query_contains'+Query_contains);
                
                system.debug('contact_List_contains'+contact_List_contains);
                
                contact_List.addall(contact_List_contains);
            }
            list<Low_Grade_Title_Keywords__c> count_grade_equals =[Select id From Low_Grade_Title_Keywords__c where type__c='Equals'];
            Decimal count_title_equals =count_grade_equals.size()/50;
            integer count_for_equals=Integer.valueOf(count_title.round(System.RoundingMode.CEILING));
            for(Integer i = 0; i < count_for_equals; i++){
                Integer offsetnumber =i*50;
                list<Low_Grade_Title_Keywords__c> list_low_grade_title_equals;
                if(update_source=='Batch'){
                    list_low_grade_title_equals =[Select 
                                                  Name 
                                                  From Low_Grade_Title_Keywords__c 
                                                  where type__c='Equals']; 							
                }else{
                    list_low_grade_title_equals =[Select 
                                                  Name 
                                                  From Low_Grade_Title_Keywords__c 
                                                  where type__c='Equals'
                                                  limit 50 
                                                  offset :offsetnumber];							
                }
                Set<String> Title_Name=New Set<String>();
                for(Low_Grade_Title_Keywords__c lgt:list_low_grade_title_equals){
                    Title_Name.add(lgt.name);
                }
                system.debug('Title_Name'+Title_Name);
                system.debug('Grade_title'+Grade_title);
                contact_List_equals=[select id from contact where title In:Title_Name And Id In:Grade_title];
                system.debug('contact_List_equals'+contact_List_equals);
                contact_List.addall(contact_List_equals);
                
                
            }
            map<id,id> map_of_contact = new map<id,id>();
            for(Contact con:contact_List){
                Set_con.add(con.id);
                map_of_contact.put(con.id,con.id);
            }
            list<contact> update_cont_list = new list<contact>();
            for(contact con:con_list){
                if(!map_of_contact.containskey(con.id)){
                    update_cont_list.add(con);
                }
            }
            list<contact> update_cont_list1 = new list<contact>();
            if(update_cont_list.size()> 0){
                for(contact con:update_cont_list){
                    contact con_obj = new contact();
                    con_obj.Low_Grade_Title__c = false;
                    con_obj.id = con.id;
                    update_cont_list1.add(con_obj);
                }
                update update_cont_list1;
            }
            system.debug('contact_List'+contact_List);
            List<Contact> contact_List_update=New List<Contact>();
            for(Id con:Set_con){
                Contact conobj =New Contact();
                conobj.Low_Grade_Title__c=true;
                if(update_source=='Batch'){
                    conobj.Title_Last_Updated__c=system.today();
                }
                conobj.id=con;
                contact_List_update.add(conobj);
            }
            system.debug('contact_List_update'+contact_List_update);
            if(!contact_List_update.isEmpty())
            {
                update contact_List_update;
            }
        }
    }
    
    public static void title_update_date(list<contact> con_list, Map<Id,Contact> Con_map){
        list<contact> con_list_update=new List<contact>();
        for(contact con:con_list){
            contact conobj =new contact();
            if(Con_map!=null){
                if(con.Title!=Con_map.get(con.id).title){
                    conobj.id=con.id;
                    conobj.Title_Last_Updated__c=system.today();
                    con_list_update.add(conobj);
                }
            }
        }
        if(!con_list_update.isEmpty())
        {
            update con_list_update;
        }
    }
    
    public static void contact_validation(list<contact> con_list){
        map<string,string> map_of_domains = new map<string,string>();
        List<String> contact_domains_list = Label.Specefic_contact_email.Split(',');
        for(String str:contact_domains_list){
            map_of_domains.put(str,str);
        }
         system.debug('my map '+map_of_domains);
        for(contact con:con_list){
            if(con.email != null && map_of_domains.containskey(con.Email.split('@').get(1))){
                con.adderror('Contact cannot be created with this domain '+con.Email.split('@').get(1));
            }
        }
    }
    public static void update_outreach_stage_based_on_open_task(list<contact> con_list){
        for(contact current_con:con_list){
            if(current_con.Have_Open_Tasks__c== false && current_con.Outreach_Stage__c == 'Tasked'){
                current_con.Outreach_Stage__c = 'Add To Warm Sequence'; 
            }else if(current_con.Have_Open_Tasks__c== true && current_con.Outreach_Stage__c != 'Tasked'){
                current_con.Outreach_Stage__c = 'Tasked';
            } 
        }
    }
}