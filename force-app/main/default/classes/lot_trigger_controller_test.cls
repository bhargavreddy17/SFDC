@isTest
public class lot_trigger_controller_test {
    @testSetup static void test_data_set_up(){
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName  = 'standarduser'  + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName2 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName,
                           isactive=true);
        User u3 = new User(Alias = 'standt', Email='standarduser1@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing1', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName1,
                           isactive=true);
        User u4 = new User(Alias = 'standt', Email='standarduser2@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing2', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName2,
                           isactive=true);
        String uniqueUserName3 = 'standarduser3' + DateTime.now().getTime() + '@testorg.com';
        User u5 = new User(Alias = 'standt', Email='standarduser3@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing2', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
        String uniqueUserName4 = 'standarduser4' + DateTime.now().getTime() + '@testorg.com';
        User u6 = new User(Alias = 'standt', Email='standarduser4@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing4', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName4,
                           isactive=true);
        System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            contactObj.Email = 'xyz@xyz.com';
            update contactObj;
            Account accountObjdown = TestDataFactory_New.createAccount(true,'Downstream');
            Contact contactObj1 = TestDataFactory_New.createContact1(true, accountObjdown.Id);
            contactObj1.Email = 'xyz@xyz.com';
            update contactObj1;
            Account secondary_shipping_vendorObj = TestDataFactory_New.createAccount(true,'Upstream','secondary_shipping_vendor');
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            Insert location;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
            Lot__c lotObj1 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        }
        
