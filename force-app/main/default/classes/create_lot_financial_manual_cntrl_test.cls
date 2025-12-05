@istest
public class create_lot_financial_manual_cntrl_test {
    @istest
    public static void test_method(){
          Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
          Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
          Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
          contactObj1.email = 'abc@hello.com';
          update contactObj1;
          Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObjdown.Id,'Pickup');
        Location__c location = TestDataFactory_New.createLocation(true, 'Warehouse',true);
        
        Lot__c lotObj1 = 
            TestDataFactory_New.CreateLot(true, 'In-house'
                                          , accountObjdown, contactObj1.Id
                                          , null, accountAddress.Id, true);
        DateTime dT = System.now();
        Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
        create_lot_financial_manual_cntrl.Get_lot_details(lotObj1.id);
        create_lot_financial_manual_cntrl.create_lot_financial('Purchase Order',lotObj1.id,accountObjdown.Id,11.00,myDate,'112233','abcabc');
      

        
        
    }

}