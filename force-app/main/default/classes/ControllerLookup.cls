public with sharing class ControllerLookup {
    
    @AuraEnabled
    public static List<sObject> searchRecord(String objectAPIName, String fieldAPIName, 
                                             List<String> moreFields, String searchText,
                                             Integer recordLimit, string RecordIDSO, string recordfrom)
    {
        
        List<sObject> objectList =  new List<sObject>();
        List<sObject> LotList =  new List<sObject>();
        if(objectAPIName =='Lot_Package__c '){
            searchText= '\'' + String.escapeSingleQuotes(searchText.trim()) + '%\'';
        } else{
            searchText= '\'%' + String.escapeSingleQuotes(searchText.trim()) + '%\'';
        }
        
        
        String soqlQuery = 'SELECT Id, Name';
        if(!moreFields.isEmpty()){
            soqlQuery = soqlQuery + ',' + String.join(moreFields, ',') ;
        }
        
        if (objectAPIName =='Lot__c' && recordfrom==''){
            soqlQuery = 'select Id , Name FROM Lot__c where (Lot_Status__c =\'Received\' OR Lot_Status__c =\'Audit\') AND ' +  
                + fieldAPIName +' LIKE '+ searchText + ' LIMIT '+ recordLimit;
            objectList = Database.query(soqlQuery);
            return objectList;  
        }
        
        else if (objectAPIName =='Lot__c' && recordfrom=='community' ){
            soqlQuery = 'select Id , Name FROM Lot__c where (Lot_Status__c =\'Pending\' OR Lot_Status__c =\'Requested\') AND ' +  
                + fieldAPIName +' LIKE '+ searchText + ' LIMIT '+ recordLimit;
            system.debug(soqlQuery);
            objectList = Database.query(soqlQuery);
            return objectList;  
        }
        
        else if (objectAPIName =='Location__c'){  
            soqlQuery = soqlQuery + ' FROM ' + objectAPIName + '    where '
                + fieldAPIName +'   LIKE   '+ searchText + '  LIMIT   '+ recordLimit;
            objectList = Database.query(soqlQuery);
            return objectList;  
        }  
         else if (objectAPIName =='Lot_Package__c'){  
            soqlQuery = soqlQuery + ' FROM ' + objectAPIName + '    where Status__c != \'Completed\'   AND  '
                + fieldAPIName +'   LIKE   '+ searchText + ' order by ' + fieldAPIName + '  LIMIT   '+ recordLimit;
            objectList = Database.query(soqlQuery);
             System.debug(soqlQuery);
            return objectList;  
        }  
            else{
            soqlQuery = soqlQuery + ' FROM ' + objectAPIName + ' WHERE ' + 
                + fieldAPIName +' LIKE '+ searchText + 'OR Name LIKE'+ searchText +' LIMIT '+ recordLimit;
            objectList = Database.query(soqlQuery);
            system.debug('objectList111-----'+objectAPIName);
            system.debug('objectList111-----'+soqlQuery);
            system.debug('objectList111-----'+objectList);
            return objectList;
        }
    }
    
 
}