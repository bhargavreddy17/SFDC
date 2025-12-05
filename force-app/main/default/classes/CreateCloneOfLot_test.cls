@Istest 
public class CreateCloneOfLot_test {

    @istest static void Method1(){
       Id recordid;
        
        CreateCloneOfLot.GetLot(recordid);
     //   CreateLotfromopportunityCntrl.fetchRecordTypeValues();
    }
    @isTest static void Method2(){
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
         Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        CreateCloneOfLot.fetchRecordTypeValues(lotObj.id);
        CreateCloneOfLot.getRecTypeId('Master');
    }
}