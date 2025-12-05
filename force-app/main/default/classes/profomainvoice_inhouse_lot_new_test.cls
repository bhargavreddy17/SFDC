@isTest
public class profomainvoice_inhouse_lot_new_test {   
    
    @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName3 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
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
        User u4 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing3', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
        
        System.runAs(u1) {
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            
        }
        
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            test.stopTest();  
        }
        
        System.runAs(u4) {
            account accountObj =[select id from account limit 1];
            contact contactObj=[select id from contact limit 1];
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
        
    }
    @isTest static void generate_sku_Asset_test(){
        Test.StartTest(); 
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        Sales_Order__c soobj = [select id,name,Type__c from Sales_Order__c where Type__c = 'Resale'];
        ApexPages.StandardController sc = new ApexPages.StandardController(soobj);
        Sales_order_invoice_controller  obj = new Sales_order_invoice_controller(sc);
        RecordType rtypes = [Select Name
                             , Id 
                             From RecordType 
                             where sObjectType='Lot__c' 
                             and isActive=true 
                             and Name ='In-house'];
        lot__c lotObj = [select id from lot__c where RecordTypeId =:rtypes.id limit 1]; 
         lotObj.Lot_Status__c ='Settled';
        lotObj.isSettled__c =true;
        lotObj.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lotObj.Actual_Price_to_Downstream__c=3;
        lotObj.Actual_Shipping_Charges__c=10;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lotObj;
        ApexPages.StandardController sc1 = new ApexPages.StandardController(lotObj);
        Profomainvoice_inhouse_lot_new_cntrl obj1 = new Profomainvoice_inhouse_lot_new_cntrl(sc1);
        RecordType rtypes1 = [Select Name
                              , Id 
                              From RecordType 
                              where sObjectType='Lot__c' 
                              and isActive=true 
                              and Name ='Brokered'];
        profomainvoice_inhouse_lot_new_cntrl.test();
        lot__c lotObj1 = [select id from lot__c where RecordTypeId =:rtypes.id limit 1]; 
        ApexPages.StandardController sc2 = new ApexPages.StandardController(lotObj1);
        ProformaInvoice_Brokered_Lot_cntrl obj2 = new ProformaInvoice_Brokered_Lot_cntrl(sc2);
        
        Test.StopTest();
    }
     @isTest static void generate_sku_Asset_test1(){
        Test.StartTest(); 
         Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        RecordType rtypes = [Select Name
                             , Id 
                             From RecordType 
                             where sObjectType='Lot__c' 
                             and isActive=true 
                             and Name ='In-house'];
        lot__c lotObj1 = [select id from lot__c where RecordTypeId =:rtypes.id limit 1]; 
         lotObj1.Lot_Status__c ='Settled';
        lotObj1.isSettled__c =true;
        lotObj1.Secondary_Shipping_Vendor_Actual_Charges__c=2;
        lotObj1.Actual_Price_to_Downstream__c=3;
        lotObj1.Actual_Shipping_Charges__c=10;
        RecursiveTriggerHandler.set_of_new_lot_after_update.clear();
        update lotObj1;
        ApexPages.StandardController sc2 = new ApexPages.StandardController(lotObj1);
        Profomainvoice_inhouse_lot_new_cntrl obj1 = new Profomainvoice_inhouse_lot_new_cntrl(sc2);
        
        Test.StopTest();
    }


}