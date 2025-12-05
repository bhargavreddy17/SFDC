@istest
public class createLotLwc_test {
@istest
    public static void lotlwc(){
               Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
       
        createLotLwc.get_accnt_address(accountObj.Id);
        createLotLwc.get_filtered_accnt_address('test', accountObj.Id);
        createLotLwc.get_loggedin_user();
        createLotLwc.get_pickup_location_state(accountAddress.id);
        createLotLwc.getAccoutAddress(accountObj.Id);
        createLotLwc.getallcontact(accountObj.Id);
        createLotLwc.getalladdress('test',accountObj.id);
        createLotLwc.getfilteredcontact('test', accountObj.Id);
        createLotLwc.get_owner_value();
    }
}