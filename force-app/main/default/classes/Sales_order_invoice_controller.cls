public class Sales_order_invoice_controller {
   // public Double Balance_due{get; set;}
    public Sales_order_invoice_controller(ApexPages.StandardController controller) {
        string salesorder_id = controller.getId();
        system.debug('Opportunity_id --'+salesorder_id);
        
        Sales_Order__c sales_order_obj = [select id,Name,Contact_Lookup__c,TotalSoldValue__c,Misc_Charges__c,Account__c,Account__r.name from Sales_Order__c where id=:salesorder_id];
        
      //  Balance_due =sales_order_obj.TotalSoldValue__c -sales_order_obj.Misc_Charges__c;
        String FileName = 'Invoice - '+ sales_order_obj.Name  + ' - ' + sales_order_obj.Account__r.name   +'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
    }
    
}