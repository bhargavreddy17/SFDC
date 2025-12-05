@isTest
private class LotPackageStageCompletedCntrlTest {

    private static testMethod void UpdateLotStatusTest(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account acc = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,acc.Id,'Pickup');
        Contact con = TestDataFactory_New.createContact(true, acc.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lot = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,acc, con.Id
                                                      , location.Id, accountAddress.Id, true);
        Lot_Package__c lotPackage = New Lot_Package__c();
        lotPackage.Status__c = 'Completed';
        lotPackage.Lot__c = lot.Id;
        insert lotPackage;
        lotPackage.Status__c = 'Completed';
        update lotPackage;
        
        Test.startTest();
        LotPackageStageCompletedCntrl.UpdateLotStatus(new List<Lot_Package__c>{lotPackage});
        LotPackageStageCompletedCntrl.Update_lot_received_date(new List<Lot_Package__c>{lotPackage});
         LotPackageStageCompletedCntrl.insert_lot_recev_batch(new List<Lot_Package__c>{lotPackage});
       
        Test.stopTest();
    }

}