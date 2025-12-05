public class commisionSalesRepController {
    public static void commisionCheckBoxCheck(list<CommissionSalesRep__c> newlist, Map<id,CommissionSalesRep__c> oldMap){
        list<Id> listOfSalesRep= new list<Id>();
        
        for(CommissionSalesRep__c cr: newlist){
            if(cr.CommisionPaid__c != oldMap.get(cr.Id).CommisionPaid__c && cr.CommisionPaid__c==true){
                listOfSalesRep.add(cr.Associated_User__c);
            }
        }
        /* Removed Validation based on Jira Ticket Number - SENI-282
        if(listOfSalesRep.size()>0){
            List<Lot__c> listLot= [Select id,Revenue__c,isSettled__c,Sales_Rep__c from Lot__c where
                                  			Sales_Rep__c in:listOfSalesRep and Revenue__c> 5000 and isSettled__c=false];
            
            if(listLot.size()> 0){
                newlist[0].adderror('In-House Lot for this Sales rep is yet not settled');
            }
        }
*/
        
        
        
    }
}