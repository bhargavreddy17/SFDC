@istest
public class lwccreateoppfromcontactCntrl_test {
@istest
    public static void lotlwc(){
        account acc =new account();
        acc.name='lwc test';
        acc.type='upstream';
        insert acc;
        
        Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Account Address';
        accadd.Account__c = acc.id;
        accadd.Type__c = 'Shipping'; 
            insert accadd;
        
        lwccreateoppfromcontactCntrl.loadcontactdetail(acc.id);
        lwccreateoppfromcontactCntrl.getAccoutAddress(accadd.id);
        lwccreateoppfromcontactCntrl.get_owner_value();
        lwccreateoppfromcontactCntrl.get_loggedin_user();
    }
}