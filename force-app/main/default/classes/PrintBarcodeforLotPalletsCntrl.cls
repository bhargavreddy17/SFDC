public class PrintBarcodeforLotPalletsCntrl {
 public List<Lot_Package__c> lotpackages{get;set;}
     public String currentRecordId {get;set;}
    public PrintBarcodeforLotPalletsCntrl(ApexPages.StandardController controller){
         currentRecordId  = ApexPages.CurrentPage().getparameters().get('id');
        system.debug('LOtIDD-->'+currentRecordId);
       list<Lot_Package__c> LotPAcklist = new list<Lot_Package__c>();
        lotpackages =[select Id , Name ,CreatedBy.Name, 
                      Lot__c , Lot__r.Name from Lot_Package__c where
                     Lot__r.Id =:currentRecordId];
        
        
        
    }
}