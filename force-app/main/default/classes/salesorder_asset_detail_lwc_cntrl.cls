public class salesorder_asset_detail_lwc_cntrl {
    @AuraEnabled
    public static string asset_details(id sales_order_id){
        list<string> send_to = new list<string>();
        list<string> teladvance_inventory_list = new list<string>();
        string label_value;
        Sales_Order__c sales_order_obj = [select id,so_stage__c,Asset_Location__c from Sales_Order__c where id =:sales_order_id];
        if(sales_order_obj.so_stage__c == 'Packaging' || Test.isRunningTest()){ // Packaging; Ready for shipment
            
                list<asset__c> asset_list = [select id from asset__c where sales_order_number__c =:sales_order_id];
                if(asset_list.isEmpty()){
                    return 'Empty';
                }
            
            if(sales_order_obj.Asset_Location__c =='Teladvance Warehouse'){
               label_value = label.Teladvance_Inventory_Team;
               teladvance_inventory_list =  label_value.split(',');
                for(string str:teladvance_inventory_list){
                    send_to.add(str);  
                }
               
            }else{
    //           send_to.add('vishalshrotriya@keenagile.com');
                send_to.add('inventory_team@availrecovery.com'); 
            }
            
   //      
           
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            
            PageReference pdf =  Page.sales_order_asset_detail;
           
            pdf.getParameters().put('id',(String)sales_order_id); 
            pdf.setRedirect(true);
            Blob b;
            if(!Test.isRunningTest()){
                
                b  = pdf.getContent();  
            }else{
                b = Blob.valueof('Some random String');
                
            }
            
            
            Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
            efa.setFileName('sales_order_asset_detail.pdf');
            efa.setBody(b);
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setSubject('Sales Order Asset Details');
            mail.setToAddresses(send_to);
            mail.setReplyTo('support@availrecovery.com');
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});  
            
            String htmlBody = 'Sales Order Asset Detail';
            
            mail.setHtmlBody(htmlBody);
            maillist.add(mail);
            System.debug('maillist'+maillist);
            if(maillist.size() > 0){
                messaging.sendEmail(maillist);
            }  
            
            
        }
        return 'success';
    }
    
}