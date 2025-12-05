@istest(SeeAllData=False)
public class opportunity_trigger_controller_test {
 @testSetup static void testSetupData() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
     test.starttest();
      list<Services__c> services =new list<Services__c>();
         Services__c ser1 =new Services__c();
         ser1.Name='Buyout Price';
         Ser1.Description__c='test';
         ser1.Default__c =true;
         services.add(ser1);
         
         Services__c ser2 =new Services__c();
         ser2.Name='Certificate of Disposal';
         Ser2.Description__c='test';
         ser2.Default__c =true;
         services.add(ser2);
         
         Services__c ser3 =new Services__c();
         ser3.Name='Asset Reporting';
         Ser3.Description__c='test';
         ser3.Default__c =true;
         services.add(ser3);
         
         Services__c ser4 =new Services__c();
         ser4.Name='Serialized Certificate of Data Destruction';
         Ser4.Description__c='test';
         ser4.Default__c =true;
         services.add(ser4);
         
         Services__c ser5 =new Services__c();
         ser5.Name='EasyShip';
         Ser5.Description__c='test';
         ser5.Default__c =true;
         services.add(ser5);
         
         Services__c ser6 =new Services__c();
         ser6.Name='Logistics (Freight Only)';
         Ser6.Description__c='test';
         ser6.Default__c =true;
         services.add(ser6);
         
         insert services;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
       
