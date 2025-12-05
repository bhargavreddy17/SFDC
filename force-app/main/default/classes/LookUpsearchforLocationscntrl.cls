/**  Apex class : 
 * Emp 1100                      called by : 
 * covered by ::  LookUpsearchForSOPackagecntrl_Test
 * 
 * **/

public class LookUpsearchforLocationscntrl {
@AuraEnabled
    public static List<SObJectResult> getResults(String ObjectName, String fieldName, String value, String Type
                                                ) {
       system.debug('fieldName-->>'+fieldName);
       system.debug('ObjectName-->>'+ObjectName);
       system.debug('value-->>'+value);      
        system.debug('Type-->>'+Type);                                                 
        List<SObJectResult> sObjectResultList = new List<SObJectResult>();
        for(sObject so : Database.Query('Select Id,'+fieldName+' FROM '+ObjectName+
                              ' WHERE Type__c !=  \''+Type+'\' and '+fieldName+' LIKE \'%' + value + '%\'')) {
           system.debug('soso-->>'+so);
                                  String fieldvalue = (String)so.get(fieldName);
            sObjectResultList.add(new SObjectResult(fieldvalue, so.Id));
        }
        
        return sObjectResultList;
    }
    
    public class SObJectResult {
        @AuraEnabled
        public String recName;
        @AuraEnabled
        public Id recId;
        
        public SObJectResult(String recNameTemp, Id recIdTemp) {
            recName = recNameTemp;
            recId = recIdTemp;
        }
        
        
    }
}