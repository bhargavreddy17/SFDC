@isTest
public class lot_Settle_cntrl_test {
    @isTest
    public static void test_method(){
  /*      
    Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
    Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
    Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
    Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
    Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                  ,accountObj, contactObj.Id
                                                  , location.Id, accountAddress.Id, false);
  */
        
    
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
             
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        con.email = 'vishal.shrotriya.1819@gmail.com';
        insert con;
        
        Location__c location = new Location__c();
        location.Name = 'Test1';  
        location.Type__c = 'Warehouse';
        location.Default_Shipping__c  = true;
        insert location;
       
        Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Testing';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Pickup';
        insert accadd;
      
         Profile p = [select Id from profile where Name = 'System Administrator'];        
        User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
        RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true and Name = 'In-house' limit 1];
        
        Lot__c lot = new Lot__c();
        lot.RecordTypeId = rtypes.Id;
        //lot.RecordTypeId = '0122E000001A1pnQAC';        
        lot.Sales_Rep__c = userInfo1.id;
        

        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        lot.Estimated_No_of_Assets__c = 2;
        lot.Lot_Value__c = 1000;
        lot.Estimated_Shipping_Charges__c =100;
        lot.Pickup_Address__c = accadd.id;
        insert lot;
        
        string lot_status = 'Settled';
        boolean send_email = true;
        boolean lot_setle = true;
        
        lot_Settle_cntrl.savedetails(lot.id,lot_status,send_email,lot_setle);
        lot_Settle_cntrl.get_lot_detail(lot.id);
        lot_Settle_cntrl.update_lot_recipient('abc.abc@abc.com',lot.id);
        lot_Settle_cntrl.lotdetails(lot.id);
        
    }
    
   
}