public class Quote_calculation_mass_Approval_cntrl {
    @AuraEnabled( cacheable = true )
    public static List < MassApprovalWrapper > fetchPendingApprovalRecords(String opp_id) {
        List<Quote_calculation__c> Quote_calc_list =[Select Id,name,Unit_Offer_Price__c,Master_Item__r.name,Unit_Value_Manual__c from Quote_Calculation__c where Opportunity__c =:opp_id];
        Map<Id,Quote_calculation__c> Quote_calc_Map =New Map<Id,Quote_calculation__c>(Quote_calc_list);
        Map<Id,string> Quote_calc_Map_Approval =New Map<Id,string>();
        List < MassApprovalWrapper > listMAWs = new List < MassApprovalWrapper >();
        Set < Id > setRecordIds = new Set < Id >();
        Set<Id> set_process_instanc_id = New Set<Id>();
        List<Quote_Calculation__c> list_quote_calc =[Select id,Unit_Offer_Price__c,Master_Item__r.name,Unit_Value_Manual__c,Name,lastmodifieddate
                                                     ,(Select Comments From ProcessSteps ORDER BY CreatedDate DESC limit 1)
                                                     ,(SELECT Id,Status,LastActor.name,lastmodifieddate FROM ProcessInstances ORDER BY CreatedDate DESC limit 1) 
                                                     from Quote_Calculation__c where Opportunity__c =:opp_id];
        For(Quote_Calculation__c qoute_calc:list_quote_calc){
            if(!qoute_calc.ProcessInstances.isEmpty()){
                set_process_instanc_id.add(qoute_calc.ProcessInstances[0].Id);
            }
        }
        System.debug('set_process_instanc_id '+set_process_instanc_id);
        Map<String,ProcessInstanceStep> map_instance =New Map<String,ProcessInstanceStep>();
        List<ProcessInstanceStep> list_instanc=[SELECT id,Comments,Actor.name,StepStatus,ProcessInstanceId FROM ProcessInstanceStep where ProcessInstanceId =:set_process_instanc_id ORDER BY CreatedDate DESC];
        system.debug('list_instanc '+list_instanc);
        For(ProcessInstanceStep pis:list_instanc){
            if(pis.StepStatus =='Started'){
                map_instance.put(pis.ProcessInstanceId+'Pending',pis);
            }else if(pis.StepStatus =='Approved'){
                map_instance.put(pis.ProcessInstanceId+'Approved',pis);
            }else if(pis.StepStatus =='Rejected'){
                map_instance.put(pis.ProcessInstanceId+'Rejected',pis);
            }
        }
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId IN:Quote_calc_list
            And ActorId =: UserInfo.getUserId()
        ];
        system.debug('listPIWs' +listPIWs);
        
        for ( ProcessInstanceWorkitem objPIW : listPIWs ) {
            Quote_calc_Map_Approval.put(objPIW.ProcessInstance.TargetObjectId,objPIW.ProcessInstance.TargetObjectId);
            MassApprovalWrapper objMAW = new MassApprovalWrapper();
            objMAW.PIWId = objPIW.Id;
            objMAW.status = objPIW.ProcessInstance.Status;
            objMAW.objectRecordId = objPIW.ProcessInstance.TargetObjectId;
            objMAW.name = objPIW.ProcessInstance.TargetObject.Name;
            objMAW.partnumber=Quote_calc_Map.get(objPIW.ProcessInstance.TargetObjectId).Master_Item__r.name;
            objMAW.objType = objPIW.ProcessInstance.TargetObject.Type;
            objMAW.unitOfferPrice =Quote_calc_Map.get(objPIW.ProcessInstance.TargetObjectId).Unit_Offer_Price__c;
            objMAW.unitPriceManual =Quote_calc_Map.get(objPIW.ProcessInstance.TargetObjectId).Unit_Value_Manual__c;
            objMAW.format = 'slds-text-font_monospace slds-text-color_destructive'; 
            if(Quote_calc_Map.get(objPIW.ProcessInstance.TargetObjectId).Unit_Offer_Price__c == Quote_calc_Map.get(objPIW.ProcessInstance.TargetObjectId).Unit_Value_Manual__c){
                objMAW.Select_for_Approval = false; 
            }
            listMAWs.add( objMAW );
            
        }
        
        
        
