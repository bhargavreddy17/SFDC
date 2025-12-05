/*****
 * control by  :DisplayPDFdetailSalesOrderCntrl
 * **/ 
@Istest
public class DisplayPDFdetailSalesOrderCntrl_Test {
    @istest static void Method1(){
        Sales_Order_Item__c SOI =Testdatafactory.CreateSalesOrderItem(True);
     ApexPages.StandardController sc = new ApexPages.standardController(SOI);
     DisplayPDFdetailSalesOrderCntrl controller = new DisplayPDFdetailSalesOrderCntrl(sc); 
    }

}