@istest
public class ThirdPartyCODVfPageController_new_test {
  @istest static void ThirdPartyCODVfPageController_new(){
     Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        Third_Party_COD__c tpcod = new Third_Party_COD__c();
     	tpcod.Name='A0001';
        tpcod.Lot_No__c=lotObj.Id;
        tpcod.Serial_Numbers__c='abcdefgh';
        tpcod.Erasure_Method__c='NIST 800-88 Clear';
        tpcod.Erasure_Status__c='Success';
        insert tpcod;
        
        ApexPages.StandardController sc = new ApexPages.standardController(lotObj);
        ThirdPartyCODVfPageController_new controller = new ThirdPartyCODVfPageController_new(sc); 
 }
}