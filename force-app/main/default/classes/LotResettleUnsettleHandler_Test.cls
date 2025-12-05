@Istest
public class LotResettleUnsettleHandler_Test {
@isTest static void Test_Method(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        Lot_Service__c lotService = TestDataFactory_New.CreateLotService(true,lotObj,'Reporting');
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Sales Order';
        LF.LF_Date__c = lotObj.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = lotObj.Id;
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
        LFI.Quantity__c = 1;
        LFI.Lot_Services__c='Lot Commercial';
        LFI.Unit_Price__c =-9;
        Insert LFI;
        LotResettleUnsettleHandler.createCreditLot(lotObj.id);
        LotResettleUnsettleHandler.createResettledLot(lotObj.id);
    }
}