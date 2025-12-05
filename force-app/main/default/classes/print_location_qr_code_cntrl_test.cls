@istest
public class print_location_qr_code_cntrl_test {
     @isTest static void locations(){
		Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
         print_location_qr_code_cntrl.test();
     }
}