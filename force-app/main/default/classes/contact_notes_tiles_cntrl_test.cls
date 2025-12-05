@istest
public class contact_notes_tiles_cntrl_test {
    @istest
    public static void test(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');  
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
         ContentVersion cv = new ContentVersion();
         cv.Title = 'Test Document';
         cv.PathOnClient = 'TestDocument.pdf';
         cv.VersionData = Blob.valueOf('Test Content');
         cv.IsMajorVersion = true;
         Insert cv;
         Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
         ContentDocumentLink cdl = New ContentDocumentLink();
         cdl.LinkedEntityId = contactObj.Id;
         cdl.ContentDocumentId = conDocId;
         cdl.shareType = 'V';
         Insert cdl;
        ContentVersion cv2 = new ContentVersion();
         cv2.Title = 'Test Document';
         cv2.PathOnClient = 'TestDocument.pdf';
         cv2.VersionData = Blob.valueOf('Test Content');
         cv2.IsMajorVersion = true;
         Insert cv2;
        Id conDocId2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv2.Id].ContentDocumentId;
        ContentDocumentLink cdl1 = New ContentDocumentLink();
         cdl1.LinkedEntityId = oppObj.Id;
         cdl1.ContentDocumentId = conDocId2;
         cdl1.shareType = 'V';
         Insert cdl1;
        ContentVersion cv1 = new ContentVersion();
         cv1.Title = 'Test Document';
         cv1.PathOnClient = 'TestDocument.pdf';
         cv1.VersionData = Blob.valueOf('Test Content');
         cv1.IsMajorVersion = true;
         Insert cv1;
        Id conDocId1 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv1.Id].ContentDocumentId;
        ContentDocumentLink cdl2 = New ContentDocumentLink();
         cdl2.LinkedEntityId = accountObj.Id;
         cdl2.ContentDocumentId = conDocId1;
         cdl2.shareType = 'V';
         Insert cdl2;
        contact_notes_tiles_cntrl.get_notes(accountObj.id,'"Account"');
        contact_notes_tiles_cntrl.get_notes(contactObj.id,'"Contact"');
        contact_notes_tiles_cntrl.get_notes(oppObj.id,'"Opportunity"');
        contact_notes_tiles_cntrl.create_notes('jhzvd','hgZSC',accountObj.id);
		contact_notes_tiles_cntrl.test();
        contact_notes_tiles_wrapper cnw_obj = new contact_notes_tiles_wrapper('abc','shbs','scxs','sczc',system.today(),'str','','','','','','');
        contact_notes_tiles_wrapper.test();
    }
    
}