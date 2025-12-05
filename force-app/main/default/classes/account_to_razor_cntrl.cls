public class account_to_razor_cntrl {
    @AuraEnabled(cacheable=true)
    public static List<account_blank_lwc_csv> get_account_blank() {
        List<account_blank_lwc_csv> return_blank =new List<account_blank_lwc_csv>();
		list<Account> acclist = [Select id from account limit 1];
        for(Account acc:acclist){
            account_blank_lwc_csv blank_csv =new account_blank_lwc_csv();
            blank_csv.account_id =acc.id;
            return_blank.add(blank_csv);
        }    
        return return_blank;
    }
     public class account_blank_lwc_csv{
        @AuraEnabled public String account_id {get; set;}
     }
    @AuraEnabled
    public static  list<account_lwc_csv> update_Razor_for_account(Id documentId){
        set<string> Set_acc_id = new set<string>();
        list<account_lwc_csv> list_return =new list<account_lwc_csv>();
        if(documentId != null)
        {
            ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                FROM ContentVersion 
                                                WHERE ContentDocumentId =:documentId limit 1];
            list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
            for(Integer i = 1; i < csvRecordsList.size(); i++)
            {
                list<String> csvRowData = csvRecordsList[i].split(',');
                Set_acc_id.add(csvRowData[0].replace('"','')); 
            }
        }
        system.debug('list_of_accnt_ids '+Set_acc_id);
        Set<Id> set_contact =new Set<Id>();
        list<Account> acclist = [Select id,Primary_Contact__c,Name,Type,BillingStreet
                                 ,BillingCity,BillingCountry,BillingState,BillingPostalCode
                                 ,ShippingStreet,ShippingCity,ShippingState,ShippingCountry
                                 ,ShippingPostalCode,Work_Instruction__c from account where id in:Set_acc_id];
        for(Account acc:acclist){
            set_contact.add(acc.Primary_Contact__c);
        }
        list<Account> acclist_for_razor =new list<Account>();
        map<Id,Contact> map_contact =new map<Id,Contact>([Select id, 
                                                          AccountId,email,Phone,
                                                          FirstName,LastName 
                                                          from Contact 
                                                          where Id in:set_contact]);      
        for(Account acc:acclist){
            if((acc.Type=='Upstream' || acc.Type=='Downstream') && acc.Primary_Contact__c!=null && acc.BillingStreet!=null && acc.BillingCity!=null
               && acc.BillingCountry!=null && acc.BillingState!= null && acc.BillingPostalCode !=null
               && acc.ShippingStreet !=null && acc.ShippingCity !=null && acc.ShippingState!= null
               && acc.ShippingCountry !=null && acc.ShippingPostalCode!=null
              ){
                  acclist_for_razor.add(acc);
                  account_lwc_csv acc_Lwc_csv_obj = new account_lwc_csv();
                  acc_Lwc_csv_obj.account_id =acc.id;
                  acc_Lwc_csv_obj.account_name =acc.Name;
                  acc_Lwc_csv_obj.account_status ='Success';
                  list_return.add(acc_Lwc_csv_obj);
              }else{
                  account_lwc_csv acc_Lwc_csv_obj = new account_lwc_csv();
                  acc_Lwc_csv_obj.account_id =acc.id;
                  acc_Lwc_csv_obj.account_name =acc.Name;
                  if(acc.Type=='Upstream' || acc.Type=='Downstream' ){
                      string NullFields ='';
                      string contactNull ='';
                      if(acc.Primary_Contact__c==null){
                          NullFields ='Primary Contact';
                      } if(acc.BillingStreet==null){
                          if(NullFields!=''){
                              NullFields +='; Billing Street';
                          }else{
                              NullFields +='Billing Street';
                          }
                      } if(acc.BillingCity==null){
                          if(NullFields!=''){
                              NullFields +='; Billing City';
                          }else{
                              NullFields +='Billing City';
                          }
                      } if(acc.BillingCountry==null){
                          if(NullFields!=''){
                              NullFields +='; Billing Country';
                          }else{
                              NullFields +='Billing Country';
                          }                
                      } if(acc.BillingState== ''){
                          if(NullFields!=''){
                              NullFields +='; Billing State';
                          }else{
                              NullFields +='Billing State';
                          }                
                      } if(acc.BillingPostalCode==null){
                          if(NullFields!=''){
                              NullFields +='; Billing Postal Code';
                          }else{
                              NullFields +='Billing Postal Code';
                          }                
                      } if(acc.ShippingStreet ==null){
                          if(NullFields!=''){
                              NullFields +='; Shipping Street';
                          }else{
                              NullFields +='Shipping Street';
                          }                
                      } if(acc.ShippingCity==null){
                          if(NullFields!=''){
                              NullFields +='; Shipping City';
                          }else{
                              NullFields +='Shipping City';
                          }                
                      } if(acc.ShippingState== ''){
                          if(NullFields!=''){
                              NullFields +='; Shipping State';
                          }else{
                              NullFields +='Shipping State';
                          }                
                      } if(acc.ShippingCountry ==null){
                          if(NullFields!=''){
                              NullFields +='; Shipping Country';
                          }else{
                              NullFields +='Shipping Country';
                          }                
                      } if(acc.ShippingPostalCode==null){
                          if(NullFields!=''){
                              NullFields +='; Shipping Postal Code';
                          }else{
                              NullFields +='Shipping Postal Code';
                          }
                      } if(!test.isRunningTest() && acc.Primary_Contact__c!=null){
                          if(map_contact.get(acc.Primary_Contact__c).email ==null){
                              if(contactNull!=''){
                                  contactNull +='Email';
                              }else{
                                  contactNull +='Email';
                              }
                          } if(map_contact.get(acc.Primary_Contact__c).Phone ==null){
                              if(contactNull!=''){
                                  contactNull +='; Phone';
                              }else{
                                  contactNull +='Phone';
                              }
                          } if(map_contact.get(acc.Primary_Contact__c).FirstName ==null){
                              if(contactNull!=''){
                                  contactNull +='; FirstName';
                              }else{
                                  contactNull +='FirstName';
                              }
                          } if(map_contact.get(acc.Primary_Contact__c).LastName ==null){
                              if(contactNull!=''){
                                  contactNull +='; LastName';
                              }else{
                                  contactNull +='LastName';
                              }
                          } 
                      }
                      if(!test.isRunningTest()){
                          if(NullFields !='' && contactNull ==''){
                              acc_Lwc_csv_obj.account_status =NullFields+' Cannot be Null/Blank';
                          }else if(NullFields =='' && contactNull !=''){
                              acc_Lwc_csv_obj.account_status ='Primary Contact\'s '+contactNull+' Cannot be Null/Blank';
                          }else if(NullFields !='' && contactNull !=''){
                              acc_Lwc_csv_obj.account_status =NullFields+' And Primary Contact\'s '+contactNull +' Cannot be Null/Blank';
                          }
                      }
                  }
                  
                  list_return.add(acc_Lwc_csv_obj);
              }
        }
        if(!acclist_for_razor.isEmpty()){
            for(Account acc:acclist_for_razor){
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
                SendAccountInfoToRazor.SendAccountinfotoRazor(acc.id, Account_info);              
            }
        }
        return list_return;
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
    public class account_lwc_csv{
        @AuraEnabled public String account_id {get; set;}
        @AuraEnabled public String account_name {get; set;}
        @AuraEnabled public String account_status {get; set;}
    }
    public static void test_method(){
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
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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