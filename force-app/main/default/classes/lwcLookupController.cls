public with sharing class lwcLookupController {
    @AuraEnabled(cacheable=true)
    public static lookupReturnResult fetchRecords(
        String ObjectName,
        String search_text,
        String mainfield,
        String addition_dislay_fields,
        String search_fields,
        Integer return_records
    ) {
        String firstRecordId;
        List<Records> recordsList = new List<Records>();
        lookupReturnResult returnResult = new lookupReturnResult();
        
        
        try {
            String query = 'SELECT Id, ';    
            if(ObjectName !=''){
                
                
                
                query += mainfield + ', ';
                query += addition_dislay_fields;
                query += ' FROM ' + objectName;
                query += +' WHERE (';
                List<String> lstsearchfield = search_fields.split(',');
                integer fieldcounter = 1;
                for (String searchfield : lstsearchfield) {
                    if (
                        searchfield == 'Id' &&
                        String.escapeSingleQuotes(search_text.trim()).length() != 15 &&
                        String.escapeSingleQuotes(search_text.trim()).length() != 18
                    ) {
                        fieldcounter++;
                        continue;
                    }
                    if (searchfield == 'Id') {
                        query +=
                            searchfield +
                            ' = ' +
                            '\'' +
                            String.escapeSingleQuotes(search_text.trim()) +
                            '\'';
                    } else {
                        id user_id = UserInfo.getProfileId();
                        List<Profile> PROFILE = [Select Name from Profile where Id = :user_id];
                        String MyProflieName = PROFILE[0].Name;
                        
                        
                        if(ObjectName =='Lot__c' && searchfield =='Lot_Status__c'){
                            string local_query =  query.Substring(0,query.length()-3);
                            query =local_query +' And ';
                            query +=
                                searchfield +
                                ' = ' +
                                '\'' +
                                +'Pending'+
                                '\'';
                        }
                        //    else if(ObjectName =='Master_Item__c'){
                        //    string local_query =  query.Substring(0,query.length()-3);
                        //    query =local_query +' And ';
                        //        query += 'Default_Disposition__c' +' = ' +'\'' + +'Razor Generated'+'\'';
                        //    }
                        else{
                            query +=
                                searchfield +
                                ' LIKE ' +
                                '\'%' +
                                String.escapeSingleQuotes(search_text.trim()) +
                                '%\'';
                        }
                    }
                    if (fieldcounter != lstsearchfield.size()) {
                        query += ' OR ';
                    }
                    
                    fieldcounter++;
                }
                
                query += ') LIMIT ' + return_records;
            }else{
                id object_id = search_text;      
                String sObjName = object_id.getSObjectType().getDescribe().getName(); 
                
                query += ' Name FROM ' + sObjName;
                query += ' WHERE Id=';
                query += '\''+object_id+'\'';
                
                query += ' LIMIT ' + return_records;      
            }  
            system.debug(query);
            System.debug(Database.query(query));
            Boolean firstRecord = true;
            
            for (SObject s : Database.query(query)) {
                Records record = new Records();
                record.Id = String.valueOf(s.get('id'));
                record.val = String.valueOf(s.get(mainfield));
                List<String> lstdisplayfield = addition_dislay_fields.split(',');
                string strdisplay = '';
                integer fielddisplaycounter = 1;
                if(ObjectName !=''){
                    
                    
                    for (String displayfield : lstdisplayfield) {
                        strdisplay += String.valueOf(s.get(displayfield));
                        if (fielddisplaycounter != lstdisplayfield.size()) {
                            strdisplay += ' | ';
                        }
                        fielddisplaycounter++;
                    }
                }
                record.firstRecSelect = firstRecord;
                if (firstRecord) {
                    firstRecordId = record.Id;
                    record.firstRecOptionClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta slds-has-focus';
                } else {
                    record.firstRecOptionClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta';
                }
                firstRecord = false;
                record.displayfields = strdisplay;
                recordsList.add(record);
            }
        } catch (Exception err) {
            throw new AuraHandledException(err.getMessage());
        }
        
        returnResult.Records = recordsList;
        returnResult.firstRecordId =firstRecordId;
        
        return returnResult;
    }
    
    public class lookupReturnResult {
        @AuraEnabled public String firstRecordId { get; set; }
        @AuraEnabled public List<Records> Records{get; set;}
        
    }
    
    public class Records {
        @AuraEnabled
        public String id { get; set; }
        @AuraEnabled
        public String val { get; set; }
        @AuraEnabled
        public String displayfields { get; set; }
        @AuraEnabled
        public Boolean firstRecSelect { get; set; }
        @AuraEnabled
        public String firstRecOptionClass { get; set; }
    }
}