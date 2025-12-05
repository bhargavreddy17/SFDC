public with sharing class lot_Settle_cntrl {
    @Auraenabled
    public static account get_lot_detail(string lotid){
        
        lot__c lotobj = [select id,name,Account__c from lot__c where id=:lotid];
        
        account acc = [select id,name,Review_Lot_Report_Recipient__c from account where id=:lotobj.Account__c];
        return acc;
    }
    
    @AuraEnabled
    public static string update_lot_recipient(string recipient_value,string lotid){
        lot__c lotobj = new lot__c();
        lotobj.id = lotid;
        lotobj.Invoice_Email_Recipient__c = recipient_value;
        update lotobj;
        return 'success';
            
    }
    
    @AuraEnabled
    public static boolean lotdetails(id lotId){
        boolean diff=false;
        list<asset__c> astlist = [select id,name,sold_price__c,FMV_for_Settlement__c,lot_no__r.Lot_Status__c 
                                  from asset__c 
                                  where lot_no__c =:lotId];
        system.debug('astlist '+astlist);
        for(asset__c ast:astlist){
            if(ast.Sold_Price__c != ast.FMV_for_Settlement__c){
                diff =true;
                return diff;
            }
        }
        return diff;
    }
      public class wrapper_details {        
        @AuraEnabled public boolean diff;        
        @AuraEnabled public boolean Stage;
    }

    @AuraEnabled
    public static List<lot__c> savedetails(id lotId, String lot_status, Boolean sendmail, Boolean setle){
        system.debug('lot_status '+lot_status);
        system.debug('setle '+setle);
        system.debug(lotId+' '+lot_status+' '+sendmail);
    list<lot__c> lot_update= New list<lot__c>();
    lot__c lot = new lot__c();
        lot.id=lotId;
        lot.Lot_Status__c=lot_status;
        lot.isSettled__c=setle;
        lot_update.add(lot);
        system.debug(lot_update);
        update lot_update;
        if(sendmail){
    list<lot__c> lot_mail= [select id,Name,Contact__r.name,Portal_lot_id__c,Contact__c,Sales_Rep__c,DataDestructionCount__c  from lot__c where id=:lotId];
    List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
      for (lot__c lot_obj : lot_mail) {
      system.debug('mail sender for');
          Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage();
          
          // Reference the attachment page and pass in the lot ID
           	PageReference pdf =  Page.SettlementStatementLot;
            pdf.getParameters().put('id',(String)lot_obj.id); 
            pdf.setRedirect(true);
          
        
             PageReference pdf1 =  Page.DataDestructionReportVfPage;
            pdf1.getParameters().put('id',(String)lot_obj.id); 
            pdf1.setRedirect(true); 
          
        	
          
         	PageReference pdf2 =  Page.BlanketCertificate;
            pdf2.getParameters().put('id',(String)lot_obj.id); 
            pdf2.setRedirect(true);
           
            Blob b;
            Blob b1;
            Blob b2;    
            // Take the PDF content
          if(!Test.isRunningTest()) { 
             b  = pdf.getContent();
             b1 = pdf1.getContent();
             b2 = pdf2.getContent();  
          } 
            
          // Create the email attachment
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName('SettlementStatementLot.pdf');
            efa.setBody(b);
          
            Messaging.EmailFileAttachment efa1 = new Messaging.EmailFileAttachment();
            efa1.setFileName('DataDestructionReportVfPage.pdf');
            efa1.setBody(b1);
          
            Messaging.EmailFileAttachment efa2 = new Messaging.EmailFileAttachment();
            efa2.setFileName('BlanketCertificate.pdf');
            efa2.setBody(b2);
          
          List<String> sendTo = new List<String>();      
          sendTo.add(lot_obj.Contact__c);
           List<String> cc = new List<String>();      
          cc.add(lot_obj.Sales_Rep__c);
           List<String> bcc = new List<String>();      
          bcc.add('emailalerts@availrecovery.com');
          
         // sendTo.add('keenagile@gmail.com');
          mail.setToAddresses(sendTo);
          mail.setCcAddresses(cc);
    //      mail.setBccAddresses(bcc);
          mail.setReplyTo('support@availrecovery.com');
          mail.setSenderDisplayName('Salesforce Support');
          if(!Test.isRunningTest()) { 
              if(lot_obj.DataDestructionCount__c>0){
                 mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa,efa1,efa2}); 
              }else{
                  mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa,efa2});
              }
              
               
          }
         
          
          mail.setSubject('Lot '+lot_obj.Name +' Has Been Settled ');
          String body = 'Hi '+lot_obj.Contact__r.name+',<br/>';
          body += 'Your lot '+ lot_obj.Name+' has been settled. See attached for the settlement statement, data destruction certificate, and recycling certificate.<br/>';
          body += 'Click below to access the lot details in our customer portal and export the list of assets from this lot. <br/>';
          body += ' <a href='+label.portal_lot_link+lot_obj.id+'>'+lot_obj.Name+'</a><br/>';
          body += 'Let us know if you have any questions. <br/>';
          body += 'Thank you for your business, <br/>';
          body += 'Avail Recovery <br/>';
          mail.setHtmlBody(body);
          mails.add(mail);
      }
    Messaging.sendEmail(mails);
    }
    system.debug(lot_update);
     Return lot_update;       
    }
}