        For(Quote_Calculation__c qoute_calc:list_quote_calc){
            if(!Quote_calc_Map_Approval.containskey(qoute_calc.Id)){
                
                MassApprovalWrapper quote_detail_obj = new MassApprovalWrapper();
                
                Quote_calc_Map_Approval.put(qoute_calc.id,qoute_calc.id);  
                quote_detail_obj.objectRecordId =qoute_calc.Id;
                if(!qoute_calc.ProcessInstances.isEmpty()){
                    quote_detail_obj.PIWId = qoute_calc.ProcessInstances[0].Id; 
                    quote_detail_obj.Commentstr =map_instance.get(qoute_calc.ProcessInstances[0].Id+qoute_calc.ProcessInstances[0].Status).Comments==null?'':map_instance.get(qoute_calc.ProcessInstances[0].Id+qoute_calc.ProcessInstances[0].Status).Comments;
                    quote_detail_obj.status =qoute_calc.ProcessInstances[0].Status;
                    quote_detail_obj.partnumber=qoute_calc.Master_Item__r.name;
                    quote_detail_obj.format = 'slds-text-color_success';
                    quote_detail_obj.Approved_by = map_instance.get(qoute_calc.ProcessInstances[0].id+qoute_calc.ProcessInstances[0].Status).Actor.name;
                    if(quote_detail_obj.status =='Rejected' && qoute_calc.lastmodifieddate >qoute_calc.ProcessInstances[0].lastmodifieddate){
                        quote_detail_obj.status = 'Approval Required';
                        quote_detail_obj.editabletrue =false;
                        quote_detail_obj.PIWId ='';
                        quote_detail_obj.format='';
                        quote_detail_obj.Approved_by ='';
                        quote_detail_obj.Commentstr ='';
                    }
                    
                }else{
                    quote_detail_obj.status = 'Approval Not Required';
                    quote_detail_obj.editabletrue =false;
                    quote_detail_obj.PIWId ='';   
                }             
                quote_detail_obj.unitOfferPrice =qoute_calc.Unit_Offer_Price__c;
                quote_detail_obj.unitPriceManual =qoute_calc.Unit_Value_Manual__c;
                quote_detail_obj.name =qoute_calc.Name;
                
                listMAWs.add(quote_detail_obj);
            }    
        }
        /*      
for(Quote_calculation__c qot: Quote_calc_list){
if(!Quote_calc_Map_Approval.containskey(qot.Id)){
MassApprovalWrapper objMAW = new MassApprovalWrapper();

objMAW.PIWId = '';
objMAW.status = 'Approval Not Required';
objMAW.objectRecordId = qot.id;
objMAW.name = qot.Name;
objMAW.objType = 'Quote_Calculation__c';
objMAW.unitOfferPrice =Qot.Unit_Offer_Price__c;
objMAW.unitPriceManual =Qot.Unit_Value_Manual__c;
objMAW.Select_for_Approval = false;
listMAWs.add( objMAW );
}
}
*/
        
