@istest
public class delete_error_log_test {
    
    @isTest static void Delete_process_for_asset_test(){
        Error_Log__c err = new Error_Log__c();
        err.Error_Message__c = ' - Error at line number ';
        err.Exception_Type__c = ' - Error at line number ';
       // err.Object_Record_Id__c =recordId;
        err.Class_Method_Name__c = ' - Error at line number ';
        system.debug('err-- '+err);
        insert err;
       //   Database.executeBatch(new delete_error_log(),1);
         delete_error_log myScheduledInstance = new delete_error_log();
        myScheduledInstance.execute(null);
    }
}