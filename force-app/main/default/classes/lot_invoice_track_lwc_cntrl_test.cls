@isTest
public class lot_invoice_track_lwc_cntrl_test {    
    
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
            
          
            Lot__c brokkeredLot = 
                TestDataFactory_New.CreateLot(
                    true
                    , 'Brokered'
                    , accountObj, contactObj.Id
                    , null, accountAddress.Id, true);
        }
        }


    
    @isTest
    public static void get_history_test() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lotObj =[select id,name from lot__c limit 1];
        lotObj.Lot_Status__c = 'settled';
        lotobj.Invoice_Email_Recipient__c = 'abc.abc@abc.com';
        update lotobj;
        lot_invoice_track_lwc_cntrl.send_lot_invoice_wo_batch(lotobj.id);
        Lot_Financial__c lf_obj = new Lot_Financial__c();
        lf_obj.Lot_No__c = lotobj.id;
        insert lf_obj;
        test.starttest();
        lot_invoice_track_lwc_cntrl.get_history(lotobj.id);   
 //       lot_invoice_track_lwc_cntrl.send_lot_invoice(lotobj.id);
          lot_invoice_track_lwc_cntrl.send_lot_invoice_wo_batch(lotobj.id);
        lot_invoice_track_lwc_cntrl.test_method();
        
        test.stopTest();
    }
    
    @isTest
    public static void get_history_test2() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        lot__c lotObj =[select id,name from lot__c limit 1];
        lotObj.Lot_Status__c = 'settled';
        lotobj.Invoice_Email_Recipient__c = 'abc.abc@abc.com';
        lotobj.Buyout_Offer__c = 30;
        lotobj.Total_Acquisition_Cost__c= 40;
        update lotobj;
        lot_invoice_track_lwc_cntrl.send_lot_invoice_wo_batch(lotobj.id);
        Lot_Financial__c lf_obj = new Lot_Financial__c();
        lf_obj.Lot_No__c = lotobj.id;
        insert lf_obj;
        test.starttest();
  //      lot_invoice_track_lwc_cntrl.get_history(lotobj.id);   
 //       lot_invoice_track_lwc_cntrl.send_lot_invoice(lotobj.id);
          lot_invoice_track_lwc_cntrl.send_lot_invoice_wo_batch(lotobj.id);
        lot_invoice_track_lwc_cntrl.test_method();
        
        test.stopTest();
    }
    
    
}