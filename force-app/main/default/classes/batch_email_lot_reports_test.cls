@isTest
public class batch_email_lot_reports_test {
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
            lotObj1.Lot_Status__c ='settled';
            update lotObj1; //V1.0
            lotObj1.Settled_Datee__c = Date.today().addDays(-2); //V1.0
            update lotObj1; //V1.0
            lotObj1= [SELECT Id, Settled_Datee__c, Date_Settled__c, Lot_Status__c, isSettled__c
                      FROM Lot__c 
                      WHERE Id = :lotObj1.Id];
            System.debug('lotObj1'+lotObj1);
            system.debug('lotObj1'+lotObj1.Date_Settled__c);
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
            
            lotObjWithOppo.Lot_Status__c ='settled';
            update lotObjWithOppo; //V1.0
            lotObjWithOppo.Settled_Datee__c = Date.today().addDays(-2); //V1.0
            update lotObjWithOppo; //V1.0
            lotObjWithOppo= [SELECT Id, Settled_Datee__c, Date_Settled__c, Lot_Status__c, isSettled__c
                             FROM Lot__c 
                             WHERE Id = :lotObjWithOppo.Id];
            System.debug('lotObjWithOppo'+lotObjWithOppo);
            system.debug('lotObjWithOppo'+lotObjWithOppo.Date_Settled__c);
            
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
            lotObj2.Lot_Status__c = 'settled';
            update lotObj2;
            lotObj2.Settled_Datee__c= Date.today().addDays(-2); //V1.0
            update lotObj2;//V1.0
            lotObj2= [SELECT Id, Settled_Datee__c, Date_Settled__c, Lot_Status__c, isSettled__c
                      FROM Lot__c 
                      WHERE Id = :lotObj2.Id];
            System.debug('lotObj2'+lotObj2);
            system.debug('lotObj2'+lotObj2.Date_Settled__c);
            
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
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c, Lot_Status__c from Lot__c where RecordTypeId =: rtypes.id limit 1];
        system.debug('lot before update'+lot);
        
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
        system.debug('astobj '+astobj);
        Test.stopTest();

    }
    
    @isTest
    public static void lot_invoice_test_99() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];
        system.debug('lot99'+lot);
        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = 2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = 100;
        lot.Financial_Reporting__c ='Combine for Net Settlement';
        lot.Invoice_Email_Recipient__c = 'barlapradeep03@gmail.com';
       
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
       
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_98() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];
        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = 2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = 4;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
      
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_97() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];
        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = 2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = 4;
        
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
     
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_96() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.Financial_Reporting__c = 'Keep AR/AP Separate';
        update accountObj;
        lot__c lot =[select id,Opportunity__c,	Financial_Reporting__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];

        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = 2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = -100;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        	system.debug('Financial_Reporting__c'+lot.Financial_Reporting__c);
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
  @isTest
    public static void lot_invoice_test_11() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];
system.debug('lot11'+lot);
        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = 2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = -100;
        
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        system.debug('lot11.0'+lot);
        system.debug('lot11.0'+lot.Opportunity__c);
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_12() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=3;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -7;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
       
        test.stopTest();
    }
    
    @isTest
    public static void lot_invoice_test_13() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=0;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -7;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_14() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c from Lot__c where RecordTypeName__c ='Brokered' and isSettled__c!=true limit 1];
        lot.Lot_Status__c ='Settled';
        lot.isSettled__c =true;
        lot.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lot.Actual_Price_to_Downstream__c=-30;
        lot.Actual_Shipping_Charges__c=10;
        lot.Cur_Settlement_Amount__c = -7;
        lot.Internal_Brand__c = 'ITAD USA';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
       	String cronExp = '0 0 0 * * ?'; // Cron expression for scheduling (runs daily at midnight)
        batch_email_lot_reports batchJob = new batch_email_lot_reports('Initial Invoice Email'); // Adjusted for constructor parameter
        String jobId = System.schedule('TestBatchEmailLotReportsJob', cronExp, batchJob);
        test.stopTest();
    }
    @isTest
    public static void lot_invoice_test_100() {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        account accountObj =[select id from account limit 1];
        accountObj.Financial_Reporting__c = 'Keep AR/AP Separate';
        update accountObj;
        lot__c lot =[select id,Opportunity__c,	Financial_Reporting__c,Settled_Datee__c,Date_Settled__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];

        lot_service__c lot_servc_obj = new lot_service__c();
        lot_servc_obj.Service_Type__c = 'Logistics';
        lot_servc_obj.Quantity__c = 2;
        lot_servc_obj.Unit_Price__c = -2;
        lot_servc_obj.Lot_Services__c = lot.id;
        insert lot_servc_obj;
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        lot.Buyout_Offer__c = -100;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;
        	system.debug('Financial_Reporting__c'+lot.Financial_Reporting__c);
        batch_email_lot_reports batchInstance = new batch_email_lot_reports('Initial Invoice Email');
        Database.executeBatch(batchInstance, 5);
        test.stopTest();
    }

    @isTest
    public static void lotInvoiceNotice2(){
        Test.starttest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lot =[select id,Opportunity__c,Settled_Datee__c,Date_Settled__c,Next_Invoice_Email_Date__c,Lot_Status__c,isSettled__c,Buyout_Offer__c from Lot__c where RecordTypeName__c ='In-House' limit 1];
        lot.isSettled__c =true;
        lot.Lot_Status__c ='Settled';
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lot;	
        
        lot.Settled_Datee__c =Date.today().addDays(-30);
        lot.Next_Invoice_Email_Date__c=null;
        update lot;
        lot =[SELECT Id,Settled_Datee__c,Date_Settled__c,Next_Invoice_Email_Date__c from Lot__c Where Id =:lot.Id];
        
        for(Integer days: new List<Integer>{37,44,51,58}){
            lot.Settled_Datee__c =Date.today().addDays(-days);
            lot.Next_Invoice_Email_Date__c=Date.today();
        }
        update lot;
        lot =[SELECT Id,Settled_Datee__c,Date_Settled__c,Next_Invoice_Email_Date__c from Lot__c Where Id =:lot.Id];
        batch_email_lot_reports batchInstance= new batch_email_lot_reports('After 30 Days Invoice Email');
        Database.executeBatch(batchInstance ,5);
        Test.stopTest();
    }

}