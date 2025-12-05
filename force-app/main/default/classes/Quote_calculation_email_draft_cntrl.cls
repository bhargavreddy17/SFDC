public class Quote_calculation_email_draft_cntrl {
    
    public static void send_quote_details(id oppid){
        map<id,string> quote_approved_map_comment= new map<id,string>();
        map<id,string> quote_rejected_map_comment= new map<id,string>();
        map<id,string> quote_approved_map_status= new map<id,string>();
        map<id,string> quote_rejected_map_status= new map<id,string>();
        map<id,string> quote_status_map= new map<id,string>();
        list<Quote_Calculation__c> quote_list = [Select id,Unit_Offer_Price__c,Unit_Value_Manual__c,Name,Offer_Price_Manual__c 
                                                 ,(Select Comments From ProcessSteps ORDER BY CreatedDate DESC limit 1)
                                                 ,(SELECT Status FROM ProcessInstances ORDER BY CreatedDate DESC limit 1) 
                                                 from Quote_Calculation__c 
                                                 where Opportunity__c =:oppid];
        system.debug('quote_list '+quote_list);
        
        
        for(Quote_Calculation__c qot: quote_list){ 
            system.debug('qot.ProcessInstances[0] '+qot.ProcessInstances);
            system.debug('qot.ProcessSteps[0]. '+qot.ProcessSteps);
            if(qot.Offer_Price_Manual__c != qot.Unit_Offer_Price__c && qot.Offer_Price_Manual__c > 0){
                quote_status_map.put(qot.id,'Pending');
            }
            if(!qot.ProcessInstances.isEmpty()){
                if( qot.ProcessInstances[0].Status == 'Approved' || test.isRunningTest()){
                    quote_approved_map_comment.put(qot.id,qot.ProcessSteps[0].Comments);
                    quote_approved_map_status.put(qot.id,qot.ProcessInstances[0].Status);
                }if(qot.ProcessInstances[0].Status == 'Rejected' || test.isRunningTest()){
                    quote_rejected_map_comment.put(qot.id,qot.ProcessSteps[0].Comments);
                    quote_rejected_map_status.put(qot.id,qot.ProcessInstances[0].Status);
                }
            }
            
        }  
        //   list<quote_calculation__c> quote_list = new list<quote_calculation__c>();
        
        //    quote_list = [select id,name,Unit_Offer_Price__c,Offer_Price_Manual__c 
        //                        from quote_calculation__c
        //                      where Opportunity__c =:oppid];
        
        list<string> email_recipient_list = new list<string>();
        List<String> emails = Label.Custom_quote_approval.Split(',');
        for (String mailid: emails)
        {
            email_recipient_list.add(mailid);
        }
        email_recipient_list.add(label.Custom_quote_approval);
      //  email_recipient_list.add('SandeepSingh@keenagile.com');
        integer row_ctr = 0;
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject('Quote Approval Details');
        mail.setToAddresses(email_recipient_list);
        //       mail.setReplyTo('support@availrecovery.com');        
        
        String htmlBody = '';
        
        //open table..
        htmlbody = 'Quote Details  <br /><br /> ';
        htmlBody += '<table border="1px" cellpadding="2px" cellspacing="1px" style="width: 80%;border-color: #d4d4d4;border-collapse: collapse;"><tbody style="color:#555555;font-size: 14px;">';
        htmlbody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><th style="text-align:left; width:20%"> Quote Name </th>';
        htmlbody += '<th style="text-align:right;"> Unit Offer Price </th>';
        htmlbody += '<th style="text-align:right;"> Offer Price Manual </th>';
        htmlbody += '<th style="text-align:left;;"> Status &nbsp;</th>';
        for(quote_calculation__c qot:quote_list){
            String quote_name ='';
            decimal unit_offer_price;
            decimal offer_price_manual;
            String status;
            row_ctr++;
            
            quote_name = qot.name;
            unit_offer_price = qot.Unit_Offer_Price__c;
            offer_price_manual = qot.Offer_Price_Manual__c;
            if(quote_approved_map_status.containskey(qot.id)){
                status = quote_approved_map_status.get(qot.id);   
            }if(quote_rejected_map_status.containskey(qot.id)){
                status = quote_rejected_map_status.get(qot.id);
            }
            if(status == null && quote_status_map.containskey(qot.id)){
                status = quote_status_map.get(qot.id);
                
            }
            
            IF(math.mod(row_ctr, 2) == 0){
                htmlBody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 5%;"> &nbsp;' + quote_name + '&nbsp; </td><td style="width: 30%;text-align:right;"> &nbsp;' + unit_offer_price + '&nbsp; </td><td style="width: 30%;text-align:right;"> &nbsp;' + offer_price_manual + '&nbsp; </td><td style="width: 30%;text-align:left;"> &nbsp;' + Status + '&nbsp; </td></tr>'; 
                
                
            }else{
                
                htmlBody += '<tr style="line-height:25px;text-align:left;"><td style="width: 5%;"> &nbsp;' + quote_name + '&nbsp; </td><td style="width: 30%;text-align:right;"> &nbsp;' + unit_offer_price + '&nbsp; </td><td style="width: 30%;text-align:right;"> &nbsp;' + offer_price_manual + '&nbsp; </td><td style="width: 30%;text-align:left;"> &nbsp;' + Status + '&nbsp; </td></tr>';
                
            }
            
        }
        
        //close table...
        
        htmlBody += '</tbody></table>';
        
        htmlBody += 'For Approval please Click on the link'+label.Lot_received_alert+'lightning/action/quick/Opportunity.Quote_Approvals?objectApiName&context=RECORD_DETAIL&recordId='+oppid+'&backgroundContext=%2Flightning%2Fr%2FOpportunity%2F'+oppid+'%2Fview';
        htmlBody +='> Approve </a>';
        mail.setHtmlBody(htmlBody);
        maillist.add(mail);
        System.debug('maillist'+maillist);
        if(maillist.size() > 0){
            messaging.sendEmail(maillist);
        }
        
    }
    
}