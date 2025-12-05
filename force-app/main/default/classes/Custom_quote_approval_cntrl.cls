public class Custom_quote_approval_cntrl {
    @AuraEnabled( cacheable = true )
    public static List<Quote_details> get_opp_details(id oppid){
        List<Quote_details> Quote_details_list = New List<Quote_details>();
        Set<Id> set_process_instanc_id = New Set<Id>();
        List<Quote_Calculation__c> list_quote_calc =[Select id,Unit_Offer_Price__c,Master_Item__r.name,Unit_Value_Manual__c,Name,lastmodifieddate
                                                     ,(Select Comments From ProcessSteps ORDER BY CreatedDate DESC limit 1)
                                                     ,(SELECT Id,Status,Lastactor.Name,lastmodifieddate FROM ProcessInstances ORDER BY CreatedDate DESC limit 1) 
                                                     from Quote_Calculation__c where Opportunity__c =:oppid];
        For(Quote_Calculation__c qoute_calc:list_quote_calc){
            if(!qoute_calc.ProcessInstances.isEmpty()){
                set_process_instanc_id.add(qoute_calc.ProcessInstances[0].Id);   
            }           
        }
        System.debug('set_process_instanc_id '+set_process_instanc_id);
        Map<String,ProcessInstanceStep> map_instance =New Map<String,ProcessInstanceStep>();
        List<ProcessInstanceStep> list_instanc=[SELECT Comments,StepStatus,ProcessInstanceId,CreatedDate FROM ProcessInstanceStep where ProcessInstanceId =:set_process_instanc_id ORDER BY CreatedDate DESC];
        For(ProcessInstanceStep pis:list_instanc){
            if(pis.StepStatus =='Started'){
                map_instance.put(pis.ProcessInstanceId+'Pending',pis);
            }else if(pis.StepStatus =='Approved'){
                map_instance.put(pis.ProcessInstanceId+'Approved',pis);
            }else if(pis.StepStatus =='Rejected'){
                map_instance.put(pis.ProcessInstanceId+'Rejected',pis);
            }
        }
        System.debug('map_instance'+map_instance);
        For(Quote_Calculation__c qoute_calc:list_quote_calc){
            Quote_details quote_detail_obj =New Quote_details();
            quote_detail_obj.Id =qoute_calc.Id;
            quote_detail_obj.unitOfferPrice =qoute_calc.Unit_Offer_Price__c;
            quote_detail_obj.unitPriceManual =qoute_calc.Unit_Value_Manual__c;
            quote_detail_obj.partnumber=qoute_calc.Master_Item__r.name;
            quote_detail_obj.quotename =qoute_calc.Name;
            if(!qoute_calc.ProcessInstances.isEmpty()){
                quote_detail_obj.Commentstr =map_instance.get(qoute_calc.ProcessInstances[0].Id+qoute_calc.ProcessInstances[0].Status).Comments==null?'':map_instance.get(qoute_calc.ProcessInstances[0].Id+qoute_calc.ProcessInstances[0].Status).Comments;
                quote_detail_obj.approvalstatus =qoute_calc.ProcessInstances[0].Status;
                quote_detail_obj.lastactorName =qoute_calc.ProcessInstances[0].Lastactor.Name;
                if(qoute_calc.ProcessInstances[0].Status =='Rejected' && qoute_calc.lastmodifieddate >qoute_calc.ProcessInstances[0].lastmodifieddate){
                    quote_detail_obj.approvalstatus ='Approval Required';
                    quote_detail_obj.Commentstr ='';
                }
                if( qoute_calc.ProcessInstances[0].Status =='Rejected'  && qoute_calc.lastmodifieddate <qoute_calc.ProcessInstances[0].lastmodifieddate){
                    quote_detail_obj.editabletrue = true;
                    quote_detail_obj.format='slds-text-font_monospace slds-text-color_destructive';
                }
                
                if(qoute_calc.ProcessInstances[0].Status !='Rejected' 
                   && qoute_calc.ProcessInstances[0].Status =='Pending' 
                   && qoute_calc.ProcessInstances[0].Status =='Approved'){
                       quote_detail_obj.approvalstatus ='Approval is Not Required';
                       quote_detail_obj.editabletrue = true;
                       quote_detail_obj.format='slds-text-font_monospace slds-text-color_success';
                   }
                if(qoute_calc.ProcessInstances[0].Status =='Pending' ){
                    quote_detail_obj.format='slds-text-font_monospace slds-text-color_destructive';
                }if(qoute_calc.ProcessInstances[0].Status =='Approved'){
                    quote_detail_obj.format='slds-text-font_monospace slds-text-color_success';
                }
            }else{
                if(qoute_calc.Unit_Value_Manual__c!=null && qoute_calc.Unit_Value_Manual__c!=0){
                    quote_detail_obj.approvalstatus ='Approval Required';
                }else{
                quote_detail_obj.approvalstatus ='Approval is Not Required';
                quote_detail_obj.editabletrue = true;
                }
             //   quote_detail_obj.format='slds-text-font_monospace slds-text-color_success';
            }
            
            Quote_details_list.add(quote_detail_obj);
        }
        return Quote_details_list;
    }
    @AuraEnabled
    public static string update_Quote_calc(string data) {
        System.debug('data '+data);
        //  List<Quote_calc_fields> drafts = (List<Quote_calc_fields>) JSON.deserialize(data, List<Quote_calc_fields>.class);
        list<custom_quote_parser> responseWrapperVal = custom_quote_parser.parse(data);
         
        try {
            list<Quote_Calculation__c> lst_quote_calc =New list<Quote_Calculation__c>();
            for(custom_quote_parser obj :responseWrapperVal){
                Quote_Calculation__c obj_quote =new Quote_Calculation__c();
                obj_quote.id=obj.id;
                obj_quote.Unit_Value_Manual__c =obj.unitPriceManual;
                lst_quote_calc.add(obj_quote);
            }
            System.debug('Quote_calc_ForUpdate '+responseWrapperVal);
            System.debug('Quote_calc_ForUpdate'+lst_quote_calc);
            update lst_quote_calc;
            return 'Success: Quote Calculation updated successfully';
        }
        catch (Exception e) {
            return 'The following exception has occurred: ' + e.getMessage();
        }
    }
    @AuraEnabled
    public static string sendapprovalRecords(String selectedRows, id opp_id) {
        List < Quote_details > listMAWs = ( List < Quote_details > )JSON.deserialize( selectedRows, List < Quote_details >.class );
        system.debug('listMAWs '+listMAWs);
        system.debug('opp_id '+opp_id);
        for ( Quote_details objMAW : listMAWs ) {
            Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
            req1.setComments('Quote Submitted for approval');
            req1.setObjectId(objMAW.Id);
            Approval.ProcessResult approvalResult = Approval.process(req1);
            System.debug('Quote submitted for approval successfully: '+approvalResult .isSuccess());
        }
        Quote_calculation_email_draft_cntrl.send_quote_details(opp_id);
        return 'done';
    }
    @AuraEnabled
    public static string NotifyRecords(String opp_id) {
        Quote_calculation_email_draft_cntrl.send_quote_details(opp_id);
        return 'done';
    }
    public class Quote_calc_fields {
        
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public Decimal unitPriceManual;
    }
    public class Quote_details {
        
        @AuraEnabled
        public String Id;
        @AuraEnabled
        public String approvalstatus;
        @AuraEnabled
        public String quotename;
        @AuraEnabled
        public String partnumber;
        @AuraEnabled
        public Decimal unitOfferPrice;
        @AuraEnabled
        public Decimal unitPriceManual;
        @AuraEnabled
        public String Commentstr;
        @AuraEnabled
        public String lastactorName;
        @AuraEnabled
        public Boolean editabletrue =false;
        @AuraEnabled
        public string format;
        
    }
}