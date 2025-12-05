@istest
public class create_lot_from_contact_lwc_cntrl_test {
 @istest 
    public static void CountAssetOnLotTest(){
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        create_lot_from_contact_lwc_cntrl.getcondetails(contactObj.id);
        create_lot_from_contact_lwc_cntrl.fetchRecordTypeValues();
        create_lot_from_contact_lwc_cntrl.get_accnt_address(accountObj.Id);
        create_lot_from_contact_lwc_cntrl.get_filtered_accnt_address('test', accountObj.Id);
        create_lot_from_contact_lwc_cntrl.get_loggedin_user();
        create_lot_from_contact_lwc_cntrl.get_pickup_location_state(accountAddress.id);
        create_lot_from_contact_lwc_cntrl.getAccoutAddress(accountObj.Id);
        create_lot_from_contact_lwc_cntrl.getallcontact(accountObj.Id);
        create_lot_from_contact_lwc_cntrl.getalladdress('test',accountObj.id);
        create_lot_from_contact_lwc_cntrl.getfilteredcontact('test', accountObj.Id);
        create_lot_from_contact_lwc_cntrl.get_owner_value();
        
    }
}