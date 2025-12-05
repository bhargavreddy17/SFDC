public class account_trigger_cntrl_switch {
    public static void beforeInsert(list<Account> new_list_account, list<Account> old_list_account
                                    , map<id,Account> new_map_account, map<id,Account> old_map_account)
    {
        phone_format(new_list_account);
        GenerateWFHCode(new_list_account);
        account_portal_access_to_upstream_type(new_list_account);
        Delete_user_and_date_when_suppression_null(new_list_account,old_map_account);
        update_accnt_terms(new_list_account,'Insert',old_map_account);
      //  check_field_null_for_razor(new_list_account);
    }
    public static void beforeupdate(list<Account> new_list_account, list<Account> old_list_account
                                    , map<id,Account> new_map_account, map<id,Account> old_map_account)
    {
        system.debug('inside before update trigger');
        phone_format(new_list_account);
        updateGenerateWFHCode(new_list_account,old_map_account);
        account_portal_access_to_upstream_type(new_list_account);
        Delete_user_and_date_when_suppression_null(new_list_account,old_map_account);
        supression_date_update_update(new_list_account,old_map_account);
        update_accnt_terms(new_list_account,'Update',old_map_account);
   //     check_field_null_for_razor(new_list_account);
        update_ZI_Workflow_Name_Last_Update(new_list_account,old_map_account);
    }
    public static void beforedelete(list<Account> new_list_account, list<Account> old_list_account
                                    , map<id,Account> new_map_account, map<id,Account> old_map_account)
    {
        portalUpdateIntegration.sendDatatoPortal(old_list_account[0].Id,'Delete');
    }
    public static void afterInsert(list<Account> new_list_account, list<Account> old_list_account
                                   , map<id,Account> new_map_account, map<id,Account> old_map_account)
    {
        update_portal_for_account(new_list_account,old_map_account,'insert');
       // update_Razor_for_account(new_list_account,old_map_account,'insert');
    }
    public static void afterUpdate(list<Account> new_list_account, list<Account> old_list_account
                                   , map<id,Account> new_map_account, map<id,Account> old_map_account)
    {
         system.debug('inside after update trigger');
        update_portal_for_account(new_list_account,old_map_account,'update');
        update_Razor_for_account(new_list_account,old_map_account,'update');
        update_contact_marketing_trigger(new_list_account,old_map_account);
 //       update_invoice_email(new_list_account,old_map_account);
    }
    public static void  GenerateWFHCode(list<Account> accountList){
        for(Account a:accountList){
            if(a.WFHCode__c == null){
                a.WFHCode__c = GenCode(5);
            }
        }
    } 
    
    public static void updateGenerateWFHCode(list<Account> accountList, map<ID,Account> oldAccountmap){
        list<Account> toGenerateAccount= new list<Account>();    
        for(Account a:accountList){
            if(a.CustomerPortalAccess__c== true 
               && a.CustomerPortalAccess__c!= oldAccountmap.get(a.Id).CustomerPortalAccess__c)
            {
                if(a.WFHCode__c == '' || a.WFHCode__c == null){
                    a.WFHCode__c = GenCode(5);
                }
            } 
        }
    }
    
    public static string GenCode(Integer len){
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }
    
    public static void account_portal_access_to_upstream_type(list<Account> acclist){
        for(Account acc:acclist){
            if(acc.CustomerPortalAccess__c == true){
                acc.Type = 'Upstream';
            }
        }
    }
    
    public static void phone_format(list<Account> acclist){
        for(Account acc:acclist){
            if(acc.Phone != null){
                string phn=acc.Phone.replaceAll('[^a-zA-Z0-9]',' ');
                string phnstr =phn.replaceAll( '\\s+', ''); 
                if(acc.Phone.length()==10){
                    acc.Phone_US__c=acc.Phone;
                }
                else if(acc.Phone.length()>10 && phnstr.isNumeric()){
                    acc.Phone_US__c=phnstr.right(10);
                }
                else if(acc.Phone.length()<10 || phnstr.isAlphaNumeric()){
                    acc.Phone_US__c='';
                }
            } 
        } 
    }
    // combined three process builder delete user and date when suppression null AND change owner from Justin to Diana AND supression_date_update_insert
    public static void Delete_user_and_date_when_suppression_null(list<Account> accntlist, map<id,account> oldmap){ 
        for(Account acc:accntlist){
            if(acc.Marketing_Suppression__c == null){                          //0052E00000I0oiwQAB justin
                acc.Suppressed_By__c = null;                                   //0052E00000Ktf9mQAB diana
                acc.Suppression_Date__c = null;                                // 0052E00000LxBb3QAF deepak
                acc.Suppression_Reason__c = null;
            }
        //    if(acc.OwnerId == '0052E00000I0oiwQAB'){
             //   acc.OwnerId = '0052E00000Ktf9mQAB';
       //     }
            if(acc.Marketing_Suppression__c != null){
                acc.Suppression_Date__c = System.today();
                acc.Suppressed_By__c = UserInfo.getUserId();
            }    
        }
    }
    public static void supression_date_update_update(list<Account> accntlist,map<id,account> oldmap){
        for(Account acc:accntlist){
            if(acc.Marketing_Suppression__c != oldmap.get(acc.id).Marketing_Suppression__c 
               && acc.Marketing_Suppression__c != null ){
                   acc.Suppression_Date__c = System.today();
                   acc.Suppressed_By__c = UserInfo.getUserId(); 
               }    
        }  
    }
    public static void update_portal_for_account(list<Account> acclist, map<id,account> oldmap, string callfrom){
        for(Account acc:acclist){
            if(callfrom=='insert'){
                if(  acc.CustomerPortalAccess__c == true 
                   && qouteIntegrationServiceClass.sentFromQouteIntegration==false
                 //  && acc.Internal_Brand__c!='Teladvance'
                  ){
                       SendAccountinfotoPortal.SendAccountinfotoPortal(acc.id, acc.OwnerId, acc.Name);
                       SendAccountinfotoPortal.SendAccountinfotoPortal_new_portal(acc.id, acc.OwnerId, acc.Name);
                   }
            }
            else if(callfrom=='update'){
                if((acc.CustomerPortalAccess__c != oldmap.get(acc.id).CustomerPortalAccess__c 
                    || acc.OwnerId != oldmap.get(acc.id).OwnerId
                    || acc.Name != oldmap.get(acc.id).Name
                    || acc.WFHCode__c != oldmap.get(acc.id).WFHCode__c)
                   && acc.CustomerPortalAccess__c == true 
                   && qouteIntegrationServiceClass.sentFromQouteIntegration==false
                 //  && acc.Internal_Brand__c!='Teladvance'
                  ){
                       SendAccountinfotoPortal.SendAccountinfotoPortal(acc.id, acc.OwnerId, acc.Name);
                       SendAccountinfotoPortal.SendAccountinfotoPortal_new_portal(acc.id, acc.OwnerId, acc.Name);
                   }
            }
        }
    }
    public static void update_accnt_terms(list<Account> acclist,string call,map<id,account> oldmap){
        for(account acc:acclist){
            if(call == 'Insert'){
                if(acc.Type == 'Upstream' || acc.Type == null){
                    acc.Terms__c = 'Net 30';
                }else if(acc.Type =='Downstream'){
                    acc.Terms__c ='Prepay';
                }    
            }else if(call == 'Update'){
               if(acc.Type != oldmap.get(acc.id).type && acc.Type == 'Upstream'){
                   acc.Terms__c = 'Net 30';
                }else if(acc.Type != oldmap.get(acc.id).type && acc.Type =='Downstream'){
                   acc.Terms__c ='Prepay';
                }  
            }
            
        }        
    }
    
    
    
    public static void update_Razor_for_account(list<Account> acclist, map<id,account> oldmap, string callfrom){
        Set<Id> set_contact =new Set<Id>();
        for(Account acc:acclist){
            set_contact.add(acc.Primary_Contact__c);
        }
        map<Id,Contact> map_contact =new map<Id,Contact>([Select id, 
                                                          AccountId,email,Phone,
                                                          FirstName,LastName 
                                                          from Contact 
                                                          where Id in:set_contact]);
     //   list<user> list_user =new list<user>([select id, Razor_User_Id__c from user where id ='0056R00000CuTaxQAF']);
        
        for(Account acc:acclist){
            system.debug(oldmap.get(acc.id).ShippingAddress!=acc.ShippingAddress);
            if((acc.Type=='Upstream' || acc.Type=='Downstream') && acc.Primary_Contact__c!=null && acc.BillingStreet!=null && acc.BillingCity!=null
               && acc.BillingCountry!=null && acc.BillingState!= null && acc.BillingPostalCode !=null
               && acc.ShippingStreet !=null && acc.ShippingCity !=null && acc.ShippingState!= null
               && acc.ShippingCountry !=null && acc.ShippingPostalCode!=null
               && (acc.Type!=oldmap.get(acc.id).Type || oldmap.get(acc.id).ShippingAddress!=acc.ShippingAddress || acc.BillingAddress !=oldmap.get(acc.id).BillingAddress
                  || acc.Primary_Contact__c !=oldmap.get(acc.id).Primary_Contact__c || acc.Name !=oldmap.get(acc.id).Name
                  || acc.OwnerId !=oldmap.get(acc.id).OwnerId || acc.Work_Instruction__c !=oldmap.get(acc.id).Work_Instruction__c)){
                   Account_details_wrap Acc_wrap_obj =new Account_details_wrap();
                   Acc_wrap_obj.AccountName=acc.Name;
                   Acc_wrap_obj.AccountID =acc.id;
                   Acc_wrap_obj.Owner =label.razor_user_id;
                   Acc_wrap_obj.PrimaryContactFirstName =map_contact.get(acc.Primary_Contact__c).Firstname;
                   Acc_wrap_obj.PrimaryContactLastName =map_contact.get(acc.Primary_Contact__c).Lastname;
                   Acc_wrap_obj.PrimaryContactEmail =map_contact.get(acc.Primary_Contact__c).email;
                   Acc_wrap_obj.PrimaryContactPhone =map_contact.get(acc.Primary_Contact__c).Phone;
                   Acc_wrap_obj.BilllingAddressStreet=acc.BillingStreet;
                   Acc_wrap_obj.BillingAddressCity =acc.BillingCity;
                   Acc_wrap_obj.BillingAddressState =acc.BillingState;
                   Acc_wrap_obj.BillingAddressPostalCode =acc.BillingPostalCode;
                   Acc_wrap_obj.BillingAddressCountry =acc.BillingCountry;
                   Acc_wrap_obj.ShippingAddressStreet =acc.ShippingStreet;
                   Acc_wrap_obj.ShippingAddressCity =acc.ShippingCity;
                   Acc_wrap_obj.ShippingAddressState =acc.ShippingState;
                   Acc_wrap_obj.ShippingAddressPostCode =acc.ShippingPostalCode;
                   Acc_wrap_obj.ShippingAddressCountry =acc.ShippingCountry;
                   Acc_wrap_obj.AccountWorkInstructions =acc.Work_Instruction__c;
                   String Account_info =Json.serialize(Acc_wrap_obj);
                   if(callfrom=='insert'){
                       if( qouteIntegrationServiceClass.sentFromQouteIntegration==false
                         ){
                             SendAccountInfoToRazor.SendAccountinfotoRazor(acc.id,Account_info );              
                         }
                   }
                   else if(callfrom=='update'){
                       if(qouteIntegrationServiceClass.sentFromQouteIntegration==false
                         ){
                             SendAccountInfoToRazor.SendAccountinfotoRazor(acc.id, Account_info);              
                         }
                   }
               }
        }
    }
    public class Account_details_wrap{
        public String AccountName{get; set;} 
        public String AccountID{get; set;} 
        public String Owner{get; set;} 
        public String PrimaryContactFirstName{get; set;} 
        public String PrimaryContactLastName{get; set;} 
        public String PrimaryContactEmail{get; set;} 
        public String PrimaryContactPhone{get; set;} 
        public String BilllingAddressStreet{get; set;} 
        public String BillingAddressCity{get; set;} 
        public String BillingAddressState{get; set;} 
        public String BillingAddressPostalCode{get; set;} 
        public String BillingAddressCountry{get; set;} 
        public String ShippingAddressStreet{get; set;} 
        public String ShippingAddressCity{get; set;} 
        public String ShippingAddressState{get; set;} 
        public String ShippingAddressPostCode{get; set;} 
        public String ShippingAddressCountry{get; set;} 
        public String AccountWorkInstructions{get; set;} 
    }
    
    public static void update_contact_marketing_trigger(list<Account> acclist, map<id,account> oldmap){
        set<id> account_set_add_suppression = new set<id>();
        set<id> account_set_remove_suppression = new set<id>();
        list<contact> contact_list_add_suppression = new list<contact>();
        list<contact> contact_list_remove_suppression = new list<contact>();
        list<contact> updated_contact_list = new list<contact>();
        for(account acc:acclist){
            if(acc.Marketing_Suppression__c != oldmap.get(acc.Id).Marketing_Suppression__c 
               && acc.Marketing_Suppression__c != null){
                   account_set_add_suppression.add(acc.id);   
               }else if(acc.Marketing_Suppression__c != oldmap.get(acc.Id).Marketing_Suppression__c 
                 && acc.Marketing_Suppression__c == null){
                   account_set_remove_suppression.add(acc.id);
               }           
        }
        if(!account_set_add_suppression.isEmpty()){
            contact_list_add_suppression = [Select id,accountid from contact where accountid in:account_set_add_suppression 
                            AND Marketing_Suppression_Trigger__c = false
                            AND Outreach_Stage__c != 'Do Not Contact'
                            AND Outreach_Stage__c != 'Bad Contact Info'
                            AND Outreach_Stage__c != 'Bad Contact Info(Manual)'
                            AND Outreach_Stage__c != 'Not Interested'
                            AND Last_Quickmail_Import__c != Null];  
        }
        
        if(!account_set_remove_suppression.isEmpty()){
            contact_list_remove_suppression = [Select id,accountid from contact where accountid in:account_set_remove_suppression 
                            AND Marketing_Suppression_Trigger__c = true];  
        }
        if(!contact_list_add_suppression.isEmpty()){
            for(contact con:contact_list_add_suppression){
                contact con_obj = new contact();
                con_obj.id = con.id;
                con_obj.Marketing_Suppression_Trigger__c = true;
                updated_contact_list.add(con_obj);
            }  
        }
        if(!contact_list_remove_suppression.isEmpty()){
            for(contact con:contact_list_remove_suppression){
                contact con_obj = new contact();
                con_obj.id = con.id;
                con_obj.Marketing_Suppression_Trigger__c = false;
                updated_contact_list.add(con_obj);
            }  
        }
        
        if(!updated_contact_list.isEmpty()){
            update updated_contact_list;
        }
        
    }
  /*  
    public static void check_field_null_for_razor(list<Account> New_List_Account){
        set<Id> set_contact_id =new set<Id>();
        for(Account current_account:New_List_Account){
            set_contact_id.add(current_account.Primary_Contact__c);
        }
        map<Id,Contact> map_contact =new map<Id,Contact>([Select id, 
                                                          AccountId,email,Phone,
                                                          FirstName,LastName 
                                                          from Contact 
                                                          where Id in:set_contact_id]);
        for(Account current_account:New_List_Account){
            datetime createdate =datetime.valueOf('2022-11-2 11:34:39.000+0000');
            if((current_account.Type=='Upstream' || current_account.Type=='Downstream') && current_account.CreatedDate >createdate ){
                string NullFields ='';
                string contactNull ='';
                if(current_account.Primary_Contact__c==null){
                    NullFields ='Primary Contact';
                } if(current_account.BillingStreet==null){
                    if(NullFields!=''){
                        NullFields +=', Billing Street';
                    }else{
                        NullFields +='Billing Street';
                    }
                } if(current_account.BillingCity==null){
                    if(NullFields!=''){
                        NullFields +=', Billing City';
                    }else{
                        NullFields +='Billing City';
                    }
                } if(current_account.BillingCountry==null){
                    if(NullFields!=''){
                        NullFields +=', Billing Country';
                    }else{
                        NullFields +='Billing Country';
                    }                
                } if(current_account.BillingState== ''){
                    if(NullFields!=''){
                        NullFields +=', Billing State';
                    }else{
                        NullFields +='Billing State';
                    }                
                } if(current_account.BillingPostalCode==null){
                    if(NullFields!=''){
                        NullFields +=', Billing Postal Code';
                    }else{
                        NullFields +='Billing Postal Code';
                    }                
                } if(current_account.ShippingStreet ==null){
                    if(NullFields!=''){
                        NullFields +=', Shipping Street';
                    }else{
                        NullFields +='Shipping Street';
                    }                
                } if(current_account.ShippingCity==null){
                    if(NullFields!=''){
                        NullFields +=', Shipping City';
                    }else{
                        NullFields +='Shipping City';
                    }                
                } if(current_account.ShippingState== ''){
                    if(NullFields!=''){
                        NullFields +=', Shipping State';
                    }else{
                        NullFields +='Shipping State';
                    }                
                } if(current_account.ShippingCountry ==null){
                    if(NullFields!=''){
                        NullFields +=', Shipping Country';
                    }else{
                        NullFields +='Shipping Country';
                    }                
                } if(current_account.ShippingPostalCode==null){
                    if(NullFields!=''){
                        NullFields +=', Shipping Postal Code';
                    }else{
                        NullFields +='Shipping Postal Code';
                    }
                } if(!test.isRunningTest() && current_account.Primary_Contact__c!=null){
                    if(map_contact.get(current_account.Primary_Contact__c).email ==null){
                        if(contactNull!=''){
                            contactNull +='Email';
                        }else{
                            contactNull +='Email';
                        }
                    } if(map_contact.get(current_account.Primary_Contact__c).Phone ==null){
                        if(contactNull!=''){
                            contactNull +=', Phone';
                        }else{
                            contactNull +='Phone';
                        }
                    } if(map_contact.get(current_account.Primary_Contact__c).FirstName ==null){
                        if(contactNull!=''){
                            contactNull +=', FirstName';
                        }else{
                            contactNull +='FirstName';
                        }
                    } if(map_contact.get(current_account.Primary_Contact__c).LastName ==null){
                        if(contactNull!=''){
                            contactNull +=', LastName';
                        }else{
                            contactNull +='LastName';
                        }
                    } 
                }
                if(!test.isRunningTest()){
                    if(NullFields !='' && contactNull ==''){
                        current_account.addError(NullFields+' Cannot be Null/Blank');
                    }else if(NullFields =='' && contactNull !=''){
                        current_account.addError('Primary Contact\'s '+contactNull+' Cannot be Null/Blank');
                    }else if(NullFields !='' && contactNull !=''){
                        current_account.addError(NullFields+' And Primary Contact\'s '+contactNull +' Cannot be Null/Blank');
                    }
                }
            }
        }
    }
*/
    
    public static void update_ZI_Workflow_Name_Last_Update(list<Account> New_List_Account,map<id,account> oldmap){
        if(System.URL.getCurrentRequestUrl().getPath().toLowerCase().contains('/services') ){
            system.debug('source test '+System.URL.getCurrentRequestUrl().getPath());
            for(Account acc:New_List_Account){
                if(acc.ZI_Workflow_Name__c != oldmap.get(acc.id).ZI_Workflow_Name__c ){
                    acc.ZI_Workflow_Name_Last_Update__c = system.today();
                }
                
            }
            
        }  
        
  //       system.debug('source test 2'+System.URL.getCurrentRequestUrl().getPath());
        
    }
    
  /*  
    public static void update_invoice_email(list<Account> New_List_Account,map<id,account> oldmap){
        set<id> account_set = new set<id>();
        list<lot__c> lotlist = new list<lot__c>();
        list<string> account_email = new list<string>();
        list<string> lot_email = new list<string>();
        list<lot__c> updated_lot_list = new list<lot__c>();
        map<id,string> account_map = new map<id,string>();
        map<string,string> lot_email_map = new map<string,string>();
        for(account acc :New_List_Account){
            if(acc.Invoice_Email_Recipient__c != oldmap.get(acc.id).Invoice_Email_Recipient__c 
                && acc.Invoice_Email_Recipient__c != null){
                 account_set.add(acc.id); 
                 account_email = acc.Invoice_Email_Recipient__c.split(';'); 
                 account_map.put(acc.id,acc.Invoice_Email_Recipient__c);   
            } 
        }
        
        system.debug('account_email '+account_email);
        if(!account_set.isEmpty()){
          lotlist = [select id,name,Invoice_Email_Recipient__c,Account__c 
                     from lot__c 
                     where account__c in:account_set
                    and lot_status__c != 'Settled'];    
        }
        system.debug('lotlist '+lotlist);
      
        if(!lotlist.isEmpty()){            
        
        for(lot__c lot:lotlist){
            string email_value = '';
            lot__c lotobj = new lot__c();
            for(string acc:account_email){         
                if(lot.Invoice_Email_Recipient__c != null){
                    if(!lot.Invoice_Email_Recipient__c.contains(acc)){
                        system.debug('dsnt contains');
                        if(email_value == ''){
                            email_value = lot.Invoice_Email_Recipient__c+';'+acc;   
                        }else{
                            email_value =  email_value+';'+acc;
                        }
                        system.debug('email_value '+email_value);
                    }else{
                   //      email_value = lot.Invoice_Email_Recipient__c;
                    }   
                }else{
                    system.debug('blank recipient');
                    lotobj.Invoice_Email_Recipient__c = account_map.get(lot.Account__c);         
                } 
            }
            lotobj.id = lot.id;
            if(email_value != ''){
             lotobj.Invoice_Email_Recipient__c = email_value;     
            }
           
            updated_lot_list.add(lotobj);
         }   
        }
        
        if(!updated_lot_list.isEmpty()){
            system.debug('updated_lot_list '+updated_lot_list);
            update updated_lot_list;
        }
        
        
    }
*/
    
}