public class send_lot_invoice_lwc_cntrl {
    
    @AuraEnabled
    public static string send_lot_invoice(string lotid){
        list<string> email_address_list = new list<string>();
        list<string> lot_email_recipient_address_list = new list<string>();
        set<id> contact_set = new set<id>();
        list<lot__c> lotlist = [select id,name
                                ,Contact__c
                                ,account__c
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
        
        contact_set.add(lotlist[0].AR_Contact__c);
        contact_set.add(lotlist[0].AP_Contact__c);
        contact_set.add(lotlist[0].Contact__c);
        
        if(!contact_set.isempty()){
           list<contact> contact_list = [select id,name,email from contact where id in:contact_set];
            for(contact con:contact_list){
               email_address_list.add(con.email); 
            }
        }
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

}