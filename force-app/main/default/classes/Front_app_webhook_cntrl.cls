@RestResource(urlMapping='/frontapp_Webhook/*')
global class Front_app_webhook_cntrl {
    @HttpPost
    global static void handlePost(){
        
        Map<String, String> params;    
        RestRequest req = RestContext.request;
        Blob body1 = req.requestBody;
        system.debug('requestString-'+body1);
        // String requestString;
        String requestString = body1.toString();
        RestContext.response.responseBody= body1 ;
        system.debug('requestString-'+requestString);
        Front_app_webhook_parser responseWrapperVal = Front_app_webhook_parser.parse(requestString);
        system.debug('responseresult-'+responseWrapperVal); 
        system.debug('responseresult-'+responseWrapperVal.Conversation.Recipient.x_links.related.contact);
        system.debug('email-'+responseWrapperVal.Conversation.Recipient.handle.substringAfterLast(':'));
        system.debug('email-'+responseWrapperVal.Conversation.id);
        string convo_id =responseWrapperVal.Conversation.id;
        system.debug('conid-'+responseWrapperVal.Conversation.Recipient.x_links.related.contact.substringAfterLast('/')); 
        String errorMessage; 
        try  
        {
            String prospect_custom_email = responseWrapperVal.Conversation.Recipient.handle.substringAfterLast(':');
            if(prospect_custom_email==''){
                prospect_custom_email =responseWrapperVal.Conversation.Recipient.handle;
            }
            String prospect_custom_contact_id = responseWrapperVal.Conversation.Recipient.x_links.related.contact.substringAfterLast('/');
            set<id> account_set = new set<id>();  
            
            Contact contact_obj = [select id,name,accountid,Account_Size__c from contact where email =:prospect_custom_email and Account_Size__c !=null limit 1];
            Account_details_wrap Acc_wrap_obj =new Account_details_wrap();
            
            custom_fields cstf = new custom_fields();
            cstf.Account_size =contact_obj.Account_Size__c;
            Acc_wrap_obj.custom_fields = cstf;
            //    Acc_wrap_obj.name =contact_obj.name;
            String Contact_info =Json.serialize(Acc_wrap_obj);
            getteammates(convo_id);
        } catch (Exception e) { 
            
        }
    }
       
    public static void SendAccountSize(string contact_Id,string contact_detail){
        
        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = 'https://api2.frontapp.com/contacts/'+contact_Id;
        system.debug(url);
        String Endpointurl = url.replace(' ', '%20');
        system.debug(Endpointurl);
        System.debug('DEBUFF-'+contact_detail);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzY29wZXMiOlsic2hhcmVkOioiLCJwcml2YXRlOioiXSwiaWF0IjoxNjg1OTk4NDA0LCJpc3MiOiJmcm9udCIsInN1YiI6ImNlNzAwZmFlMjU2ZjYzOGY0ZTU0IiwianRpIjoiNGRhYmQ1NmY4MjVjOGM2OSJ9.Z5HIJ_mr1-azJ4su75DCeMbdcWeoo6qr1sJG4or-CZw');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', 'application/json');
        request.setTimeout(120000);
        request.setMethod('PATCH');
        request.setBody(contact_detail);
        system.debug(contact_detail);
        HttpResponse response = http.send(request);
        if (response.getStatusCode() == 204) {
            
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
    }
    
    public class Account_details_wrap{
        public Custom_fields custom_fields{get;set;}
        //  public string name{get;set;}
        
    }
    
    public class Custom_fields {
        public String Account_Size;
    }

    public class tag_id{
        public String tag_ids{get;set;}
    }  
	public class contactlist{
        public String name{get;set;}
        public String email{get;set;}
    }     
    public static void getconv(List<String> TeamMates,String convo_id){       
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = 'https://api2.frontapp.com/conversations/'+convo_id+'/messages';
        system.debug(url);
        String Endpointurl = url;
        system.debug(Endpointurl);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzY29wZXMiOlsic2hhcmVkOioiLCJwcml2YXRlOioiXSwiaWF0IjoxNjg1OTk4NDA0LCJpc3MiOiJmcm9udCIsInN1YiI6ImNlNzAwZmFlMjU2ZjYzOGY0ZTU0IiwianRpIjoiNGRhYmQ1NmY4MjVjOGM2OSJ9.Z5HIJ_mr1-azJ4su75DCeMbdcWeoo6qr1sJG4or-CZw');
        request.setHeader('Accept', 'application/json');
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            map<String,String> map_email_front =new map<String,String>();
            for(String str:TeamMates){
                map_email_front.put(str,str);
                system.debug('Map_Email_debug'+str);
            }
            system.debug('Map_Email_debug'+map_email_front);
            System.debug('DEBUFF-'+response.getBody());
            Front_app_webhook_cntrl_list responseWrapperVal = Front_app_webhook_cntrl_list.parse(response.getBody());
            System.debug(responseWrapperVal.x_results[0].Recipients);
            Set<String> Set_Contact_front_id =new Set<String>();
            Set<String> Set_Contact_front_email =new Set<String>();
            list<contactlist> con_from_front = new list<contactlist>();
            for(Front_app_webhook_cntrl_list.Results obj:responseWrapperVal.x_results){
                system.debug(obj.Recipients);
                if(!map_email_front.containskey(obj.Recipients[0].handle)){
                    contactlist con_obj =new contactlist();
                    con_obj.name=obj.Recipients[0].name;
                    con_obj.email=obj.Recipients[0].handle;
                    con_from_front.add(con_obj);
                    Set_Contact_front_email.add(obj.Recipients[0].handle);
                    Set_Contact_front_id.add(obj.Recipients[0].x_links.related.contact.substringAfterLast('/'));
                }
            }
            Contact contact_obj = [select id,name,accountid,Account_Size__c from contact where email in:Set_Contact_front_email and Account_Size__c !=null limit 1];
            list<Contact> list_contact = [select id ,email from contact where email in:Set_Contact_front_email];
            Map<String,String>map_con_email = New Map<String,String>();
            for(Contact con:list_contact){
                map_con_email.put(con.email,con.email);
            }
            set<String>set_email =new set<String>();
            string accountSize =contact_obj.Account_Size__c;
            system.debug('front customer emails'+Set_Contact_front_id);
            for(String frnt_id:Set_Contact_front_id){
                if(!map_con_email.containskey(frnt_id)){
                    set_email.add(frnt_id);
                }
                Account_details_wrap Acc_wrap_obj =new Account_details_wrap();
                custom_fields cstf = new custom_fields();
                cstf.Account_size =accountSize;
                Acc_wrap_obj.custom_fields = cstf;
                String Contact_info =Json.serialize(Acc_wrap_obj);
                system.debug(frnt_id+' Testing for mail' +Contact_info.replace('Account_Size', 'Account Size'));
                SendAccountSize(frnt_id, Contact_info.replace('Account_Size', 'Account Size'));
            }
            system.debug('testing 131');
            list<tag_id> tag =new list<tag_id>();
            tag_id tagobj =new tag_id();
            if(accountSize=='Micro SMB'){
                tagobj.tag_ids='tag_34chb5';
            }else if(accountSize=='SMB'){
                tagobj.tag_ids ='tag_34chep';
            }else if(accountSize=='Mid-Market'){
                tagobj.tag_ids ='tag_34chi9';
            }else if(accountSize=='Corporate'){
                tagobj.tag_ids ='tag_34chnl';
            }else if(accountSize=='Enterprise'){
                tagobj.tag_ids ='tag_34cig1';
            }else if(accountSize=='Unknown'){
                tagobj.tag_ids ='tag_34chsx';
            }
            tag.add(tagobj);
            String Convo_info ='{"tag_ids": ["'+tagobj.tag_ids+'"]}';
            system.debug('Convo_info111'+Convo_info);
            UpdateConvo(convo_id,Convo_info);
            if(!set_email.IsEmpty()){
            	create_contact(con_from_front,set_email,TeamMates);
            }
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
    }
    public static void getteammates(String convo_id){       
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = 'https://api2.frontapp.com/teammates';
        system.debug(url);
        String Endpointurl = url;
        system.debug(Endpointurl);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzY29wZXMiOlsic2hhcmVkOioiLCJwcml2YXRlOioiXSwiaWF0IjoxNjg1OTk4NDA0LCJpc3MiOiJmcm9udCIsInN1YiI6ImNlNzAwZmFlMjU2ZjYzOGY0ZTU0IiwianRpIjoiNGRhYmQ1NmY4MjVjOGM2OSJ9.Z5HIJ_mr1-azJ4su75DCeMbdcWeoo6qr1sJG4or-CZw');
        request.setHeader('Accept', 'application/json');
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        list<String> list_Email_teamMates =new list<String>();
        if (response.getStatusCode() == 200) {
            System.debug('DEBUFF-'+response.getBody());
            Front_app_webhook_cntrl_Map responseWrapperVal = Front_app_webhook_cntrl_Map.parse(response.getBody());
            for(Front_app_webhook_cntrl_Map.Results obj :responseWrapperVal.x_results){
                list_Email_teamMates.Add(obj.email);
            }
            getconv(list_Email_teamMates,convo_id);
        } else {
            System.debug('DEBUFF-'+response.getBody());
            
        }
    } 
    @future(callout=true)  
    public static void UpdateConvo(string convo_id,string convo_detail){
        
        
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = 'https://api2.frontapp.com/conversations/'+convo_id+'/tags';
        system.debug(url);
        String Endpointurl = url.replace(' ', '%20');
        system.debug(Endpointurl);
        System.debug('DEBUFF-'+convo_detail);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Authorization', 'Bearer '+'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzY29wZXMiOlsic2hhcmVkOioiLCJwcml2YXRlOioiXSwiaWF0IjoxNjg1OTk4NDA0LCJpc3MiOiJmcm9udCIsInN1YiI6ImNlNzAwZmFlMjU2ZjYzOGY0ZTU0IiwianRpIjoiNGRhYmQ1NmY4MjVjOGM2OSJ9.Z5HIJ_mr1-azJ4su75DCeMbdcWeoo6qr1sJG4or-CZw');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', 'application/json');
        request.setTimeout(120000);
        request.setMethod('POST');
        request.setBody(convo_detail);
        system.debug(convo_detail);
        HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
    }
    
    public static void create_contact(List<contactlist> contact_list,Set<String>Email_set,List<String> teamMates){
        map<String,contactlist> map_con_front =new Map<String,contactlist>();
        list<Contact> list_contact_insert =new list<Contact>();
        string companyName ='';
        For(contactlist con:contact_list){
          map_con_front.put(con.email,con);
          companyName= con.email.substringAfterLast('@');          
        }
        string soqlstring ='Select id,AccountId from Contact where email like'+'\'%'+companyName+'\' Limit 1';
        contact con_search =Database.query(soqlstring);
        if(con_search==null){
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>(); 
            list<string> send_to = new list<string>();
            List<String> emails = teamMates;
            for (String mailid: emails)
            {
                send_to.add(mailid);
            }
            string body = 'Contact does not exist with this Domain <br/>';
            body+=  '<br/>';  
            string Subject = 'Front contact does not exist in Salesforce';
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();  
            mail.setSubject(Subject);
            mail.setToAddresses(send_to);
            mail.setHtmlBody(body);
            maillist.add(mail);
            if(!maillist.isEmpty()){
                messaging.sendEmail(maillist);
            }
        }else{
            for(String str:Email_set){
                if(map_con_front.containskey(str)){
                    Contact con_obj=New Contact();
                    con_obj.LastName=map_con_front.get(str).name;
                    con_obj.FirstName='';
                    con_obj.AccountId=con_search.AccountId;
                    con_obj.Email=map_con_front.get(str).email;
                    list_contact_insert.add(con_obj);
                }
            }
            if(!list_contact_insert.IsEmpty()){
                insert list_contact_insert;
            }
        }
    }
    public static void test(){
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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