        return listMAWs;
        
    }
    
    @AuraEnabled
    public static String massApproveRecords( String selectedRows, String cmntdraft ,Id oppID ,string comment_for_all ) {
        
        System.debug( 'Selected Rows ' + selectedRows );
        String message = 'success';
        System.debug( 'comment_for_all ' + comment_for_all);
        System.debug( 'oppID ' + oppID);
        string all_comments;
        if(comment_for_all != null && comment_for_all != ''){
            all_comments = comment_for_all.replace('"','');   
        }
        
        
        System.debug( 'cmntdraft ' + cmntdraft);
        System.debug( 'all_comments ' + all_comments);
        Set < Id > recordIdsToApprove = new Set < Id >();
        List < StrCommentWrapper > listComment =New List < StrCommentWrapper >();
        List < StrCommentWrapper > list_Comment_for_all =New List < StrCommentWrapper >();
        if(cmntdraft!=null){
            listComment = ( List < StrCommentWrapper > )JSON.deserialize( cmntdraft, List < StrCommentWrapper >.class );
        }
        system.debug('listComment '+listComment);
        Map <Id,String> map_comment =New Map <Id,String>();
        Map <string,StrCommentWrapper> map_all_comments =New Map <string,StrCommentWrapper>();
        for ( StrCommentWrapper objMAW : listComment ) {
            system.debug('map_comment '+map_comment);
            map_comment.put(objMAW.PIWId,objMAW.Commentstr);
        }
        
        system.debug('map_comment '+map_comment);
        
        List < MassApprovalWrapper > listMAWs = ( List < MassApprovalWrapper > )JSON.deserialize( selectedRows, List < MassApprovalWrapper >.class );
        List < Approval.ProcessWorkitemRequest > approvalRequests = new List < Approval.ProcessWorkitemRequest >();
        
        for ( MassApprovalWrapper objMAW : listMAWs ) {
            system.debug('objMAW '+objMAW);
            //recordIdsToApprove.add( objMAW.PIWId );
            Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
            
            if(map_comment.containskey(objMAW.PIWId)){
                req.setComments( map_comment.get(objMAW.PIWId) );   
            } 
            
            req.setAction( 'Approve' );
            req.setWorkitemId( objMAW.PIWId );
            approvalRequests.add( req );
            
        }               
        
        try {
            
            Approval.process( approvalRequests );
            send_consolidated_email(oppID);
            
        } catch ( Exception e ) {
            
            message = 'error';
            System.debug( 'Error e is ' + e );
            System.debug( 'Error is ' + e.getMessage() );
            
        }
        
        return message;
        
    }
    @AuraEnabled
    public static String massRejectRecords( String selectedRows, String cmntdraft ,Id oppID , string comment_for_all) {
        
        System.debug( 'Selected Rows ' + selectedRows );
        String message = 'success';
        string all_comments;
        if(comment_for_all != null){
            all_comments = comment_for_all.replace('"','');  
        }else{
            all_comments = ''; 
        }
        
        Set < Id > recordIdsToApprove = new Set < Id >();
        List < StrCommentWrapper > listComment =New List < StrCommentWrapper >();
        if(cmntdraft!=null){
            listComment = ( List < StrCommentWrapper > )JSON.deserialize( cmntdraft, List < StrCommentWrapper >.class );
        }
        Map <Id,String> map_comment =New Map <Id,String>();
        for ( StrCommentWrapper objMAW : listComment ) {
            map_comment.put(objMAW.PIWId,objMAW.Commentstr);
        }
        List < MassApprovalWrapper > listMAWs = ( List < MassApprovalWrapper > )JSON.deserialize( selectedRows, List < MassApprovalWrapper >.class );
        List < Approval.ProcessWorkitemRequest > approvalRequests = new List < Approval.ProcessWorkitemRequest >();
        
        for ( MassApprovalWrapper objMAW : listMAWs ) {
            System.debug( 'objMAW ' + objMAW ); 
            //recordIdsToApprove.add( objMAW.PIWId );
            Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
            if(map_comment.containskey(objMAW.PIWId)){
                req.setComments( map_comment.get(objMAW.PIWId) );   
            }
            req.setAction( 'Reject' );
            req.setWorkitemId( objMAW.PIWId );
            approvalRequests.add( req );
            
        }               
        
        try {
            
            Approval.process( approvalRequests );
            send_consolidated_email(oppID);
            
        } catch ( Exception e ) {
            
            message = 'error';
            System.debug( 'Error is ' + e.getMessage() );
            
        }
        
        return message;
        
    }
    @AuraEnabled
    public static String rejectSelectedRecord( String selectedRows, String cmntdraft, String Allrecord,Id oppID ,string comment_for_all ) {
        
        System.debug( 'Selected Rows ' + selectedRows );
        String message = 'success';
        string all_comments = comment_for_all.replace('"','');
        Set < Id > recordIdsToApprove = new Set < Id >();
        List < StrCommentWrapper > listComment =New List < StrCommentWrapper >();
        if(cmntdraft!=null){
            listComment = ( List < StrCommentWrapper > )JSON.deserialize( cmntdraft, List < StrCommentWrapper >.class );
        }
        Map <Id,String> map_comment =New Map <Id,String>();
        for ( StrCommentWrapper objMAW : listComment ) {
            map_comment.put(objMAW.PIWId,objMAW.Commentstr);
        }
        List < MassApprovalWrapper > listMAWs = ( List < MassApprovalWrapper > )JSON.deserialize( selectedRows, List < MassApprovalWrapper >.class );
        List < Approval.ProcessWorkitemRequest > approvalRequests = new List < Approval.ProcessWorkitemRequest >();
        List < MassApprovalWrapper > listAllrecordsMAWs = ( List < MassApprovalWrapper > )JSON.deserialize( Allrecord, List < MassApprovalWrapper >.class );
        List < MassApprovalWrapper > listof_approval_records = New List < MassApprovalWrapper >();
        Map<String,MassApprovalWrapper >Map_MAssApproval =New Map<String,MassApprovalWrapper >();
        for(MassApprovalWrapper objrecMAW : listMAWs){
            Map_MAssApproval.put(objrecMAW.PIWId,objrecMAW);
        }
        for(MassApprovalWrapper objrecMAW : listAllrecordsMAWs){
            if(!Map_MAssApproval.containskey(objrecMAW.PIWId)){
                system.debug(objrecMAW);
                listof_approval_records.add(objrecMAW);
            }
        }
        for ( MassApprovalWrapper objMAW : listMAWs ) {            
            //recordIdsToApprove.add( objMAW.PIWId );
            Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
            if(map_comment.containskey(objMAW.PIWId)){
                req.setComments( map_comment.get(objMAW.PIWId) );   
            }else{
                req.setComments(all_comments); 
            }
            req.setAction( 'Reject' );
            req.setWorkitemId( objMAW.PIWId );
            approvalRequests.add( req );
            
        }  
        for ( MassApprovalWrapper objMAW : listof_approval_records ) {            
            //recordIdsToApprove.add( objMAW.PIWId );
            Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
            req.setComments( map_comment.get(objMAW.PIWId) );
            req.setAction( 'Approve' );
            req.setWorkitemId( objMAW.PIWId );
            approvalRequests.add( req );
            
        }      
        
        try {
            System.debug('approvalRequests'+approvalRequests);
            Approval.process( approvalRequests );
            send_consolidated_email(oppID);
            
        } catch ( Exception e ) {
            
            message = 'error';
            System.debug( 'Error is ' + e.getMessage() );
            
        }
        
        return message;
        
    }
    public class StrCommentWrapper {
        
        @AuraEnabled
        public String PIWId;
        @AuraEnabled
        public String Commentstr;
        @AuraEnabled
        public String All_comments;
    }
    
    public class MassApprovalWrapper {
        
        @AuraEnabled
        public String PIWId;
        @AuraEnabled
        public String status;
        @AuraEnabled
        public String objectRecordId;
        @AuraEnabled
        public String partnumber;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public String objType;
        @AuraEnabled
        public Decimal unitOfferPrice;
        @AuraEnabled
        public Decimal unitPriceManual;
        @AuraEnabled
        public String Commentstr; 
        @AuraEnabled
        public Boolean Select_for_Approval = true;
        @AuraEnabled
        public string format;
        @AuraEnabled
        public string Approved_by;
        @AuraEnabled
        public Boolean editabletrue =true;
        
    }
    @AuraEnabled
    public static void send_consolidated_email(string oppid) {
        map<id,string> quote_approved_map_comment= new map<id,string>();
        map<id,string> quote_rejected_map_comment= new map<id,string>();
        map<id,string> quote_approved_map_status= new map<id,string>();
        map<id,string> quote_rejected_map_status= new map<id,string>(); 
        set<Id> Set_pi =New Set<Id>();
        list<Quote_Calculation__c> quote_list = [Select id,Unit_Offer_Price__c,Name,Unit_Value_Manual__c
                                                 ,(Select Comments From ProcessSteps ORDER BY CreatedDate DESC limit 1)
                                                 ,(SELECT id,Status,LastActor.name FROM ProcessInstances ORDER BY CreatedDate DESC limit 1)
                                                 
                                                 from Quote_Calculation__c 
                                                 where Opportunity__c =:oppid];
        
        system.debug('quote_list '+quote_list);
        
        
        for(Quote_Calculation__c qot: quote_list){ 
            system.debug('qot.ProcessInstances[0] '+qot.ProcessInstances);
            system.debug('qot.ProcessSteps[0]. '+qot.ProcessSteps);
            if(!qot.ProcessInstances.isEmpty()){
                Set_pi.add(qot.ProcessInstances[0].id);
                //           if( qot.ProcessInstances[0].Status == 'Approved' || test.isRunningTest()){
                quote_approved_map_comment.put(qot.id,qot.ProcessSteps[0].Comments);
                quote_approved_map_status.put(qot.id,qot.ProcessInstances[0].Status);
                //           }if(qot.ProcessInstances[0].Status == 'Rejected' || test.isRunningTest()){
                quote_rejected_map_comment.put(qot.id,qot.ProcessSteps[0].Comments);
                quote_rejected_map_status.put(qot.id,qot.ProcessInstances[0].Status);
                //            }
            }
            
        }  
        system.debug('Set_pi '+Set_pi);
        Map<Id,ProcessInstance> Map_pis =new Map<Id,ProcessInstance>();
        list<ProcessInstance> list_PIS  =[SELECT id, Status, (SELECT id, 
                                                              ProcessInstance.TargetObjectId, 
                                                              Comments,stepstatus
                                                              FROM StepsAndWorkitems where Comments !=null  
                                                              ORDER BY CreatedDate DESC limit 1) 
                                          FROM ProcessInstance 
                                          where id in:Set_pi ORDER BY CreatedDate DESC ];
        for(ProcessInstance pis:list_PIS){
            Map_pis.put(pis.id,pis);
        }
        system.debug('Map_pis '+Map_pis);
        list<string> email_recipient_list = new list<string>();
      //  email_recipient_list.add(label.Quote_Calc_Approval);
        List<String> emails = Label.Quote_Calc_Approval.Split(',');
        for (String mailid: emails)
        {
            email_recipient_list.add(mailid);
        }
       // email_recipient_list.add('SandeepSingh@keenagile.com');
        integer row_ctr = 0;
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject('Quote Approved final Status Details');
        mail.setToAddresses(email_recipient_list);
        //       mailto:mail.setreplyto('support@availrecovery.com');        
        
        String htmlBody = '';
        
        //open table..
        htmlbody = 'Quote Details  <br /><br /> ';
        htmlBody += '<table border="1px" cellpadding="2px" cellspacing="1px" style="width: 100%;border-color: #d4d4d4;border-collapse: collapse;"><tbody style="color:#555555;font-size: 14px;">';
        htmlbody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><th style="text-align:left;" > Quote Name </th>';
        htmlbody += '<th style="text-align:right;"> Unit Offer Price </th>';
        htmlbody += '<th style="text-align:right;"> Offer Price Manual </th>';
        htmlbody += '<th style="text-align:left;"> Status </th>';
        htmlbody += '<th style="text-align:left;"> Comments </th>';
        htmlbody += '<th style="text-align:left;"> Approved / Rejected By</th>';
        
        for(quote_calculation__c qot:quote_list){
            String quote_name ='';
            String comments;
            String status;
            decimal unit_offer_price;
            decimal offer_price_manual;
            string approver_name;
            row_ctr++;
            
            quote_name = qot.name;
            unit_offer_price = qot.Unit_Offer_Price__c;
            offer_price_manual = qot.Unit_Value_Manual__c;
            
            /*     if(quote_approved_map_status.containskey(qot.id)){
status = quote_approved_map_status.get(qot.id);   
}if(quote_rejected_map_status.containskey(qot.id)){
status = quote_rejected_map_status.get(qot.id);
}if(quote_approved_map_comment.containskey(qot.id)){
comments = quote_approved_map_comment.get(qot.id);   
}if(quote_rejected_map_comment.containskey(qot.id)){
comments = quote_approved_map_comment.get(qot.id);
}    */
            if(!qot.ProcessInstances.isEmpty()){
                approver_name = qot.ProcessInstances[0].LastActor.name;
                system.debug('qot.ProcessInstances[0].id '+qot.ProcessInstances[0].id);
                if(Map_pis.containskey(qot.ProcessInstances[0].id)){
                    system.debug('qot.ProcessInstances[0].id '+Map_pis.get(qot.ProcessInstances[0].id).Status);
                    status = Map_pis.get(qot.ProcessInstances[0].id).Status;
                    if(qot.ProcessInstances[0].Status==Map_pis.get(qot.ProcessInstances[0].id).StepsAndWorkitems[0].stepstatus){
                        comments = Map_pis.get(qot.ProcessInstances[0].id).StepsAndWorkitems[0].Comments!= null ? Map_pis.get(qot.ProcessInstances[0].id).StepsAndWorkitems[0].Comments:'';
                    }else{
                        comments='';
                    }
                    //  system.debug('qot.ProcessInstances[0].id '+Map_pis.get(qot.ProcessInstances[0].id).StepsAndWorkitems[0].Comments);
                }
            }
            system.debug('410');
            
            IF(math.mod(row_ctr, 2) == 0){
                htmlBody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style=""> &nbsp;' + quote_name + '&nbsp; </td> <td style="text-align:right;"> &nbsp;' + unit_offer_price + '&nbsp; </td> <td style="text-align:right;"> &nbsp;' + offer_price_manual + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + status + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + comments + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + approver_name + '&nbsp; </td> </tr>'; 
                
                
            }else{
                
                htmlBody += '<tr style="line-height:25px;text-align:left;"><td style=""> &nbsp;' + quote_name + '&nbsp; </td> <td style="text-align:right;"> &nbsp;' + unit_offer_price + '&nbsp; </td> <td style="text-align:right;"> &nbsp;' + offer_price_manual + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + status + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + comments + '&nbsp; </td><td style=" text-align:left;"> &nbsp;' + approver_name + '&nbsp; </td></tr>';
                
            }
            
        }
        
        //close table...
        
        htmlBody += '</tbody></table>';
        
        htmlBody += 'For Final Status please Click on the link'+label.Lot_received_alert+'lightning/action/quick/Opportunity.Custom_Offer?objectApiName&context=RECORD_DETAIL&recordId='+oppid+'&backgroundContext=%2Flightning%2Fr%2FOpportunity%2F'+oppid+'%2Fview';
        htmlBody +='>   Here </a>';
        mail.setHtmlBody(htmlBody);
        maillist.add(mail);
        System.debug('maillist'+maillist);
        System.debug('maillist size'+maillist.size());
        System.debug('mail '+mail);
        if(maillist.size() > 0){
            messaging.sendEmail(maillist);
        }
        
    }
}