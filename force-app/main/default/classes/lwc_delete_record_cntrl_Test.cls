@istest
public class lwc_delete_record_cntrl_Test {
      @istest static void ThirdPartyCODVfPageController_new(){
		Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
          lwc_delete_record_cntrl.deleted_record('Account',accountObj.id);
          lwc_delete_record_cntrl.save_and_delete('Account',accountObj.id,accountObj.Name,'0052E00000LxBb3QAF',system.now(),'abc');
      }
}