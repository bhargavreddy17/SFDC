@istest(seealldata=true)
public class CreateBillingAndLineItemFromSO_test {
    @istest
    public static void createbillings(){
        CreateBillingAndLineItemFromSO.createBilling();
    }
/*	@istest
    public static void createbillings(){
        Account accObj = new Account();
        accObj.Name = 'Test Account SO Billing';
        accObj.Type = 'Upstream';
        accObj.Shipping_Vendor__c= true;       
        insert accObj;
        
        Sales_Order__c soobj=new Sales_Order__c();
        soobj.Account__c=accObj.id;
        soobj.SODate__c=Date.newinstance(2021, 03, 5);
        soobj.TotalSoldValue__c=150;
        soobj.PO_Number__c='sdnczbc';
        soobj.Shipping__c=10;
        insert soobj;
        system.debug('soobj'+soobj);
        /*
        list<AcctSeed__Accounting_Period__c> asaps =[select id from AcctSeed__Accounting_Period__c where Name=:'2021-03'];
        if(asaps.size()==0){
         AcctSeed__Accounting_Period__c acctPeriod = new AcctSeed__Accounting_Period__c(
                 Name = '2021-03',
                 AcctSeed__Start_Date__c = Date.newinstance(2021, 03, 1),
                 AcctSeed__End_Date__c = Date.newinstance(2021, 03, 31),
                 AcctSeed__Status__c = 'Open');
         insert acctPeriod;
        } 
        CreateBillingAndLineItemFromSO.createBilling(soobj.id); 
    }*/
}