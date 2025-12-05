@isTest
public class send_lot_invoice_lwc_cntrl_test {
    
    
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
    public static void send_lot_invoice_test() {
        test.starttest();  
      lot__c lotobj = [select id,name from lot__c limit 1];
      lotobj.Invoice_Email_Recipient__c = 'abc.abc@abc.com';
        lotobj.Lot_Status__c = 'Settled';
        update lotobj;
        send_lot_invoice_lwc_cntrl.send_lot_invoice(lotobj.id);
        test.stopTest();
    }

}