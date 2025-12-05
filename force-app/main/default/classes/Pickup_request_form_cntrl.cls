public class Pickup_request_form_cntrl {
    
    @AuraEnabled
    public static list<opp_Wrapper> get_loggedin_user_details(id opp_id){
       list<opp_Wrapper> opp_Wrapper_list =new list<opp_Wrapper>();
    list<Opportunity> opplist =[select id, AccountId, Primary_Contact__c from Opportunity where id =:opp_id];
    id user_id = UserInfo.getUserId();
    list<user> user_list = [select id,name from user where id=:user_id]; 
        for(Opportunity opp_obj:opplist){
            opp_Wrapper opp_Wrapper_obj =New opp_Wrapper();
            opp_Wrapper_obj.oppid =opp_obj.id;
            opp_Wrapper_obj.Account_id =opp_obj.AccountId;
            opp_Wrapper_obj.Contact_id =opp_obj.Primary_Contact__c;
            opp_Wrapper_obj.User_name =user_list[0].name;
            opp_Wrapper_obj.User_id =user_list[0].id;
            opp_Wrapper_list.add(opp_Wrapper_obj);
        }
    return opp_Wrapper_list;  
        
    }
     public class opp_Wrapper {
        
        @AuraEnabled
        public String oppid;
        @AuraEnabled
        public String Account_id;
        @AuraEnabled
        public String Contact_id;
        @AuraEnabled
        public String User_id;
         @AuraEnabled
        public String User_name;
     }
     @AuraEnabled
    public static string send_Info_portal(string opp_id,string Account_id,string contact_id,string user_id,string comment){
        opp_Wrapper_portal opp_Wrapper_portal_obj =new opp_Wrapper_portal();
        opp_Wrapper_portal_obj.opportunity_id = opp_id;
        opp_Wrapper_portal_obj.account_id = Account_id;
        opp_Wrapper_portal_obj.sent_to_id = contact_id;
        opp_Wrapper_portal_obj.sent_by_id = user_id;
        opp_Wrapper_portal_obj.comment = comment;
        String pickup_details =Json.serialize(opp_Wrapper_portal_obj);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        string url = label.portal_Itad_usa+'createLogisticsRequirement';
        system.debug(url);
        String Endpointurl = url.replace(' ', '%20');
        system.debug(Endpointurl);
        request.setEndpoint(Endpointurl);        
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(120000);
        request.setMethod('POST');
        request.setBody(pickup_details);
        system.debug(pickup_details);
        if(!Test.isRunningTest()){
       HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
            System.debug('DEBUFF-'+response.getBody());
            return 'done';
        } else {
            System.debug('DEBUFF-'+response.getBody());
            return 'error';
        }
        }
        return 'done';
    }
    public class opp_Wrapper_portal {
        
        @AuraEnabled
        public String opportunity_id;
        @AuraEnabled
        public String account_id;
        @AuraEnabled
        public String sent_to_id;
        @AuraEnabled
        public String sent_by_id;
        @AuraEnabled
        public String comment;
     }
}