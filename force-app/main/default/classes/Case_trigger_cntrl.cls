public class Case_trigger_cntrl {
    public static void beforeInsert(List<Case> case_newlist,map<id,Case> newmap,list<Case> case_oldlist,map<id,Case> oldmap){
        update_priority(case_newlist);
        update_Current_Responsible_Person(case_newlist);
    } 
    public static void beforeUpdate(List<Case> case_newlist,map<id,Case> newmap,list<Case> case_oldlist,map<id,Case> oldmap){
        update_priority(case_newlist);
    } 
    public static void afterInsert(List<Case> case_newlist,map<id,Case> newmap,list<Case> case_oldlist,map<id,Case> oldmap){
        Mail_to_Current_Responsible_Person_insert(case_newlist);
        if(!test.isRunningTest() && !system.isBatch() )
        {
            update_portal(case_newlist);
        }
    }
    public static void afterUpdate(List<Case> case_newlist,map<id,Case> newmap,list<Case> case_oldlist,map<id,Case> oldmap){
        Mail_to_Current_Responsible_Person_update(case_newlist,oldmap);
        update_Current_Responsible_Person(case_newlist,oldmap);
        mail_close(case_newlist,oldmap);
        if(!test.isRunningTest() && !system.isBatch() )
        {
            update_portal(case_newlist,oldmap);
        }
    }
    public static void update_priority(List<Case> case_newlist){
        for(case case_obj:Case_newlist){
            if(case_obj.subject!=null){
                if(case_obj.subject.contains('Medium') || case_obj.subject.contains('medium') ){
                    case_obj.priority ='Medium';
                }else if(case_obj.subject.contains('High') || case_obj.subject.contains('high') ){
                    case_obj.priority ='High';
                }else if(case_obj.subject.contains('Low') || case_obj.subject.contains('low') ){
                    case_obj.priority ='Low';
                }
            }
        }
    }
    public static void update_portal(List<Case> Case_newlist){
        for(case case_obj:Case_newlist){
            portalUpdateIntegration.sendDatatoPortal(case_obj.Id,'Insert');
        }        
    }
    public static void update_portal(List<Case> Case_newlist,map<Id,Case> oldmap){
        for(case case_obj:Case_newlist){
            if(case_obj.Status !=oldmap.get(case_obj.Id).Status){
                portalUpdateIntegration.sendDatatoPortal(case_obj.Id,'Update');
            }
        } 
    }
    public static void update_Current_Responsible_Person(List<Case> Case_newlist){
        list<Contact> list_of_contact =[Select id, email From Contact where email =:label.case_for_salesforce or email =:label.case_for_portal];
        Map<String,Id> Map_of_contact =new Map<String,Id>();
        for(Contact current_contact:list_of_contact){
            Map_of_contact.put(current_contact.email,current_contact.id);
        }
        for(Case Current_case:Case_newlist){
            if(Current_case.Type =='Salesforce Bug'){
                Current_case.Current_Responsible_Person__c =Map_of_contact.get(label.case_for_salesforce);
            }else if(Current_case.Type =='Portal Bug'){
                Current_case.Current_Responsible_Person__c =Map_of_contact.get(label.case_for_portal);
            }
        }
    }
    public static void update_Current_Responsible_Person(List<Case> Case_newlist,Map<id,Case>oldmap){
        List<Case> List_of_case =new List<Case>();
        List<Contact> list_of_contact =[Select id, email From Contact where email =:label.case_for_salesforce or email =:label.case_for_portal];
        Map<String,Id> Map_of_contact =new Map<String,Id>();
        for(Contact current_contact:list_of_contact){
            Map_of_contact.put(current_contact.email,current_contact.id);
        }
        for(Case Current_case:Case_newlist){
            Case case_obj =new Case();
            if(Current_case.Type =='Salesforce Bug' && Current_case.Type !=oldmap.get(Current_case.id).Type){
                case_obj.id=Current_case.id;
                case_obj.Current_Responsible_Person__c =Map_of_contact.get(label.case_for_salesforce);
                List_of_case.add(case_obj);
            }else if(Current_case.Type =='Portal Bug' && Current_case.Type !=oldmap.get(Current_case.id).Type){
                case_obj.id=Current_case.id;
                case_obj.Current_Responsible_Person__c =Map_of_contact.get(label.case_for_portal);
                List_of_case.add(case_obj);
            }
        }
        if(!List_of_case.isEmpty()){
            update List_of_case;
        }
    }
    public static void Mail_to_Current_Responsible_Person_insert(List<Case> Case_newlist){
        set<id> Contact_set = new set<id>();
        for(Case current_opp:Case_newlist){
            Contact_set.add(current_opp.ContactId);
            Contact_set.add(current_opp.Current_Responsible_Person__c);
        }
        Map<ID,Contact> Map_of_contact = new  Map<ID,Contact>([Select id,Name,Account.Name from Contact where id in:Contact_set]);
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        for(Case current_case:Case_newlist){
            if(current_case.Current_Responsible_Person__c!=null){
                list<string> send_to = new list<string>();
                list<string> cc_to = new list<string>();
                cc_to.add(label.case_mail_cc);
                send_to.add(current_case.Current_Responsible_Person__c); 
                String subject_str =current_case.Subject!=null?current_case.Subject:'';
                String Accountt_str =Map_of_contact.get(current_case.ContactId).Account.Name!=null?Map_of_contact.get(current_case.ContactId).Account.Name:'';
                String Contact_str = Map_of_contact.get(current_case.ContactId).Name!=null?Map_of_contact.get(current_case.ContactId).Name:'';
                String responsible_person = Map_of_contact.get(current_case.Current_Responsible_Person__c).Name!=null?Map_of_contact.get(current_case.Current_Responsible_Person__c).Name:'';
                send_to.add(current_case.Current_Responsible_Person__c); 
                String body='Dear '+responsible_person+',<br> Given below case has been assigned to you <br><br>';
                body +=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
                body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
                body +='<table border="0" cellpadding="0" cellspacing="0" style="width: 100%;"><tbody style="color:#555555;font-size: 14px;">';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Case No.</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+label.Lot_received_alert+current_case.Id+'>'+current_case.CaseNumber+'</a></td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Account</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Accountt_str+'</td></tr>';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Contact</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Contact_str+'</td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Subject</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+subject_str+'</td></tr>';
                body +='</tbody></table>';
                string Subject = ' New Case :'+current_case.CaseNumber+' Assigned Priority :'+current_case.Priority;
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setSubject(Subject);
                mail.setCcAddresses(cc_to);
                mail.setToAddresses(send_to);
                mail.setHtmlBody(body);
                maillist.add(mail);
                
            }
        }
        if(!maillist.isEmpty()){
            messaging.sendEmail(maillist);
        }
    }
    public static void Mail_to_Current_Responsible_Person_update(List<Case> Case_newlist,map<Id,Case> oldmap){
        set<id> Contact_set = new set<id>();
        for(Case current_opp:Case_newlist){
            Contact_set.add(current_opp.ContactId); 
            Contact_set.add(current_opp.Current_Responsible_Person__c);
        }
        Map<ID,Contact> Map_of_contact = new  Map<ID,Contact>([Select id,Name,Account.Name from Contact where id in:Contact_set]);
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        for(Case current_case:Case_newlist){
            if(current_case.Current_Responsible_Person__c!=null && current_case.Current_Responsible_Person__c!= oldmap.get(current_case.id).Current_Responsible_Person__c){
                list<string> send_to = new list<string>();
                list<string> cc_to = new list<string>();
                cc_to.add(label.case_mail_cc);
                String subject_str =current_case.Subject!=null?current_case.Subject:'';
                String Accountt_str =Map_of_contact.get(current_case.ContactId).Account.Name!=null?Map_of_contact.get(current_case.ContactId).Account.Name:'';
                String Contact_str = Map_of_contact.get(current_case.ContactId).Name!=null?Map_of_contact.get(current_case.ContactId).Name:'';
                String responsible_person = Map_of_contact.get(current_case.Current_Responsible_Person__c).Name!=null?Map_of_contact.get(current_case.Current_Responsible_Person__c).Name:'';
                send_to.add(current_case.Current_Responsible_Person__c);
                String body='Dear '+responsible_person+',<br> Given below case has been assigned to you <br><br>';
                body+=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
                body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
                body +='<table border="0" cellpadding="0" cellspacing="0" style="width: 100%;"><tbody style="color:#555555;font-size: 14px;">';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Case No.</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+label.Lot_received_alert+current_case.Id+'>'+current_case.CaseNumber+'</a></td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Account</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Accountt_str+'</td></tr>';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Contact</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Contact_str+'</td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Subject</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+subject_str+'</td></tr>';
                body +='</tbody></table>';
                string Subject = ' New Case :'+current_case.CaseNumber+' Assigned Priority :'+current_case.Priority;
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setSubject(Subject);
                mail.setToAddresses(send_to);
                mail.setCcAddresses(cc_to);
                mail.setHtmlBody(body);
                maillist.add(mail);
                
            }
        }
        if(!maillist.isEmpty()){
            messaging.sendEmail(maillist);
        }
    }
    public static void mail_close(List<Case> Case_newlist,map<Id,Case> oldmap){
        set<id> Contact_set = new set<id>();
        for(Case current_opp:Case_newlist){
            Contact_set.add(current_opp.ContactId); 
        }
        Map<ID,Contact> Map_of_contact = new  Map<ID,Contact>([Select id,Name,Account.Name from Contact where id in:Contact_set]);
        
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        for(case case_obj:Case_newlist){
            if(case_obj.IsClosed){
                list<string> send_to = new list<string>();
                String Contact_str = Map_of_contact.get(case_obj.ContactId).Name!=null?Map_of_contact.get(case_obj.ContactId).Name:'';
                send_to.add(case_obj.ContactEmail);
                list<string> cc_to = new list<string>();
                cc_to.add(label.case_mail_cc);
                string Subject = ' Case :'+case_obj.CaseNumber+' has been Closed';
                String body='Dear '+Contact_str+',<br> Your Case has been Closed. The solution for the case is given below<br><br>';
                body+=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
                body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
                body +='<table border="0" cellpadding="0" cellspacing="0" style="width: 100%;"><tbody style="color:#555555;font-size: 14px;">';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Case No.</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+case_obj.CaseNumber+'</td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Subject</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+case_obj.Subject+'</td></tr>';
                body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 3%;"><strong>Description</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+case_obj.Description+'</td></tr>';
                body +='<tr><td style="width: 3%;"><strong>Solution</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+case_obj.Solution_for_Customer__c+'</td></tr>';
                body +='</tbody></table>';
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setSubject(Subject);
                mail.setToAddresses(send_to);
                mail.setCcAddresses(cc_to);
                mail.setHtmlBody(body);
                maillist.add(mail);
            }
        }
        if(!maillist.isEmpty()){
            messaging.sendEmail(maillist);
        }
    }
}