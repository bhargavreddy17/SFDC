/**
 * covered by : DisplayPDFdetailSalesOrderCntrl
 * **/

public class DisplayPDFdetailSalesOrderCntrl {
   public List<Sales_Order_Item__c> Soilist {get;set;} 
    public integer size {get;set;}
    public String currentRecordId {get;set;}
    
    public DisplayPDFdetailSalesOrderCntrl(ApexPages.StandardController controller){
        currentRecordId  = ApexPages.CurrentPage().getparameters().get('id');
       
        Soilist = new List<Sales_Order_Item__c>();
        Soilist = [select Id , Name,Product_Description__c,Quantity__c, Item__r.Name ,Sales_Order__c, 
                   Item_SKU__c , Category__c , Subcategory__c , Master_Item_Lookup__c , Master_Item_Lookup__r.Name
                   from Sales_Order_Item__c where Sales_Order__c =:currentRecordId];
    size = Soilist.size();
    }
}