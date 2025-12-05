public class Opportunity_Services_trigger_controller {
    private static String lotOppServicesSwitch = Label.Lot_Opp_Services_Switch;
    public static void afterUpdate(List<Opportunity_Services__c> opportunity_newlist, map<id, Opportunity_Services__c> opportunity_newmap
                                   ,list<Opportunity_Services__c> opportunity_oldlist,map<id, Opportunity_Services__c> opportunity_oldmap)
    {
        update_grand_total(opportunity_newlist);
        //if(lotOppServicesSwitch == 'Y')
          //  update_opp_service_fields_approval(opportunity_newlist);//v2.0
    }
    public static void beforeInsert(List<Opportunity_Services__c> opportunity_newlist, map<id, Opportunity_Services__c> opportunity_newmap
                                   ,list<Opportunity_Services__c> opportunity_oldlist,map<id, Opportunity_Services__c> opportunity_oldmap)
    {
        update_opp_service_name(opportunity_newlist);
        check_duplicate(opportunity_newlist);
        update_unit_price(opportunity_newlist);
        system.debug('inside OS Controller Before Insert');
    }
     public static void beforeUpdate(List<Opportunity_Services__c> opportunity_newlist, map<id, Opportunity_Services__c> opportunity_newmap
                                   ,list<Opportunity_Services__c> opportunity_oldlist,map<id, Opportunity_Services__c> opportunity_oldmap)
    {
        update_unit_price(Trigger.New);
        update_opp_service_name(Trigger.New);
        Update_manual_updated_fields(Trigger.New);
        system.debug('inside Before Update');
        //if(lotOppServicesSwitch == 'Y')
            //update_opp_service_fields(opportunity_newlist,opportunity_oldmap);//v2.0
        
    }
    /*public static void update_opp_service_fields(List<Opportunity_Services__c> new_list_opportunity_services,
                                                 Map<Id, Opportunity_Services__c> opportunity_oldmap){ //v2.0
         for (Opportunity_Services__c opp_ser:new_list_opportunity_services) {
        Opportunity_Services__c oldRecord = opportunity_oldmap.get(opp_ser.Id);
        // Check if Quantity or Total Price fields are updated
        if (opp_ser.Unit_Price__c != oldRecord.Unit_Price__c) {
              // Store old values before submission for approval
                opp_ser.Old_Unit_Price__c = oldRecord.Unit_Price__c;
                 // Check if the record has already been submitted for approval
            if (opp_ser.Required_for_Approval__c != true) {
                // Only set Required_for_Approval__c to true if it's not already set
                opp_ser.Required_for_Approval__c = true;
            }           }
            if(opp_ser.Approval_Status__c == 'Rejected'){
                opp_ser.Required_for_Approval__c = false;
               opp_ser.Approval_Status__c = 'Rejection';
             
          }
        }
      }
  private static Boolean hasRun = false;
    public static void update_opp_service_fields_approval(List<Opportunity_Services__c> newList) {
    List<Approval.ProcessSubmitRequest> approvalRequests = new List<Approval.ProcessSubmitRequest>();
    String processName = Label.Opp_Service_Approval_Proc_Name;
    
    // Prevent recursion using a static variable in a helper class
    if (!hasRun) {
        hasRun = true;

        // Fetch records already in the approval process
        Set<Id> recordsInApproval = new Set<Id>();
        for (ProcessInstance pi : [SELECT TargetObjectId FROM ProcessInstance WHERE TargetObjectId IN :newList AND Status = 'Pending']) {
            recordsInApproval.add(pi.TargetObjectId);
        }

        // Loop through and only submit records not already in approval
        for (Opportunity_Services__c os : newList) {
            if (os.Required_for_Approval__c && !recordsInApproval.contains(os.Id)) {
                Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                req.setObjectId(os.Id);
                req.setSubmitterId(UserInfo.getUserId());
                req.setProcessDefinitionNameOrId(processName);
                approvalRequests.add(req);
            }
        }

        // Submit approval requests if any
        if (!approvalRequests.isEmpty()) {
            try {
                Approval.ProcessResult[] results = Approval.process(approvalRequests);
            } catch (Exception e) {
                System.debug('Approval submission error: ' + e.getMessage());
            }
        }
    }
}
*/
    public static void update_grand_total(List<Opportunity_Services__c> new_list_opportunity_services){
        set<id>set_opp_id =new set<Id>();
        list<Opportunity> opp_list=New list<Opportunity>();
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            set_opp_id.add(opp_ser.opportunity__c);
        }
        list<AggregateResult> opp_service_list =[Select sum(Total_price__c) total_price,opportunity__c from Opportunity_Services__c where opportunity__c=:set_opp_id group by opportunity__c];
        for(AggregateResult agr_obj:opp_service_list){
            Opportunity opp_obj =new Opportunity();
            opp_obj.id=(id)agr_obj.get('opportunity__c');
            opp_obj.Grand_Total_Services__c =(Decimal)agr_obj.get('total_price');
            opp_list.add(opp_obj);
        }
        if(!opp_list.isempty()){
           update opp_list; 
        }
    }
    
    public static void update_opp_service_name(List<Opportunity_Services__c> new_list_opportunity_services){
        set<id>set_opp_servc_id =new set<Id>();
        map<id,Services__c> map_of_services = new map<id,Services__c>();
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            if(opp_ser.Services__c != null){
              set_opp_servc_id.add(opp_ser.Services__c);  
            }
         }
        if(!set_opp_servc_id.isEmpty()){
         map_of_services = new map<id,Services__c>([select id,name from Services__c where id in:set_opp_servc_id]);   
        }
         
        if(!map_of_services.isEmpty()){
            for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
                opp_ser.Name = map_of_services.get(opp_ser.Services__c).name;
            }  
        }
     }
    
    public static void check_duplicate(List<Opportunity_Services__c> new_list_opportunity_services){
        set<id> set_of_opportunity = new set<id>();
        set<string> set_of_opp_services_name = new set<string>();
        map<string,Opportunity_Services__c> map_of_opp_service = new map<string,Opportunity_Services__c>();
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            if(opp_ser.Opportunity__c != null){
                set_of_opp_services_name.add(opp_ser.Name);
                set_of_opportunity.add(opp_ser.Opportunity__c);
            }
        }
        
        list<Opportunity_Services__c> opp_service_name = [select id ,name from Opportunity_Services__c where Opportunity__c in:set_of_opportunity];
        for(Opportunity_Services__c opp_ser :opp_service_name){
           map_of_opp_service.put(opp_ser.name,opp_ser); 
        }
        
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            if(map_of_opp_service.containsKey(opp_ser.name)){
               opp_ser.adderror('Record With Same Name Already Exist'); 
            }
        }
    }
    
    public static void update_unit_price(List<Opportunity_Services__c> new_list_opportunity_services){
         set<id>set_opp_servc_id =new set<Id>();
         map<id,Services__c> map_of_services = new map<id,Services__c>();
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            if (opp_ser.Services__c != null)
            set_opp_servc_id.add(opp_ser.Services__c);
            
        } 
        
        system.debug('set_opp_servc_id '+set_opp_servc_id);
         map_of_services = new map<id,Services__c>([select id,name from Services__c where id in:set_opp_servc_id]);
        system.debug('map_of_services '+map_of_services);
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            Services__c service = map_of_services.get(opp_ser.Services__c);
            if(service != null && service.name !='Buyout Price'){
                if(opp_ser.Unit_Price__c > 0){
         //           opp_ser.Unit_Price__c = opp_ser.Unit_Price__c *(-1);  
                }
                
            }
        }
        
        
    }
    public static void Update_manual_updated_fields(List<Opportunity_Services__c> new_list_opportunity_services){
        set<id>set_opp_id =new set<Id>();
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            set_opp_id.add(opp_ser.Opportunity__c); 
        } 
        map<id,Opportunity> map_of_services = new map<id,Opportunity>([Select Id,Gross_Weight__c,Per_lb_rate__c From Opportunity where id in:set_opp_id]);
        for(Opportunity_Services__c opp_ser:new_list_opportunity_services){
            if((opp_ser.Quantity__c!=map_of_services.get(opp_ser.Opportunity__c).Gross_Weight__c || opp_ser.Unit_Price__c!=map_of_services.get(opp_ser.Opportunity__c).Per_lb_rate__c+map_of_services.get(opp_ser.Opportunity__c).Per_lb_rate__c*0.2) && opp_ser.Manually_Updated__c==false){
                opp_ser.Manually_Updated__c =true;
            }
        }
    }
}