        Logistics_Cost_by_Location__c loc_obj1 = new Logistics_Cost_by_Location__c();
        loc_obj1.Name = 'Pitampura';
        loc_obj1.Minimum__c = 100;
        loc_obj1.Minimum_TX__c = 101;
        loc_obj1.Minimum_Weight__c = 150;
        loc_obj1.X1_2999_lbs__c = 2;
        loc_obj1.X1_2999_lbs_TX__c = 3;
        loc_obj1.X3000_4999_TX__c = 2;
        loc_obj1.X3000_lbs__c = 2;
        loc_obj1.X5000_7000__c = 3;
        loc_obj1.X5000_7000_TX__c = 4;
        insert loc_obj1;
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        oppObj.StageName = 'Closed Won';
     	oppObj.Internal_Brand__c ='ITAD USA';
        oppObj.Pickup_Location__c = loc_obj1.id;
        oppObj.Suggested_Processing_Center__c = 'Texas';
        Update oppObj;
      
        
        
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, null, MasterItemObj.Id, null, contactObj.Id );
     test.stoptest();
    }
     public static testMethod void opportunitytriggerHandlertest(){
        test.starttest();
        List<Opportunity> opplist=[Select id,StageName from opportunity];
        Logistics_Cost_by_Location__c pick_loc = [select id,name from Logistics_Cost_by_Location__c where name = 'Pitampura'];  
        system.debug('pick_loc name 1'+pick_loc);
        opplist[0].Pickup_Location__c = pick_loc.id;
        opplist[0].StageName='Downstream Quoted';
        try{
        update opplist;
        }
        catch(Exception e){
            
        }
        test.stopTest();
    }
     public static testMethod void update_quote_LineIteminsert_test() {
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        opportunity opp =[select id from opportunity limit 1];
        test.startTest();
     	Id  standardPb = Test.getStandardPricebookId();
        Pricebook2 pbk1 = new Pricebook2 (Name='Test Pricebook Entry 1',Description='Test Pricebook Entry 1', isActive=true);
        insert pbk1;
        Product2 prod = new Product2(Name='test1',Family='Liner', IsActive=true);
        insert prod;
        PricebookEntry pbe = new PricebookEntry (Product2Id=prod.id,Pricebook2ID=standardPb,UnitPrice=-50, isActive=true,UseStandardPrice = false);
        insert pbe;
        Quote qt = new Quote(Name='test quote',OpportunityId=opp.id,Pricebook2Id = standardPb);
        insert qt;
        QuoteLineItem qliliner = new QuoteLineItem(QuoteId=qt.id,PriceBookEntryID=pbe.id,Quantity=4, UnitPrice =pbe.UnitPrice);
		insert qliliner;
        opp.SyncedQuoteId =qt.id;
        RecursiveTriggerHandler.set_of_new_opportunity_after_update.clear();
       // update opp;
        test.stopTest();
    }
      public static testMethod void big_deal_test(){
        test.starttest();
        Master_Item__c MasterItemObj =[select id from Master_Item__c limit 1];
        Contact contactObj =[select id from contact limit 1]; 
        Opportunity opplist=[Select id,StageName,Gross_Weight__c from opportunity];
        Logistics_Cost_by_Location__c pick_loc = [select id,name from Logistics_Cost_by_Location__c where name = 'Pitampura'];  
        system.debug('pick_loc name'+pick_loc);
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(true, opplist.Id, null, MasterItemObj.Id, null, contactObj.Id );
        OppQuoteCalc.Quantity__c=10000;
        OppQuoteCalc.Unit_Value_Manual__c=3;
        update OppQuoteCalc;
        opplist.Big_Deal_Alert__c=false;
        opplist.Pickup_Location__c = pick_loc.id; 
        try{
        RecursiveTriggerHandler.set_of_new_opportunity_after_update.clear();
        update opplist;
        }
        catch(Exception e){
            
        }
        test.stopTest();
    }
     public static testMethod void big_deal_alert_test(){
        test.starttest();
        Opportunity opplist=[Select id,StageName,Gross_Weight__c from opportunity];
        opplist.Big_Deal_Alert__c=true;
        opplist.stagename = 'Just Added'; 
        try{
        RecursiveTriggerHandler.set_of_new_opportunity_after_update.clear();
        update opplist;
        }
        catch(Exception e){
            
        }
        test.stopTest();
    }
    public static testMethod void opportunity_requested(){
        test.starttest();
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunityrequested(true, acc.Id, contactObj1.Id );
        
        test.stopTest();
    }
     public static testMethod void Downstream_Quoted_Alert_on_update_test(){
        test.starttest();
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        Logistics_Cost_by_Location__c pick_loc = [select id,name from Logistics_Cost_by_Location__c where name = 'Pitampura'];  
        system.debug('pick_loc name 2'+pick_loc);
       
        Opportunity oppObj = TestDataFactory_New.CreateOpportunityrequested(false, acc.Id, contactObj1.Id );
        oppObj.Primary_Product_Type__c = 'Mixed Lot';
        oppobj.Recommended_Routing__c = 'In-House';
        insert oppObj;
        oppObj.StageName = 'Downstream Quoted';
        oppObj.Pickup_Location__c = pick_loc.id;  
        update oppobj; 
        test.stopTest();
    }
    public static testMethod void big_deal_alert_insert111(){
        test.starttest();
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunityrequested(false, acc.Id, contactObj1.Id );
        oppObj.Big_Deal_Alert__c =true;
        insert oppObj;
        test.stopTest();
    }
     public static testMethod void gen_service(){
        test.starttest();
         Opportunity opplist=[Select id,StageName,Logistics_Service_Level__c from opportunity where Internal_Brand__c ='ITAD USA'];
          Account_Address__c accnt_add_obj = [select id,name from Account_Address__c limit 1];
         account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        Opportunity oppObj = TestDataFactory_New.CreateOpportunityrequested(false, acc.Id, contactObj1.Id );
         //opplist.Logistics_Service_Level__c='Carrier ready (equipment is already packed/palletized prior to pickup)';
         opplist.Account_Address__c = accnt_add_obj.id;
         update opplist;
   //      generate_quote_services_cntrl.refresh_data_table(opplist.id);
          list<Opportunity_Services__c> opp_service_list = [select id
                                                          ,name,
                                                            opportunity__c
                                                          from Opportunity_Services__c 
                                                          ];
         system.debug('opp_service_list '+opp_service_list);
   //      generate_quote_services_cntrl.delete_opp_service_from_table(opp_service_list[0].id,opp_service_list[0].opportunity__c);
          opplist.Logistics_Service_Level__c='White glove (equipment must be packed/palletized during pickup)';
         update opplist;
          //opplist.Logistics_Service_Level__c='Carrier ready (equipment is already packed/palletized prior to pickup)';
         //update opplist; 
         test.stopTest();
         opportunity_trigger_controller.test();
    }
    public static testMethod void gen_service2(){
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        opportunity opp = New opportunity();
        opp.Name = 'test-opp';
        opp.AccountId =acc.id;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =contactObj1.id;
        opp.StageName='Requested';
        opp.CloseDate =system.today();
        opp.Logistics_Service_Level__c = 'Carrier ready (equipment is already packed/palletized prior to pickup)';
        insert opp;
    }
    public static testMethod void delete_opp(){
        account acc = [select id from account limit 1];
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        opportunity opp = New opportunity();
        opp.Name = 'test-opp';
        opp.RecordTypeId = Schema.SObjectType.opportunity.getRecordTypeInfosByName().get('Echo').getRecordTypeId();
        opp.AccountId =acc.id;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =contactObj1.id;
        opp.StageName='Requested';
        opp.CloseDate =system.today();
        opp.Logistics_Service_Level__c = 'Carrier ready (equipment is already packed/palletized prior to pickup)';
        insert opp;
        opportunity_echo_lwc_cntrl.get_opp_return_type(opp.id);
        delete opp;
            
        
    }
    public static testMethod void email_draft_test(){
        test.starttest();
        account acc = [select id from account limit 1];
        
        Master_Item__c MasterItemObj =[select id from Master_Item__c limit 1];
        Contact contactObj =[select id from contact limit 1];
        
        Logistics_Cost_by_Location__c loc_obj = new Logistics_Cost_by_Location__c();
        loc_obj.Name = 'Rohini';
        loc_obj.Minimum__c = 100;
        loc_obj.Minimum_TX__c = 101;
        loc_obj.Minimum_Weight__c = 150;
        loc_obj.X1_2999_lbs__c = 2;
        loc_obj.X1_2999_lbs_TX__c = 3;
        loc_obj.X3000_4999_TX__c = 2;
        loc_obj.X3000_lbs__c = 2;
        loc_obj.X5000_7000__c = 3;
        loc_obj.X5000_7000_TX__c = 4;
        insert loc_obj;
       
        Contact contactObj1 = TestDataFactory_New.createContact1(true, acc.Id);
        opportunity opp = New opportunity();
        opp.Name = 'test-opp';
        opp.AccountId =acc.id;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =contactObj1.id;
        opp.StageName='Requested';
        opp.CloseDate =system.today();
        opp.Pickup_Location__c = loc_obj.id;
        opp.Logistics_Service_Level__c = 'Carrier ready (equipment is already packed/palletized prior to pickup)';
        insert opp;
        opp.Approval_Required__c = true;
        update opp;
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(true, opp.Id, null, MasterItemObj.Id, null, contactObj.Id );
        OppQuoteCalc.Offer_Price_Manual__c = 10;
        update OppQuoteCalc;
        
        
        Quote_calculation_email_draft_cntrl.send_quote_details(opp.id);
        test.stopTest();    
        
    }
    
}