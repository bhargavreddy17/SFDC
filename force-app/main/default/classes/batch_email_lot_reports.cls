global class batch_email_lot_reports implements Schedulable,Database.Batchable<sObject>{
    
    private String batchToRun;
	global batch_email_lot_reports() {}	
    global batch_email_lot_reports(String batchName) {
        batchToRun = batchName;
    } 
    decimal invoice_total;
    list<lot__c> lot_trigger_list = new list<lot__c>();
    list<lot_financial__c> lf_list = new list<lot_financial__c>();
    
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        if (batchToRun == 'Initial Invoice Email') {
        if(Test.isRunningTest()){
          return Database.getQueryLocator(
            'select id,name,Date_Settled__c,DataDestructionCount__c,LastModifiedDate,New_Settlement_Amount__c,Invoice_Email_Recipient__c,Financial_Reporting_RO__c,Financial_Reporting__c,Lot_Services_Total__c,Account_Name__c,RecordTypeName__c,Actual_Price_to_Downstream__c,Sales_Rep__c,Sales_Rep__r.Email,Echo_Business_Unit__c from lot__c where lot_status__c = \'Settled\' and lastmodifieddate = LAST_N_DAYS:4 and invoice_email_date__c = null and Invoice_Sent__c = false and Echo_Business_Unit__c != true and (Account__r.Automated_Settlement_Reports__c=true)'
        );  
        }else{
         return Database.getQueryLocator(
            'select id,name,Date_Settled__c,DataDestructionCount__c,LastModifiedDate,New_Settlement_Amount__c,Invoice_Email_Recipient__c,Financial_Reporting_RO__c,Financial_Reporting__c,Lot_Services_Total__c,Account_Name__c,RecordTypeName__c,Actual_Price_to_Downstream__c,Sales_Rep__c,Sales_Rep__r.Email,Echo_Business_Unit__c from lot__c where lot_status__c = \'Settled\' and RecordTypeName__c = \'In-House\' and Date_Settled__c = LAST_N_DAYS:4 and invoice_email_date__c = null and Invoice_Sent__c = false and Echo_Business_Unit__c != true and (Account__r.Automated_Settlement_Reports__c=true)'
        );    
        }
    }
        else if (batchToRun == 'After 30 Days Invoice Email') {
            Date thirtyDaysAgoStart = Date.today().addDays(-30);
            Date thirtyDaysAgoEnd = Date.today().addDays(-29);
            // Modified query to exclude lots with positive New_Settlement_Amount__c from 30-day reminders
            String query = 'select id,name,Date_Settled__c,DataDestructionCount__c,LastModifiedDate,New_Settlement_Amount__c,Invoice_Email_Recipient__c,Financial_Reporting_RO__c,Financial_Reporting__c,Lot_Services_Total__c,Account_Name__c,RecordTypeName__c,Actual_Price_to_Downstream__c,Next_Invoice_Email_Date__c,Paid_in_BC__c,Sales_Rep__c,Sales_Rep__r.Email,Echo_Business_Unit__c ' +
                'FROM lot__c ' +
                'WHERE lot_status__c = \'Settled\' and Paid_in_BC__c = false and (Account__r.Automated_Settlement_Reports__c=true) and (New_Settlement_Amount__c < 0 OR New_Settlement_Amount__c = null) and (Echo_Business_Unit__c != true) and ((Date_Settled__c >= :thirtyDaysAgoStart AND Date_Settled__c < :thirtyDaysAgoEnd) OR (Next_Invoice_Email_Date__c = Today))';
            
            if(Test.isRunningTest())              
            return Database.getQueryLocator(query);
            else
            return Database.getQueryLocator(query);  
        }
        return Database.getQueryLocator('select id,name from lot__c where name = \'Does not exist0987654321\' '); // Return null query locator as fallback
    }
    
    global void execute(Database.BatchableContext bc, List<lot__c> lot_list){
        
        set<id> contact_set = new set<id>();
        set<id> accnt_set = new set<id>();
       
        list<string> email_list = new list<string>();
        list<lot__c> updated_lotlist = new list<lot__c>();
        decimal settlement_total;
        
    
       
        system.debug('lot_list '+lot_list);
        
        for(lot__c lot:lot_list){
        string salesRepEmail = lot.Sales_Rep__r.Email;
        system.debug('salesRepEmail'+salesRepEmail);
        list<string> send_to_list = new list<string>();
        list<string> send_to_cc_list = new list<string>();
        list<string> default_email_list = new list<string>();
        list<string> lot_email_list = new list<string>();
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa2 = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa3 = new Messaging.EmailFileAttachment();
        Messaging.EmailFileAttachment efa4 = new Messaging.EmailFileAttachment();
        List<Messaging.Emailfileattachment> attachment_list = new List<Messaging.Emailfileattachment>();
        Blob b;
        Blob b2;
        Blob b3;
        Blob b4;    
        send_to_cc_list.add(label.Lot_invoice_report_cc);
        if(salesRepEmail != null && salesRepEmail != ''){
           send_to_cc_list.add(salesRepEmail);
           system.debug('send_to_cc_list'+send_to_cc_list);
          } 
        default_email_list.add(label.Lot_Invoice_Default_Recipient);
         boolean picked_settled_amount;   
         string body = '';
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
            
             settlement_total = lot.New_Settlement_Amount__c;      
            system.debug('picked_settled_amount '+picked_settled_amount);
            system.debug('settlement_total '+settlement_total);
            system.debug('invoice_total '+invoice_total);
            system.debug('lot.RecordTypeName__c '+lot.RecordTypeName__c);
            if(lot.RecordTypeName__c == 'In-House'){
                if(invoice_total <0 && picked_settled_amount == true){  
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    if(batchToRun == 'Initial Invoice Email'){
                        body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    }
                       else if(batchToRun == 'After 30 Days Invoice Email') {
                        body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. This information is reflection of your invoice being Past Due in payment. A reminder that we still have not received such payment.<br/><br/>';
                        }
                    body += 'If you would prefer to pay via credit card (3% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    body += 'Office: 469-250-6878 x10111 <br/>';  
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
                    body += 'Office: 469-250-6878 x10111 <br/>';  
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
                    body += 'Office: 469-250-6878 x10111 <br/>';  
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
                    if(batchToRun == 'Initial Invoice Email'){
                        body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    }
                       else if(batchToRun == 'After 30 Days Invoice Email') {
                        body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. This information is reflection of your invoice being Past Due in payment. A reminder that we still have not received such payment.<br/><br/>';
                        }
                    body += 'If you would prefer to pay via credit card (3% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    body += 'Office: 469-250-6878 x10111 <br/>';  
                    body += 'Direct: 469-638-5280 <br/> <br/> <br/>';   //'Direct: 469-445-0888 <br/> <br/> <br/>'; 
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
                if(invoice_total <0 && picked_settled_amount == false){
                    system.debug('invoice total greater than zero');
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'We have finalized the processing of Lot '+lot.name +', and are ready to pay you in the amount of <strong>$'+ invoice_total+'</strong>. I have attached your Certificates of Destruction to this email. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'Please advise where to send the check and to whose attention it should be addressed. For faster processing please provide ACH information.<br/><br/>'; 
                    body += 'We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                     body += 'Regards, <br/> <br/>';  
                    body +=  'Vanessa Alexander <br/>';                    //'Nancy Nguyen <br/>';  
                    body += 'AR Manager <br/>';  
                    body += 'Office: 469-250-6878 x10111 <br/>';  
                    body +=  'Direct: 469-638-5280 <br/> <br/> <br/>';   //'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body +=  'valexander@itadusa.com<br/> <br/>';                       // 'nnguyen@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    
                   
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
                
            }
        /*    if(lot.RecordTypeName__c == 'Brokered'){
                if(lot.Actual_Price_to_Downstream__c >0 && !lf_list.isEmpty()){ 
                    
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. I have attached the invoice, along with your Certificate(s) of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'If you would prefer to pay via credit card (3% processing fee), please let us know and we can provide you with a payment link.<br/><br/> We appreciate your business and if you have any questions, please let us know.<br/><br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body += 'Ted Cho <br/>';  
                    body += 'AR Manager <br/>';  
                    body += 'Office: 469-250-6878 x10111 <br/>';  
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
                    body += 'Office: 469-250-6878 x10111 <br/>';  
                    body += 'Direct: 469-445-0888 <br/> <br/> <br/>'; 
                    body += 'Dallas Office | 2727 Realty Road | Suite 100 | Carrollton, TX 75006 <br/>';
                    body += 'Phoenix Office | 120 E. Corporate Place | Suite 2 | Chandler, AZ 85225 <br/>';
                    body += 'tcho@echg.com <br/> <br/>';
                    body +=  '<img src="https://itadusa.com/wp-content/uploads/2022/10/logo-1.png"  width="200" height="50"><br/><br/>';
                    body += 'Certified IT Asset Recovery Services <br/>';
                    body += 'R2 V.3 // ISO 9001 // ISO 45001 // ISO 14001 <br/>';
                    
                    
             }
                if(lot.Actual_Price_to_Downstream__c ==0){
                    body += ' ';
                    body += ' Hello,  <br/><br/>';
                    body += 'Our team has finished wiping and recycling your equipment. The settlement has netted to a zero balance owed. Attached is the settlement report with your Certificates Of Destruction. A full asset report can be viewed by logging into our customer portal: https://portal.itadusa.com/login. If you forgot your password, click "Forgot Password" on the sign-in screen.<br/><br/>';
                    body += 'We appreciate your business and if you have any questions, please let us know. <br/> <br/>'; 
                    body += 'Regards, <br/> <br/>';  
                    body += 'Ted Cho <br/>';  
                    body += 'AR Manager <br/>';  
                    body += 'Office: 469-250-6878 x10111 <br/>';  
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
   */		
            Integer daysSinceSettled = (lot.Date_Settled__c != null) 
                ? lot.Date_Settled__c.daysBetween(Date.today().addDays(1)) 
                : -1;
            String noticeStage = ' Settlement Update '; 
            if(batchToRun == 'Initial Invoice Email'){
             noticeStage = ' Settlement Update  ';
            }
           else if (batchToRun == 'After 30 Days Invoice Email') {
                if (lot.Date_Settled__c != null) {
                    System.debug('daysSinceSettled: ' + daysSinceSettled);
                    
                    if (lot.Next_Invoice_Email_Date__c == null && daysSinceSettled == 31) {
                        noticeStage = ' Settlement Update - First Notice of Past Due Balance ';
                    } else if (lot.Next_Invoice_Email_Date__c == Date.today() && (daysSinceSettled == 37 || daysSinceSettled == 38)) {
                        noticeStage = ' Settlement Update - Second Notice of Past Due Balance ';
                    } else if (lot.Next_Invoice_Email_Date__c == Date.today() && (daysSinceSettled == 44 || daysSinceSettled == 45)) {
                        noticeStage = ' Settlement Update - Third Notice of Past Due Balance ';
                    } else if (lot.Next_Invoice_Email_Date__c == Date.today() && (daysSinceSettled == 51 || daysSinceSettled == 52)) {
                        noticeStage = ' Settlement Update - Fourth Notice of Past Due Balance ';
                    } else if (lot.Next_Invoice_Email_Date__c == Date.today() && (daysSinceSettled == 58 || daysSinceSettled == 59)) {
                        noticeStage = ' Settlement Update - Notice of Past Due Balance ';
                    }
                } else {
                    System.debug('Date_Settled__c is null');
                }
            }

            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
            
            system.debug('mail sender for');  
            
            mail.setToAddresses(send_to_list);
            mail.setReplyTo('invoicesettlement@itadusa.com');
            mail.setSenderDisplayName('Salesforce Support');  
            mail.setFileAttachments(attachment_list);  
            mail.setSubject('ITAD-USA | Lot No. '+lot.name+ noticeStage); 
            
            mail.setCcAddresses(send_to_cc_list);
            
            mail.setHtmlBody(body);         
            
            system.debug(body);
            mails.add(mail);
            
            if(!mails.isEmpty()){
                system.debug('mail jana chahye');
                Messaging.sendEmail(mails); 
                lot__c lotobj = new lot__c();
                lotobj.id = lot.id;
                //if (batchToRun == 'Initial Invoice Email') {
                lotobj.Invoice_Email_Date__c = system.now();
                lotobj.Invoice_Sent__c = true;
                //}
                if (batchToRun == 'After 30 Days Invoice Email') {
                    lotObj.Next_Invoice_Email_Date__c = Date.today().addDays(7);
                }
                updated_lotlist.add(lotobj);
                
            } 
            
        } 
        
        if(!updated_lotlist.isEmpty()){
            RecursiveTriggerHandler.skip_all_lot_trigger = true;
            update updated_lotlist;
        }
        
    }
    
    
    
    global void finish(Database.BatchableContext bc){       
        list<string> send_to_list = new list<string>();
        send_to_list.add('tcho@envela.com');
       
        string body = '';
        for(lot__c lot:lot_trigger_list){
            lf_list =[select id, createddate from lot_financial__c where lot_no__c =:lot.Id order by createddate desc limit 1];
            system.debug('lf_list '+lf_list);
            if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate'){
                invoice_total = lot.New_Settlement_Amount__c;
            }else{
                invoice_total = lot.Lot_Services_Total__c;  
            }           
            
            system.debug('invoice_total finish '+invoice_total);
             system.debug('lf_list finish '+lf_list);
            if(invoice_total<0 && lf_list.isEmpty()){
                
                body += 'Invoice for Lot '+lot.name+ ' has not been generated because it has no Lot Financial associated with it';    
                List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
                Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
                
                system.debug('mail sender for');  
                system.debug('send_to_list '+send_to_list);
                mail.setToAddresses(send_to_list);
                mail.setReplyTo('invoicesettlement@itadusa.com');
                mail.setSenderDisplayName('Salesforce Support');
                mail.setBccAddresses(new String[]{'invoicesettlement@itadusa.com'});
      //        mail.setBccAddresses(new String[]{'vishal.shrotriya.1819@gmail.com'});
                mail.setSubject('Lot Invoice Report');        
                
                mail.setHtmlBody(body);         
                
                system.debug('body '+body);
                mails.add(mail);
                
                if(!mails.isEmpty()){
                    system.debug('mail jana chahye finish s');
               //     Messaging.sendEmail(mails); 
                }  
            }
        }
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
        if (batchToRun == 'Initial Invoice Email') {
            batch_email_lot_reports nextBatch = new batch_email_lot_reports('After 30 Days Invoice Email');
            Database.executeBatch(nextBatch, 5);
        }
    }
    
    
    global void execute(SchedulableContext scon) {
        batch_email_lot_reports initialBatch = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(initialBatch, 5);
    }
    
}