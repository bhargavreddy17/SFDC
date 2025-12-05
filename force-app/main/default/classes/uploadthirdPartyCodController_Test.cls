@istest
public class uploadthirdPartyCodController_Test {
      public static String str = 'SerialNumber \n ' +
        'SR-1 \n ' +
          'SR-2 \n ' +
          'SR-3 \n ' +
        'SR-4';
 @istest
    public static void uploadthirdPartyCodController_Test(){
         Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
         Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
         Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
         Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
      ContentVersion contentVersionInsert = new ContentVersion(
            Title = 'Test',
            PathOnClient = 'Test.csv',
            VersionData = Blob.valueOf(str),
            IsMajorVersion = true
    );
    insert contentVersionInsert;
        Date tDate = Date.parse('2/23/2021');
        ContentVersion contentVersionselect = [SELECT Id, VersionData,ContentDocumentId FROM ContentVersion WHERE Id =:contentVersionInsert.Id limit 1];
        System.debug('contentVersionselect'+contentVersionselect);
        System.debug('contentVersionselect.id'+contentVersionselect.ContentDocumentId);
        System.debug('lotObj.id'+lotObj.id);
        uploadthirdPartyCodController.insertCodToLot(tDate,'NIST 800-88 Clear','Success',5,4,contentVersionselect.ContentDocumentId,lotObj.id );
    }
    
}