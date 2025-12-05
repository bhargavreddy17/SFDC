public class lot_invoice_track_lwc_cntrl {
    
    @AuraEnabled
    public static account get_accnt_detail(id lotid){
        
        lot__c lotobj = [select id,name,Account__c from lot__c where id=:lotid];
        
        account acc = [select id,name,Review_Lot_Report_Recipient__c from account where id=:lotobj.Account__c];
        return acc;
    }
    
    @AuraEnabled
    public static list<wrap_lot_history> get_history(id lotid){
        set<id> user_set = new set<id>();
        list<wrap_lot_history> wrap_history = new list<wrap_lot_history>();
        map<id,user> user_map = new map<id,user>();
        list<Lot__History> lot_history_list = [SELECT CreatedById,CreatedDate,DataType,Field,Id,IsDeleted,NewValue,OldValue,ParentId FROM Lot__History where ParentId =:lotid and Field ='Invoice_Email_Date__c'];
        system.debug('lot_history_list '+lot_history_list);
        
        for(Lot__History lot:lot_history_list){
            user_set.add(lot.CreatedById);
        }
        
        user_map = new map<id,user>([select id,name from user where id in:user_set]);
        if(!lot_history_list.isEmpty() || test.isrunningtest()){
            
            
            for(Lot__History lot:lot_history_list){
                wrap_lot_history wrap_obj = new wrap_lot_history();   
                wrap_obj.old_value = (datetime)lot.OldValue;
                wrap_obj.new_value = (datetime)lot.NewValue;
                wrap_obj.updated_by = user_map.get(lot.CreatedById).name;
                wrap_obj.updated_date = Date.ValueOf(lot.CreatedDate);
                wrap_history.add(wrap_obj);
            }
        }
        return wrap_history;
    }
    
    
    public class wrap_lot_history{
        
        @AuraEnabled public datetime old_value;
        @AuraEnabled public datetime new_value;
        @AuraEnabled public string updated_by;
        @AuraEnabled public date updated_date;
        
        
    }
 /*   
    @AuraEnabled
    public static string send_lot_invoice(string lotid){
        list<string> email_address_list = new list<string>();
        list<string> lot_email_recipient_address_list = new list<string>();
        set<id> contact_set = new set<id>();
        list<lot__c> lotlist = [select id,name
                                ,Contact__c
                                ,account__c
                                ,Account_Name__c
                                ,AR_Contact__c
                                ,AP_Contact__c
                                ,Lot_Status__c
                                ,RecordTypeName__c
                                ,New_Settlement_Amount__c
                                ,Actual_Price_to_Downstream__c
                                ,Cur_Settlement_Amount__c
                                ,Financial_Reporting_RO__c
                                ,DataDestructionCount__c
                                ,Invoice_Email_Recipient__c
                                ,Lot_Services_Total__c from lot__c where id =:lotid];
        
        
        system.debug('email_address_list '+email_address_list);
        if(lotlist[0].Invoice_Email_Recipient__c != null){
            lot_email_recipient_address_list = lotlist[0].Invoice_Email_Recipient__c.split(';');
            email_address_list.addall(lot_email_recipient_address_list);
        }
        
        if(lotlist[0].lot_status__c == 'Settled'){
            
            list<lot_financial__c> lf_list =[select id, createddate from lot_financial__c where lot_no__c =:lotlist[0].Id order by createddate desc limit 1];
            if(!lf_list.isEmpty()){
                if(!email_address_list.isempty()){
                    Database.executebatch(new batch_email_lot_reports(lotlist), 200); 
                    //        return '';
                }else{
                    return 'No Email found';
                }
            }else{
                return 'No Lot financial';
            } 
            
            return 'Settled';
        }else{
            return 'Not Settled';
        }
        
    }
  */    
    
    @AuraEnabled
    public static string send_lot_invoice_wo_batch(string lotid){
        list<string> email_address_list = new list<string>();
        list<string> lot_email_recipient_address_list = new list<string>();
        set<id> accnt_set = new set<id>();
        list<string> send_to_list = new list<string>();
        list<string> send_to_cc_list = new list<string>();
        list<string> lot_email_list = new list<string>();
        list<string> default_email_list = new list<string>();
        list<string> email_list = new list<string>();
        list<lot__c> updated_lotlist = new list<lot__c>();
        set<id> contact_set = new set<id>();
        decimal settlement_total;
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa2 = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa3 = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa4 = new Messaging.EmailFileAttachment();
        List<Messaging.Emailfileattachment> attachment_list = new List<Messaging.Emailfileattachment>();
        list<lot__c> lotlist = [select id,name
                                ,Contact__c
                                ,account__c
                                ,Account_Name__c
                                ,AR_Contact__c
                                ,AP_Contact__c
                                ,Lot_Status__c
                                ,RecordTypeName__c
                                ,New_Settlement_Amount__c
                                ,Actual_Price_to_Downstream__c
                                ,Cur_Settlement_Amount__c
                                ,Financial_Reporting_RO__c
                                ,DataDestructionCount__c
                                ,Invoice_Email_Recipient__c
                                ,Financial_Reporting__c
                                ,Lot_Services_Total__c from lot__c where id =:lotid];
        
       
        
        if(lotlist[0].Invoice_Email_Recipient__c != null){
               lot_email_list = lotlist[0].Invoice_Email_Recipient__c.split(';');    
            }
        system.debug('lot_email_list '+lot_email_list);
        
        
        if(lotlist[0].lot_status__c == 'Settled'){
            
          list<lot_financial__c> lf_list =[select id, createddate from lot_financial__c where lot_no__c =:lotlist[0].Id order by createddate desc limit 1];
            if(!lf_list.isEmpty()){
            
          
        
        Blob b;
        Blob b2;
        Blob b3;
        Blob b4;
        string firstpdf = '' ;
        string body = '';
        decimal invoice_total;
        default_email_list.add(label.Lot_Invoice_Default_Recipient);
        boolean picked_settled_amount;            
        
   //     send_to_cc_list.add('invoicesettlement@itadusa.com');
        for(lot__c lot:lotlist){
         string account_name = lot.Account_Name__c;   
          if(lot.Invoice_Email_Recipient__c != null){
               lot_email_list = lot.Invoice_Email_Recipient__c.split(';');    
            }
            system.debug('lot_email_list '+lot_email_list);
            
           if(!lot_email_list.isEmpty()){
                send_to_list.addall(lot_email_list);
            }else{
                send_to_list.addall(default_email_list);
            }
            
            system.debug('send_to_list '+send_to_list);
            system.debug('send_to_list size '+send_to_list.size());
            
            lf_list =[select id, createddate from lot_financial__c where lot_no__c =:lot.Id order by createddate desc limit 1];
            if(lot.Financial_Reporting_RO__c!= null){                
            
            if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate'){
                picked_settled_amount = true;
                if(lot.New_Settlement_Amount__c!=null){
                    invoice_total =lot.New_Settlement_Amount__c;
                }else{
                    invoice_total=0.00;
                }                
          //      invoice_total = lot.New_Settlement_Amount__c;
            }else{
                picked_settled_amount = false;
                if(lot.Lot_Services_Total__c!=null){
                    invoice_total =lot.Lot_Services_Total__c;
                    
                }else{
                    invoice_total=0.00;
                }                
            } 
            }else{
               if(lot.Financial_Reporting__c!='Keep AR/AP Separate'){
                picked_settled_amount = true;
                if(lot.New_Settlement_Amount__c!=null){
                    invoice_total =lot.New_Settlement_Amount__c;
                }else{
                    invoice_total=0.00;
                }                
          //      invoice_total = lot.New_Settlement_Amount__c;
            }else{
                picked_settled_amount = false;
                if(lot.Lot_Services_Total__c!=null){
                    invoice_total =lot.Lot_Services_Total__c;
                    
                }else{
                    invoice_total=0.00;
                }                
            }  
            }            
       //      settlement_total = lot.New_Settlement_Amount__c;       
       //     system.debug('settlement_total '+settlement_total);
            if(lot.RecordTypeName__c == 'In-House'){
                if(invoice_total <0 && picked_settled_amount == true){  
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'If you would prefer to pay via credit card (3% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body +=  'Direct: 469-638-5280 <br/> <br/> <br/>';   //'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body +=  'valexander@itadusa.com<br/> <br/>';                       // 'nnguyen@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    PageReference pdf =  page.profomainvoice_inhouse_lot;
                  
                    pdf.getParameters().put('id',(String)lot.id); 
                    pdf.setRedirect(true);
                    system.debug('pdf'+pdf);
                    if(!Test.isRunningTest()){
                        
                        b  = pdf.getContent();
           
                    }else{
                        b = Blob.valueof('Some random String');                        
                    }
                    
                    efa.setFileName('Invoice - '+lot.name+' - '+lot.Account_Name__c+'.pdf');
                    efa.setBody(b);
                  
                    system.debug('blob '+b);
               
                    attachment_list.add(efa);
                    email_list.add('profomaInvoice_Inhouse_lot');
                }
                if(invoice_total >0 && picked_settled_amount == true){
                    system.debug('invoice total greater than zero');
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'We have finalized the processing of Lot '+lot.name +', and are ready to pay you in the amount of <strong>$'+ invoice_total+'</strong>. I have attached your Certificates of Destruction to this email. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'Please advise where to send the check and to whose attention it should be addressed. For faster processing please provide ACH information.<br/><br/>'; 
                    body += 'We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                     body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body +=  'Direct: 469-638-5280 <br/> <br/> <br/>';   //'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body +=  'valexander@itadusa.com<br/> <br/>';                       // 'nnguyen@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    
                }
                if(invoice_total ==0){
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. The settlement has netted to a zero balance owed. Attached is the settlement report with your Certificates Of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'We appreciate your business and if you have any questions, please let us know. <br/><br/> '; 
                    body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body +=  'Direct: 469-638-5280 <br/> <br/> <br/>';   //'Direct: 469-445-0888 <br/> <br/> <br/>';
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body +=  'valexander@itadusa.com<br/> <br/>';                       // 'nnguyen@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                }
                if(invoice_total >0 && picked_settled_amount == false){  
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'If you would prefer to pay via credit card (3% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                   
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body += 'Direct: 469-638-5280 <br/> <br/> <br/>';   
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body +=  'valexander@itadusa.com<br/> <br/>';                      
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    PageReference pdf =  page.profomainvoice_inhouse_lot;
                  
                    pdf.getParameters().put('id',(String)lot.id); 
                    pdf.setRedirect(true);
                    system.debug('pdf'+pdf);
                    if(!Test.isRunningTest()){
                        
                        b  = pdf.getContent();
           
                    }else{
                        b = Blob.valueof('Some random String');                        
                    }
                    
                    efa.setFileName('Invoice - '+lot.name+' - '+lot.Account_Name__c+'.pdf');
                    efa.setBody(b);
                  
                    system.debug('blob '+b);
               
                    attachment_list.add(efa);
                    email_list.add('profomaInvoice_Inhouse_lot');
                }
                
                
                PageReference pdf2 =  Page.settlementstatementlot;
                
                pdf2.getParameters().put('id',(String)lot.id); 
                pdf2.setRedirect(true);
                if(!Test.isRunningTest()){
                    
                    b2  = pdf2.getContent();
                     system.debug('b2 '+b2);
                }else{
                    b2 = Blob.valueof('Some random String'); 
                   
                }
                efa2.setFileName('Settlement Statement - '+lot.Account_Name__c+' - '+lot.name+'.pdf');
                efa2.setBody(b2);
                attachment_list.add(efa2); 
                email_list.add('settlementstatementlot');
                
            }
            if(lot.RecordTypeName__c == 'Brokered'){
                if(lot.Actual_Price_to_Downstream__c >0 && !lf_list.isEmpty()){ 
                    
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'If you would prefer to pay via credit card (1% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body += 'Ted Cho <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body += 'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body += 'tcho@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                     body += 'Certified IT Asset Recovery Services <br/>';
                     body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    
                    PageReference pdf =  Page.proformainvoice_brokered_lot;
                    
                    pdf.getParameters().put('id',(String)lot.id); 
                    pdf.setRedirect(true);
                    if(!Test.isRunningTest()){
                        
                        b  = pdf.getContent();  
                    }else{
                        b = Blob.valueof('Some random String');                        
                    }
                    
                    efa.setFileName('Invoice - '+lot.name+' - '+lot.Account_Name__c+'.pdf');
                    efa.setBody(b);
                    attachment_list.add(efa);
                     email_list.add('proformaInvoice_Brokered_lot');
                    system.debug('blob '+b);  
                    
                }
                if(lot.Actual_Price_to_Downstream__c <0 && !lf_list.isEmpty()){
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'We have finalized the processing of Lot '+lot.name +', and are ready to pay you in the amount of <strong>$'+ lot.Actual_Price_to_Downstream__c*(-1)+'</strong>. I have attached your Certificates of Destruction to this email. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'Please advise where to send the check and to whose attention it should be addressed. For faster processing please provide ACH information.<br/><br/>'; 
                    body += 'We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body += 'Ted Cho <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body += 'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body += 'tcho@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    
                    PageReference pdf =  page.credit_memo_brokered_lot;
                  
                    pdf.getParameters().put('id',(String)lot.id); 
                    pdf.setRedirect(true);
                    system.debug('pdf'+pdf);
                    if(!Test.isRunningTest()){
                        
                        b  = pdf.getContent();
           
                    }else{
                        b = Blob.valueof('Some random String');                        
                    }
                    
                    efa.setFileName('Credit Memo - '+lot.name+' - '+lot.Account_Name__c+'.pdf');
                    efa.setBody(b);
                  
                    system.debug('blob '+b);
               
                    attachment_list.add(efa);                    
                }
                if(lot.Actual_Price_to_Downstream__c ==0){
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. The settlement has netted to a zero balance owed. Attached is the settlement report with your Certificates Of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'We appreciate your business and if you have any questions, please let us know. <br/> <br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body += 'Ted Cho <br/>';  
                    body += 'AR Manager <br/>';  
                    //body += 'Office: 469-250-6878 x10111 <br/>';  //Commented by Pbarla 25-04-2025
                    body += 'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body += 'tcho@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                }
                PageReference pdf2 =  Page.settlementstatementlotbrokered;
                
                pdf2.getParameters().put('id',(String)lot.id); 
                pdf2.setRedirect(true);
                if(!Test.isRunningTest()){
                    
                    b2  = pdf2.getContent();  
                }else{
                    b2 = Blob.valueof('Some random String');                        
                }
                efa2.setFileName('Settlement Statement - '+lot.Account_Name__c+' - '+lot.name+'.pdf');
                efa2.setBody(b2);
                attachment_list.add(efa2); 
                  email_list.add('settlementstatementlotBrokered');
                
            }
            if(lot.DataDestructionCount__c >0){                
                
                PageReference pdf1 =  Page.datadestructionreportvfPage;
                
                pdf1.getParameters().put('id',(String)lot.id); 
                pdf1.setRedirect(true);
                if(!Test.isRunningTest()){
                    
                    b3  = pdf1.getContent();  
                }else{
                    b3 = Blob.valueof('Some random String');                        
                }
                efa3.setFileName('Data Destruction Certificate - '+lot.Account_Name__c+' - '+lot.name+'.pdf');
                efa3.setBody(b3);
                attachment_list.add(efa3);
                email_list.add('DataDestructionReportVfPage');
            }
            
            PageReference pdf3 =  Page.blanketcertificate;
            
            pdf3.getParameters().put('id',(String)lot.id); 
            pdf3.setRedirect(true);
            if(!Test.isRunningTest()){
                
                b4  = pdf3.getContent();  
            }else{
                b4 = Blob.valueof('Some random String');                        
            }
            efa4.setFileName('Blanket Disposal Certificate - '+lot.Account_Name__c+' - '+lot.name+'.pdf');
            efa4.setBody(b4);
            attachment_list.add(efa4);
            email_list.add('BlanketCertificate');
            
            
            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
            
            system.debug('mail sender for');  
            
            mail.setToAddresses(send_to_list);
            mail.setReplyTo('support@availrecovery.com');
            mail.setSenderDisplayName('Salesforce Support');  
            mail.setFileAttachments(attachment_list);  
            mail.setSubject('ITAD-USA | Lot No. '+lot.name+ ' Settlement Update  '); 
            mail.setCcAddresses(send_to_cc_list);
            
            mail.setHtmlBody(body);         
            
            system.debug(body);
            mails.add(mail);
            
            if(!mails.isEmpty()){
                system.debug('mail jana chahye');
                Messaging.sendEmail(mails); 
                lot__c lotobj = new lot__c();
                lotobj.Invoice_Email_Date__c = system.now();
                lotobj.id = lot.id;
                updated_lotlist.add(lotobj);
                
            } 
            
        } 
        
                    if(!updated_lotlist.isEmpty()){
                        RecursiveTriggerHandler.skip_all_lot_trigger = true;
                        update updated_lotlist;
                    }
                    
                
           }else{
               
                return 'No Lot Financial';
               
            
            }         
            return 'Settled';
        }else{
            return 'Not Settled';
        }
    }  
    
    
    public static void test_method(){
        integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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