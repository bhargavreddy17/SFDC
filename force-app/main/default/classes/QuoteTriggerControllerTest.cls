@isTest(SeeAllData=False)
public class QuoteTriggerControllerTest {


    @testSetup static void testSetupData() {
        Account acc=new Account(name='testAccount', Shipping_Vendor__c=true);
        insert acc;
        
        Contact c= new Contact(lastName='testContact',AccountId=acc.Id,Email='test@test.com');
        insert c;
        
        Logistics_Cost_by_Location__c lc = new Logistics_Cost_by_Location__c(Vendor__c=acc.Id,Country__c= 'India');
        insert lc;
        
        Opportunity opp= new Opportunity(AccountId=acc.Id,Name='Test Opp', Primary_Contact__c= c.id,Pickup_Location__c= lc.Id,StageName='Proposal',CloseDate=System.today());
        insert opp;
        RecursiveTriggerHandler.isFirstTime=true;
        Quote q= new Quote(OpportunityId= opp.Id,ContactId= c.Id,Name='testQuote');
        insert q;
        
         Product2 p = new product2(name='unittest');
		p.Family = 'License';
			insert p;
         Pricebook2 pb = new Pricebook2(Name = 'Standard Price Book 2009', Description = 'Price Book 2009 Products', IsActive = true );
         insert pb;
		//Pricebook2 stdPb = [select Id from Pricebook2 where isStandard=true limit 1];
		PricebookEntry pbe = new PricebookEntry(pricebook2id =Test.getStandardPricebookId(), product2id = p.id,unitprice=1.0,isActive=true);
			insert pbe;
        QuoteLineItem qutlineitemtest = new QuoteLineItem ();
		qutlineitemtest = new QuoteLineItem(QuoteId = q.id , Quantity = 3.00 ,UnitPrice = 0 , PricebookEntryId = pbe.id);
        	//insert qutlineitemtest;
        QuoteDocument qd= new QuoteDocument();
        qd.QuoteId = q.Id;
        qd.Document =Blob.valueOf('Unit Test Attachment Body');       
        insert qd;
        
        q.Type__c='In-House';
        q.Push_To_Portal__c= True;
        RecursiveTriggerHandler.isFirstTime=true;
            update q;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        Quote_Calculation__c qc= new Quote_Calculation__c(Master_Item__c= MasterItemObj.id,Opportunity__c=opp.id,Quantity__c = 2,Unit_Value_Manual__c = 50);
    //    insert qc;
    }
    
    public static testMethod void quoteSync(){
     
        Quote q=[Select id,IsSyncing from Quote limit 1];
        system.debug('quote'+q);
        Opportunity opp= [Select id ,SyncedQuoteId from Opportunity limit 1];
        
        opp.SyncedQuoteId =q.id;
  //      opp.Customer_Expectation__c='Buyout Offer';
  //      opp.Logistics_Service_Level__c='Carrier ready (equipment is already packed/palletized prior to pickup)';
     
        update opp;
     QuoteTriggerController.test();
    }
}