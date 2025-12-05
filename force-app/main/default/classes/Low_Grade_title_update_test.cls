@istest
public class Low_Grade_title_update_test {
    @istest
    public static void test_method(){
        Low_Grade_Title_Keywords__c lgtobj = new Low_Grade_Title_Keywords__c();
        lgtobj.Name = 'Test';
        lgtobj.Type__c = 'Contains';
        insert lgtobj;
        
        Low_Grade_Title_Keywords__c lgtobj1 = new Low_Grade_Title_Keywords__c();
        lgtobj1.Name = 'Testing';
        lgtobj1.Type__c = 'Equals';
        insert lgtobj1;
        
        Account acc = new Account();
        acc.Name = 'TestDean'; 
        acc.Type = 'Upstream'; 
        insert acc;
        
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        con.Title = 'Test dev';
        con.Email = 'firstemail11@abc.com';
        insert con;
        
        Contact con1 = new Contact();
        con1.LastName = 'Testing1';
        con1.AccountId = acc.Id;
        con1.Title = 'Testing';
        con1.Email = 'firstemail12@abc.com';
        insert con1;
        
        Contact con2 = new Contact();
        con2.LastName = 'Testing12';
        con2.AccountId = acc.Id;
        con2.Title = 'Testing1234';
        con2.Email = 'firstemail@abc.com';
        insert con2;
        
        con2.Title = 'Testing';
        RecursiveTriggerHandler.isFirstTime = true;
        update con2;
        Low_Grade_Title_Update.test();
        
        
    }
    
    
    
}