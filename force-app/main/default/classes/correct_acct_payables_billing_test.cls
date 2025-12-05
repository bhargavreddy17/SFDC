@istest
public class correct_acct_payables_billing_test {
    @istest  static void setup() {
        correct_acct_payables_billing.correct_payable_billing();
    }
    /*
    @istest  static void setup() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = new Account();
        accountObj.Name = 'Test Account - Payable';
        accountObj.Type = 'Upstream';
        accountObj.Shipping_Vendor__c= true;
        accountObj.AcctSeed__Accounting_Type__c = 'Vendor';
        insert accountObj;
        
        Account accountSecondaryVendor = TestDataFactory_New.createSecondaryShipVendor(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c loc = TestDataFactory_New.createLocation(true,'Warehouse',true);
        Lot__c lotObj = TestDataFactory_New.CreateLot(true
                                                      , 'In-house'
                                                      , accountObj
                                                      , contactObj.Id
                                                      , loc.Id
                                                      , accountAddress.Id
                                                      , false);
        Lot_Financial__c LotFinancial =  TestDataFactory.CreateLotFinancialWithItem(
            true
            , accountObj
            , contactObj
            , lotObj);
        correct_acct_payables_billing.correct_payable_billing();
    } */
}