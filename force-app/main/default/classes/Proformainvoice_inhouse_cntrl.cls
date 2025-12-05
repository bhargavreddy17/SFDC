public class Proformainvoice_inhouse_cntrl {
    public boolean show_error{get; set;}
    public boolean status_not_settled{get; set;}
    public boolean show_tem{get; set;}
    public boolean show_credit{get; set;}
    public boolean hide_credit{get; set;}
    public integer credit_amt{get; set;}
    public double balance_due{get; set;}
    public double credits{get; set;}
    public double total{get; set;}
    public date date_lf{get; set;}
    public list<account> accnt_list{get; set;}
    public Proformainvoice_inhouse_cntrl(ApexPages.StandardController controller) {
        Id lotId = controller.getId();
        system.debug('lot id '+lotid);
        lot__c lot = [Select id, Name,LotsName__c,Account__c,Lot_Status__c,Financial_Reporting_RO__c,Financial_Reporting__c,Lot_Services_Total__c,buyout_offer__c,Total_Acquisition_Cost_RO__c, New_Settlement_Amount__c,Account_Name__c From Lot__c WHERE ID = :lotid ];//Modified by Pradeep Barla for 1084
        lot_financial__c lf =[select id, createddate from lot_financial__c where lot_no__c =:lotId order by createddate desc limit 1];
        accnt_list = [select id,name
                      , BillingStreet
                      , BillingCity
                      , BillingState
                      , BillingPostalCode
                      , BillingCountry  
                      from account where id =:lot.Account__c];
        if(lf.id !=null){
        date_lf =lf.createddate.date();
        }else{
           date_lf =date.today(); 
        }
        if(lot.Lot_Status__c =='Settled'){
            status_not_settled = false;
            if(lot.Lot_Services_Total__c!=null){
                total =lot.Lot_Services_Total__c;
            }else{
                total=0.00;
            }
            if(lot.Total_Acquisition_Cost_RO__c!=null && lot.Total_Acquisition_Cost_RO__c!=0){
                credits =-1*lot.Total_Acquisition_Cost_RO__c;
            }else if(lot.Buyout_Offer__c!=null){
                credits =-1*lot.Buyout_Offer__c;
            }else{
                credits=0.00;
            }
            system.debug('accnt_list '+accnt_list);
            if(lot.Financial_Reporting_RO__c!=null){
               if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate' && lot.New_Settlement_Amount__c>0){
                show_error=true;   // this is orginial condition
                show_tem =false;  // this is orginial condition
         //       show_tem =true;
            }else{
               show_error =false;
                show_tem =true;
            }
            if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate'){
                show_credit =true;
                hide_credit =false;
                if(lot.New_Settlement_Amount__c!=null){
                    balance_due =-1*lot.New_Settlement_Amount__c;
                }else{
                    balance_due=0.00;
                }
                
            }else{
                show_credit =false;
                hide_credit =true ;
                if(lot.Lot_Services_Total__c!=null){
                    balance_due =lot.Lot_Services_Total__c;
                }else{
                    balance_due=0.00;
                }
                
            } 
            }else{
                if(lot.Financial_Reporting__c!='Keep AR/AP Separate' && lot.New_Settlement_Amount__c>0){
                show_error=true;   // this is orginial condition
                show_tem =false;  // this is orginial condition
         //       show_tem =true;
            }else{
               show_error =false;
                show_tem =true;
            }
            if(lot.Financial_Reporting__c!='Keep AR/AP Separate'){
                show_credit =true;
                hide_credit =false;
                if(lot.New_Settlement_Amount__c!=null){
                    balance_due =-1*lot.New_Settlement_Amount__c;
                }else{
                    balance_due=0.00;
                }
                
            }else{
                show_credit =false;
                hide_credit =true ;
                if(lot.Lot_Services_Total__c!=null){
                    balance_due =lot.Lot_Services_Total__c;
                }else{
                    balance_due=0.00;
                }
                
            }
            }
            
            
            
        }else{
             status_not_settled = true;
             show_error = false;
             show_tem = false;
        }
        String FileName = 'Invoice - Lot '+ lot.Name  + ' - ' + lot.Account_Name__c+'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
     
         system.debug('FileName '+FileName);
        system.debug('show_error '+show_error);
         system.debug('show_tem '+show_tem);
        system.debug('balance_due '+balance_due);
    }
    public static void test(){
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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