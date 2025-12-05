@isTest(SeeAllData=False)
public class ContentdocumentlinkControllertest {
  @testSetup static void testSetupData() {
        Account acc=new Account(name='testAccount', Shipping_Vendor__c=true);
        insert acc;
        
        Contact c= new Contact(lastName='testContact',AccountId=acc.Id,Email='test@test.com');
        insert c;
        
        Logistics_Cost_by_Location__c lc = new Logistics_Cost_by_Location__c(Vendor__c=acc.Id);
        insert lc;
        
        Opportunity opp= new Opportunity(AccountId=acc.Id,Name='Test Opp', Primary_Contact__c= c.id,Pickup_Location__c= lc.Id,StageName='Proposal',CloseDate=System.today());
        insert opp;
      

         
      
      //Get Content Documents
      
      

    }
    
     public static testMethod void fileInsert(){
         ContentVersion cv = new ContentVersion();
         cv.Title = 'Test Document';
         cv.PathOnClient = 'TestDocument.pdf';
         cv.VersionData = Blob.valueOf('Test Content');
         cv.IsMajorVersion = true;
         Insert cv;
         Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
         Opportunity opp=[Select id from Opportunity limit 1];
         ContentDocumentLink cdl = New ContentDocumentLink();
         cdl.LinkedEntityId = opp.Id;
         cdl.ContentDocumentId = conDocId;
         cdl.shareType = 'V';
         Insert cdl;
    }
    
     public static testMethod void filedelete(){
         ContentVersion cv = new ContentVersion();
         cv.Title = 'Test Document';
         cv.PathOnClient = 'TestDocument.pdf';
         cv.VersionData = Blob.valueOf('Test Content');
         cv.IsMajorVersion = true;
         Insert cv;
         Id conDocId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cv.Id].ContentDocumentId;
         Opportunity opp=[Select id from Opportunity limit 1];
         ContentDocumentLink cdl = New ContentDocumentLink();
         cdl.LinkedEntityId = opp.Id;
         cdl.ContentDocumentId = conDocId;
         cdl.shareType = 'V';
         Insert cdl;
         
         delete [SELECT Id FROM ContentDocument ];
    }
}