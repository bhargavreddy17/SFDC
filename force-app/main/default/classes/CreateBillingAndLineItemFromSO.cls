public class CreateBillingAndLineItemFromSO {
    public static void createBilling(){
        
    }
   /* @AuraEnabled
    public static boolean createBilling(string recordId){
        String GLAcctRevMixedLot = Label.GLAcctRevMixedLot;
        String GLAcctRevShipping = Label.GLAcctRevShipping;
		String GLAcctRevScrapSales = Label.GLAcctRevScrapSales;
		String BillingLineProduct_MixedLot =Label.AcctSeed_BillLineProduct_MixedLot;        
        
        
        system.debug(recordId);
        
        list<AcctSeed__Billing__c> SOAcctBilling = [select id from AcctSeed__Billing__c where Sales_Order__c =:recordId];
        system.debug('SOAcctBilling'+SOAcctBilling);
        
        if(SOAcctBilling.size()>0){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, 'Billing is already created for this Sales Order'));  
            return false;
        }
        
        Sales_Order__c soobj = [select id,Account__c,PO_Number__c,SODate__c,
                                TotalSoldValue__c,Type__c, Shipping__c from Sales_Order__c where id =:recordId];
        
        system.debug('soobj'+soobj);
        
        AcctSeed__Accounting_Period__c AcctPeriod = [Select id from AcctSeed__Accounting_Period__c 
                                                     where  AcctSeed__Start_Date__c <= :soobj.SODate__c
                                                     AND AcctSeed__End_Date__c >= :soobj.SODate__c];
        
        AcctSeed__Billing__c accbilling=new AcctSeed__Billing__c();
        accbilling.AcctSeed__Customer__c = soobj.Account__c;
        accbilling.AcctSeed__PO_Number__c=soobj.PO_Number__c;
        accbilling.AcctSeed__Date__c=soobj.SODate__c;
        accbilling.Sales_Order__c=soobj.id;
        accbilling.AcctSeed__Accounting_Period__c = AcctPeriod.Id;
      //  accbilling.AcctSeed__Billing_Format__c = 'a2Q7b000001ZN4WEAW';
      //  accbilling.AcctSeed__Ledger__c='a2q7b000000kDERAA2';
        insert accbilling;
        
        AcctSeed__Billing_Line__c objBillingLine = new AcctSeed__Billing_Line__c();
        objBillingLine.AcctSeed__Billing__c = accbilling.id;
        objBillingLine.AcctSeed__Rate__c = soobj.TotalSoldValue__c;
        objBillingLine.AcctSeed__Hours_Units__c = 1;
        if(soobj.Type__c=='Recycle'){
        objBillingLine.AcctSeed__Revenue_GL_Account__c = GLAcctRevScrapSales;
        }
        else if(soobj.Type__c=='Resale'){
        objBillingLine.AcctSeed__Revenue_GL_Account__c = GLAcctRevMixedLot;
        objBillingLine.AcctSeed__Product__c = BillingLineProduct_MixedLot;

        }
        insert objBillingLine;
        
        if(soobj.Shipping__c > 0){
            AcctSeed__Billing_Line__c objBillingLineShipping = new AcctSeed__Billing_Line__c();
            objBillingLineShipping.AcctSeed__Billing__c = accbilling.id;
            objBillingLineShipping.AcctSeed__Rate__c = soobj.Shipping__c;
            objBillingLineShipping.AcctSeed__Hours_Units__c = 1;
            objBillingLineShipping.AcctSeed__Revenue_GL_Account__c = GLAcctRevShipping;
            insert objBillingLineShipping;
        }
        
        
        
        soobj.SO_Stage__c = 'Invoiced';
        update soobj;
        
        
        return true;
    } */
}