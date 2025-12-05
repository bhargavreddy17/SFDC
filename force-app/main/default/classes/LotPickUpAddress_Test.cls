@istest
public class LotPickUpAddress_Test {
@istest
    public static void lotlwc(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
         account acc =new account();
        acc.name='lwc test';
        acc.type='upstream';
        insert acc;
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        LotPickUpAddress.getAccoutAddress(acc.id);
        LotPickUpAddress.getalladdress('lwc',acc.id);
        LotPickUpAddress.getdetails(lotObj.id);
        LotPickUpAddress.updaterec(lotObj.id,accountAddress.id);
    }
}