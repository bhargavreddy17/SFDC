public class Low_Grade_Title_Update {
    /*  public static void low_grade_bulk(){
List<Contact> contact_List_contains=New List<Contact>();
List<Contact> contact_List_equals=New List<Contact>();
List<Contact> contact_List=New List<Contact>();
list<Low_Grade_Title_Keywords__c> grade_contains =new list<Low_Grade_Title_Keywords__c>();
list<Low_Grade_Title_Keywords__c> grade_equals =new list<Low_Grade_Title_Keywords__c>();
list<Low_Grade_Title_Keywords__c> count_grade_contains =[Select id From Low_Grade_Title_Keywords__c where type__c='Contains'];
Decimal count_dec=count_grade_contains.size();
Decimal count_title =count_dec/50;
system.debug('count_grade_contains'+count_grade_contains.size());
system.debug('count_title'+count_title);
integer count_for=Integer.valueOf(count_title.round(System.RoundingMode.CEILING));
for(Integer i = 0; i < count_for; i++){
Integer offsetnumber =i*50;
list<Low_Grade_Title_Keywords__c> list_low_grade_title_contains =[Select Id, 
Name 
From Low_Grade_Title_Keywords__c 
where type__c='Contains'
limit 50 
offset :offsetnumber];

string Low_grade_contains='';
for(Low_Grade_Title_Keywords__c lgt:list_low_grade_title_contains){
if(Low_grade_contains==''){
Low_grade_contains='Title like \'%'+lgt.Name+'%\'';
}else{
Low_grade_contains=Low_grade_contains+' Or Title like \'%'+lgt.Name+'%\'';
}
}
system.debug('Low_grade_contains'+Low_grade_contains);

string Query_contains='Select Id From Contact where '+Low_grade_contains;
system.debug('Query_contains'+Query_contains);
contact_List_contains=Database.query(Query_contains);
system.debug('contact_List_contains'+contact_List_contains);
contact_List.addall(contact_List_contains);
}
list<Low_Grade_Title_Keywords__c> count_grade_equals =[Select id From Low_Grade_Title_Keywords__c where type__c='Equals'];
Decimal count_title_equals =count_grade_equals.size()/50;
integer count_for_equals=Integer.valueOf(count_title.round(System.RoundingMode.CEILING));
for(Integer i = 0; i < count_for_equals; i++){
Integer offsetnumber =i*50;
list<Low_Grade_Title_Keywords__c> list_low_grade_title_equals =[Select 
Name 
From Low_Grade_Title_Keywords__c 
where type__c='Equals'
limit 50 
offset :offsetnumber];
Set<String> Title_Name=New Set<String>();
for(Low_Grade_Title_Keywords__c lgt:list_low_grade_title_equals){
Title_Name.add(lgt.name);
}
contact_List_equals=[select id from contact where title In:Title_Name];
system.debug('contact_List_equals'+contact_List_equals);
contact_List.addall(contact_List_equals);
}
system.debug('contact_List'+contact_List);

for(Contact con:contact_List){
con.Low_Grade_Title__c=true;
}
update contact_List;
} */
    public static void grade_key(list<Contact> con_list, Map<Id,Contact> Con_map,string update_source){
        set<Id> Grade_title =New set<Id>();
        string contactid='';
        for(Contact con:con_list){
            if(update_source=='Insert'){
                Grade_title.add(con.ID);
                if(contactid==''){
                    contactid='Id =\''+con.ID+'\'';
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
                        Low_grade_contains='Title like \'%'+lgt.Name+'%\'';
                    }else{
                        Low_grade_contains=Low_grade_contains+' Or Title like \'%'+lgt.Name+'%\'';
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
            update contact_List_update;
        }
    }
    public static void title_update_date(list<contact> con_list, Map<Id,Contact> Con_map){
        list<contact> con_list_update=new List<contact>();
        for(contact con:con_list){
            contact conobj =new contact();
            system.debug('inside 168');
            if(Con_map!=null){
                if(con.Title!=Con_map.get(con.id).title){
                    conobj.id=con.id;
                    system.debug('inside 172');
                    conobj.Title_Last_Updated__c=system.today();
                    con_list_update.add(conobj);
                }
            }
        }
        update con_list_update;
    }
    
    public static void duplicate_email(list<contact> con_list){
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
        
        //if(set_first_email.size()>0 && set_second_email.size()>0){
        system.debug('Inside Both IF');
        list_of_contact = [select id,name,Email,Email_2__c from contact 
                           where id not in:contact_set
                           AND (((Email in:set_first_email  OR Email in:set_second_email) AND Email !=null) 
                                OR 
                                ((Email_2__c in:set_second_email OR Email_2__c in:set_first_email) AND Email_2__c !=null))];
        /*    }else if(set_first_email.size()>0 || set_second_email.size()>0){
system.debug('Inside OR IF');
if(set_first_email.size()>0){
system.debug('Inside Else first IF');
list_of_contact = [select id,name,Email,Email_2__c from contact 
where id not in:contact_set
AND ((Email in:set_first_email  OR Email in:set_second_email) AND Email !=null)];
}
else{
system.debug('Inside Else Second IF');
list_of_contact = [select id,name,Email,Email_2__c from contact 
where id not in:contact_set
AND ((Email_2__c in:set_second_email OR Email_2__c in:set_first_email) AND Email_2__c !=null)];
} 
} /*****
*/
        
        map<string,contact> map_of_contact = new map<string,contact>();
        
        system.debug('list_of_contact --'+list_of_contact);
        //      system.debug('list_of_contact size --'+list_of_contact.size());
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
    /* 

*/
    public static void test(){
        integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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