        System.runAs(u2) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            master_item__c MasterItemObj =[select id from master_item__c limit 1];
            Contact contactObj1 =[select id from Contact where lastname ='LastName1' limit 1];
            Opportunity oppObj = TestDataFactory_New.CreateOpportunity(false, accountObj.Id, contactObj.Id );
            Opportunity oppObj1 = TestDataFactory_New.CreateOpportunity(false, accountObj.Id, contactObj.Id );
            RecursiveTriggerHandler.skip_all_opportunity_trigger=true;
            insert oppObj;
            RecursiveTriggerHandler.skip_all_opportunity_trigger=true;
            insert oppObj1; 
        }
        System.runAs(u3) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            contactObj.Email = 'xyz@xyz.com';
    //        update contactObj;
            Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
            Lot__c brokkeredLot = 
                TestDataFactory_New.CreateLot(
                    false
                    , 'Brokered'
                    , accountObj, contactObj.Id
                    , null, accountAddress.Id, true);
            RecursiveTriggerHandler.skip_all_lot_trigger =true;
            insert brokkeredLot;
        }
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        System.runAs(u4) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            contactObj.Email = 'xyz@xyz.com';
   //         update contactObj;
            location__c location =[select id from location__c limit 1];
            Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
            
            opportunity oppobj = [select id from opportunity limit 1];
            
            Lot__c lotObjWithOppo = TestDataFactory_New.CreateLotWithOpp(true, 'In-house',
                                                                         accountObj, contactObj.Id, 
                                                                         location.Id, accountAddress.Id, false, oppObj.Id);
            
            
            
        }
        
        System.runAs(u5) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            contactObj.Email = 'xyz@xyz.com';
    //        update contactObj;
            Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
        }
        System.runAs(u6) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
            contactObj.Email = 'xyz@xyz.com';
   //         update contactObj;
            Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
            Lot__c brokkeredLot = 
                TestDataFactory_New.CreateLot(
                    true
                    , 'Brokered'
                    , accountObj, contactObj.Id
                    , null, accountAddress.Id, true);
        }
        test.stopTest();
    }
    
    Public Static Asset__C CreateAsset(id lot,id configObj){
        
        asset_types__c ast_typ_obj = new asset_types__c();
        ast_typ_obj.Default__c = true;
        insert ast_typ_obj;

        
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='HP'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1000';
        insert cpu;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test002';
        mas.Category_Config__c = configObj;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefghyuytss';
        mas.Default_Disposition__c = 'Resale';
        mas.Hard_Drive_Capacity_GB__c = 100;
        mas.CPU_Modellookup__c=cpu.id;
        insert mas;      
        
        
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test1';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.id;
        ass.Lot_No__c = Lot;
        ass.Category_Config__c=configObj;
        ass.Disposition__c = 'Resale';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'Astfd123457';
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd';
        ass.Sales_Order_Number__c = null;      
        
        
        RecursiveTriggerHandler.skip_all_asset_trigger =true;
        insert ass;        
        return ass;
    }
    @isTest
    public static void stop_deletion_lot_test() {
        account accountObj =[select id from account limit 1];
        contact contactObj=[select id from contact limit 1];
        contactObj.Email = 'xyz@xyz.com';
            update contactObj;
        Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Lot__c brokkeredLot = 
            TestDataFactory_New.CreateLot(
                true
                , 'Brokered'
                , accountObj, contactObj.Id
                , null, accountAddress.Id, true);
        delete brokkeredLot;
        test.stopTest();
    } 
    @isTest
    public static void update_lot_to_oppquotecalc_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        opportunity oppobj = [select id from opportunity limit 1];
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c where Opportunity__c=:oppobj.id];
        master_item__c MasterItemObj =[select id from master_item__c limit 1];
        Contact contactObj1 =[select id from Contact where lastname ='LastName1' limit 1]; 
        Quote_Calculation__c OppQuoteCalc = TestDataFactory_New.CreateOppQuoteCalc(
            true, oppObj.Id, null, MasterItemObj.Id, null,contactObj1.Id );
        lot.Lot_Status__c ='Pending';
        lot.processing_center__c = 'Texas';
        update lot;
        test.stopTest();
    }
    /*@isTest
    public static void add_lot_package_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c limit 1];
        lot.Lot_Status__c ='Received';
        lot.processing_center__c = 'Texas';
        update lot;
        test.stopTest();
    }*/
    @isTest
    public static void verify_settle_date_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c limit 1];
        lot.isSettled__c =false;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        lot.isSettled__c =true;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    
    @isTest
    public static void lot_invoice_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c limit 1];        
        lot.isSettled__c =true;
        lot.Buyout_Offer__c = 100;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    
    @isTest
    public static void lot_invoice_test_11() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c limit 1];        
        lot.isSettled__c =true;
        lot.Buyout_Offer__c = -100;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void create_brokered_lotfinancial_on_update_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=3;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -7;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
       
        test.stopTest();
    }
    
    @isTest
    public static void batch_upload_lot_invoice_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=0;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -10;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    
    @isTest
    public static void batch_upload_lot_invoice_test_11() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=-3;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -10;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    
    @isTest
    public static void batch_upload_lot_invoice_test1() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=3;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = 10;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void batch_upload_lot_invoice_test2() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Settled_Freeze__c = true;
        lot.Logistics_Stage__c = 'Picked Up';
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=3;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = 0;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void createlotfinancialsplit_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Is_Placeholder__c from Lot__c where isSettled__c!=true and Lot_Status__c!='Settled' and Settled_Freeze__c!=true limit 1];
        lot.Is_Placeholder__c =true;
        lot.isSettled__c =true;
        lot.Settlement_Amount_Split__c=10;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void updateCalculateShare_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Calculate_Settlement_By__c from Lot__c limit 1];
        lot.Calculate_Settlement_By__c ='60% Rev Share';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void update_brokered_lot_status_on_update_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Customer_Expectation__c from Lot__c where RecordTypeName__c ='Brokered' limit 1];
        lot.Lot_Status__c ='Complete';
        lot.isSettled__c =false;
        lot.Customer_Expectation__c ='Revenue Share / FMV';
        lot.DataDestructionCount__c=1;
        update lot;
       
        test.stopTest();
    }
    @isTest
    public static void CreateDataDestruction_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Lot_Status__c,isSettled__c,Received_Date__c from Lot__c where RecordTypeName__c ='Brokered' limit 1];
        lot.Received_Date__c =date.today()-1;
        update lot;
        lot.Received_Date__c =date.today();
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void send_email_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Trigger_Pickup_Request__c,Lot_Status__c,isSettled__c,Calculate_Settlement_By__c from Lot__c limit 1];
        lot.Trigger_Pickup_Request__c =true;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
     @isTest
    public static void update_quote_LineIteminsert_test() {
        account acc = [select id from account limit 1];
        list<opportunity> opp =[select id,Customer_Logistics_Cost__c from opportunity limit 2];
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
     	Id  standardPb = Test.getStandardPricebookId();
        Pricebook2 pbk1 = new Pricebook2 (Name='Test Pricebook Entry 1',Description='Test Pricebook Entry 1', isActive=true);
        insert pbk1;
        Product2 prod = new Product2(Name='test1',Family='Liner', IsActive=true);
        insert prod;
        PricebookEntry pbe = new PricebookEntry (Product2Id=prod.id,Pricebook2ID=standardPb,UnitPrice=-50, isActive=true,UseStandardPrice = false);
        insert pbe;
        Quote qt = new Quote(Name='test quote',OpportunityId=opp[1].id,Pricebook2Id = standardPb);
      //  insert qt;
       // QuoteLineItem qliliner = new QuoteLineItem(QuoteId=qt.id,PriceBookEntryID=pbe.id,Quantity=4, UnitPrice =pbe.UnitPrice);
		//insert qliliner;
        lot__c lot =[select id,Trigger_Pickup_Request__c,Lot_Status__c,opportunity__c,Calculate_Settlement_By__c from Lot__c where opportunity__c =:opp[0].id];
        lot.opportunity__c =opp[1].id;
        lot.processing_center__c = 'Texas';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void Lot_pickup_request_notification_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Trigger_Pickup_Request__c,Lot_Status__c,isSettled__c,isWFHLot__c from Lot__c limit 1];
        lot.Lot_Status__c ='Requested';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
    @isTest
    public static void freight_charges_lotService_by_lb_n_flatrate_test() {
         test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Actual_Shipping_Charges__c,Lot_Status__c,Weight__c,Customer_Expectation__c,Quoted_Per_lb_Rate__c from Lot__c limit 1];
        lot.Actual_Shipping_Charges__c =10;
        lot.Weight__c =10;
        lot.Customer_Expectation__c ='Buyout Offer';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        lot.Actual_Shipping_Charges__c =11;
        lot.Weight__c =10;
        lot.Customer_Expectation__c ='Buyout Offer';
        lot.Quoted_Per_lb_Rate__c =1;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
     @isTest
    public static void buyout_offer_calculation_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Cat_Subcat_Config__c category = [select id from Cat_Subcat_Config__c limit 1];
       opportunity oppobj = [select id from opportunity limit 1];
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c where Opportunity__c=:oppobj.id];
        lot.processing_center__c = 'Texas';
        update lot;
        Buyout_Offer_Settlement__c buyout_obj = new Buyout_Offer_Settlement__c();
        buyout_obj.name = 'test_buyout';
        buyout_obj.Lot__c = lot.id;
        insert buyout_obj;
        CreateAsset(lot.id,category.id);
        CreateAsset_server(lot.id);
        lot.Lot_Status__c ='Audit';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        lot.Lot_Status__c ='Complete';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        test.stopTest();
    }
     Public Static Asset__C CreateAsset_server(id lot){
         Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'server';
        configObj.Subcategory__c = 'server';
         insert configObj;
         
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-10000';
        insert cpu;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1001';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'server';
        mas.Sub_Category__c = 'server';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefghtrer';
        mas.Default_Disposition__c = 'Resale';
        insert mas;      
        
        
        
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test11';
        lcitem.Type__c = 'Box';
        insert lcitem;
        
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.id;
        ass.Lot_No__c = Lot;
        ass.Category_Config__c=configObj.id;
        ass.Disposition__c = 'Resale';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'server';
        ass.Serial_Number__c = 'Astt1234561';
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'server';
        ass.Location__c=lcitem.id;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd11';
        ass.Sales_Order_Number__c = null;      
        
        
        RecursiveTriggerHandler.skip_all_asset_trigger =true;
        insert ass;        
        return ass;
    }
    @isTest
    public static void Lot_pickup_request_notification_test1() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        	account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
        contactObj.Email = 'xyz@xyz.com';
            update contactObj;
            location__c location =[select id from location__c limit 1];
            Account_Address__c accountAddress =[select id from Account_Address__c limit 1];
            
            Profile p = [select Id from profile where Name = 'System Administrator'];
            
            User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];
            
            RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: 'In-House'];
            
            Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id;
            lotObj.Sales_Rep__c = userInfo1.id;
            lotObj.Account__c = accountObj.Id;
            lotObj.Contact__c = contactObj.id;
            lotObj.Lot_Status__c = 'Requested';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accountObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.Customer_Expectation__c = 'Revenue Share / FMV';
            lotObj.Calculate_Settlement_By__c='Tiered FMV formula';
            lotObj.Pickup_Address__c = accountAddress.id;
            lotObj.Quantity__c = 2;
            lotObj.Ship_Address__c = location.id;
            lotObj.CreatedByPortal__c = true;
            lotObj.isWFHLot__c = false;
            insert lotObj;
        test.stopTest();
    }  
     @isTest
    public static void frieghtcharge_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Quoted_Per_lb_Rate__c,Lot_Status__c,Weight__c,Actual_Shipping_Charges__c from Lot__c limit 1];
       
        lot.Quoted_Per_lb_Rate__c =1;
        lot.Weight__c =10;
        lot.Actual_Shipping_Charges__c =50;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        LotStopDeleteCntrl.test();
        test.stopTest();
    }
    @isTest
    public static void lot_ser_Category_fee_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        Contract__c contract_obj = new Contract__c();
        contract_obj.Contract_Type__c = '';
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c where Account__c=:accountObj.id limit 1];
        lot.Lot_Status__c ='Complete';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
    }
    @isTest
    public static void lot_approval_test() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accountObj.id);
 //       asset__c astobj = [select id,name,lot_no__c from asset__c limit 1];
         RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: 'In-House'];
        lot__c lot =[select id,Opportunity__c,Lot_Status__c from Lot__c where RecordTypeId =: rtypes.id limit 1];
        system.debug('lot before update'+lot);
        lot.Lot_Status__c ='settled';
        lot.Pending_For_Approval__c = false;
        lot.Calculate_Settlement_By__c = '70% Rev Share';
        
        Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
        Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            
        asset_types__c ast_typ_obj1 = new asset_types__c();
        ast_typ_obj1.Default__c = true;
        insert ast_typ_obj1;
        Asset__c astobj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lot.id,category_obj.id);  
  //      Asset__c astobj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lot.id,category_obj.id,astobj.id);
        
        astobj.Sales_Order_Number__c=soobj.id;
        astobj.Sold_Price__c = 10;
        astobj.FMV_for_Settlement__c = 11;
        astobj.Asset_Stage__c ='sold';
        astobj.Lot_No__c = lot.id;
        update astobj;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        RecursiveTriggerHandler.skip_all_lot_trigger = false;
        update lot;
        system.debug('lot '+lot);
        system.debug('astobj '+astobj);
        Test.stopTest();
    }
}