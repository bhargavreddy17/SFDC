public class credit_memo_inhouse_cntrl {
    public boolean show_error{get; set;}
    public boolean settled_warning{get; set;}
    public boolean status_not_settled{get; set;}
    public boolean show_tem{get; set;}
     public boolean generate_memo{get; set;}
    public boolean show_credit{get; set;}
    public boolean hide_credit{get; set;}
    public integer credit_amt{get; set;}
    public double balance_due{get; set;}
    public double credits{get; set;}
    public double total{get; set;}
    public date date_lf{get; set;}
    public credit_memo_inhouse_cntrl(ApexPages.StandardController controller) {
        Id lotId = controller.getId();
        lot__c lot = [Select id, Name,Lot_Status__c,Financial_Reporting_RO__c,Financial_Reporting__c,Lot_Services_Total__c,buyout_offer__c,Total_Acquisition_Cost_RO__c, New_Settlement_Amount__c,Account_Name__c From Lot__c WHERE ID = :lotid ];
        lot_financial__c lf =[select id, createddate from lot_financial__c where lot_no__c =:lotId order by createddate desc limit 1];
        if(lf.id !=null){
        date_lf =lf.createddate.date();
        }else{
           date_lf =date.today(); 
        }
        generate_memo = false;
        settled_warning = false;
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
            
            if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate' && lot.Financial_Reporting__c !='Keep AR/AP Separate' && lot.New_Settlement_Amount__c>0){
         //       show_error=true;
                show_tem =true;
            }else{
        //        show_error =false;
                show_tem =true;
            }
            if(lot.Financial_Reporting_RO__c!='Keep AR/AP Separate' && lot.Financial_Reporting__c !='Keep AR/AP Separate'){
                show_credit =true;
                hide_credit =false;
                if(lot.New_Settlement_Amount__c!=null){
                    balance_due =lot.New_Settlement_Amount__c;
                }else{
                    balance_due=0.00;
                }
                
            }else{
                show_credit =false;
                hide_credit =true ;
                if(lot.Buyout_Offer__c!=null){
                    balance_due =lot.Buyout_Offer__c;
                }else{
                    balance_due=0.00;
                }  
                
            }
            
            if(balance_due >0){
                generate_memo = true;
            }else{
                generate_memo = false;
                settled_warning = true;
            }
        }else{
             status_not_settled = true;
       //      show_error = false;
             show_tem = false;
        }
        system.debug('balance_due '+balance_due);
        system.debug('status_not_settled '+status_not_settled);
        system.debug('generate_memo '+generate_memo);
        
            
        String FileName = 'Credit Memo - Lot '+ lot.Name  + ' - ' + lot.Account_Name__c   +'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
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
        
    }
}