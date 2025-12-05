/**
 * created By: Emp 1100                       Created date : 27/2/2020
 * Class Called  By :: RecieveButtonLotCntrl
 * */
@IsTest
public class RecieveButtonLotCntrl_Test {

    @isTest Static void GetRecord(){ 
      Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        Id recordid = lotObj.Id;
        RecieveButtonLotCntrl.GetLotRecord(recordid);
         RecieveButtonLotCntrl.GetRecord(recordid);
        RecieveButtonLotCntrl.updatestatus(recordid);
    }
}