public class ProformaInvoice_Brokered_Lot_cntrl {
     public date date_lf{get; set;}
	public ProformaInvoice_Brokered_Lot_cntrl(ApexPages.StandardController controller) {
       	Id lotId = controller.getId();
        lot__c lot = [Select id, Name,Ship_To__r.Name,Account_Name__c From Lot__c WHERE ID = :lotid ];
        lot_financial__c lf =[select id, createddate from lot_financial__c where lot_no__c =:lotId order by createddate desc limit 1];
        if(lf.id !=null){
        date_lf =lf.createddate.date();
        }else{
           date_lf =date.today(); 
        }
         String FileName = 'Invoice - Lot '+ lot.Name  + ' - ' + lot.Account_Name__c   +'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
    }
}