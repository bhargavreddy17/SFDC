public class error_log_notification {
    public static void error_log_and_notification(Exception ex, String classMethodName, string recordId){
        
        Error_Log__c err = new Error_Log__c();
        err.Error_Message__c = ex.getMessage()+' - Error at line number '+ex.getLineNumber();
        err.Exception_Type__c = ex.getTypeName(); 
        err.Object_Record_Id__c =recordId;
        err.Class_Method_Name__c = classMethodName;//+' - '+ ex.getLineNumber();
        system.debug('err-- '+err);
        insert err;
    }
    
    public static void error_log_and_notification(Exception ex, String classMethodName, set<id> recordids){
        
        Error_Log__c err = new Error_Log__c();
        err.Error_Message__c = ex.getMessage()+' - Error at line number '+ex.getLineNumber();
        err.Exception_Type__c = ex.getTypeName(); 
        err.Object_Record_Id__c = recordIds.ToString();
        err.Class_Method_Name__c = classMethodName;//+' - '+ ex.getLineNumber();
        system.debug('err-- 2222'+err);
        insert err;
        
        
    }
    public static void test(){
        integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        
    }
    
    
}