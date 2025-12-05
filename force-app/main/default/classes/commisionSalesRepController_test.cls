@istest
public class commisionSalesRepController_test {
    public static testMethod void testSetupData(){
    CommissionSalesRep__c crs = new CommissionSalesRep__c ();
       crs.Commision_Month__c = Date.Today();
       crs.Associated_User__c = UserInfo.getUserId();
       insert crs;
         
     CommissionSalesRep__c crr=[Select id,CommisionPaid__c  from CommissionSalesRep__c limit 1];
     crr.CommisionPaid__c=true;
     update crr;
     
}
}