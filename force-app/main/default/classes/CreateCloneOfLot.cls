public class CreateCloneOfLot {
public static Map<Id, String> recordtypemap {get;set;}
    @auraEnabled
    Public static Lot__c GetLot(Id recordID){
    
   list<Lot__c> lot= [select Id, Account__c,Contact__c ,Ship_To__c,Ship_To_Address__c,ownerId,Customer_Expectation__c,Pickup_Address__c, owner.Name, Ship_Address__c 
                     from Lot__c where Id =:recordID];
      return (! lot.isEmpty())? lot[0] : new Lot__c();
    }
   @AuraEnabled        
    public static List<String> fetchRecordTypeValues(id recordid){
       
        List<Schema.RecordTypeInfo> recordtypes = Lot__c.SObjectType.getDescribe().getRecordTypeInfos();    
        recordtypemap = new Map<Id, String>();
         lot__c lot = [select id, recordtype.developername,recordtypeid from lot__c where id =: recordid];
        recordtypemap.put(lot.recordtypeid, lot.recordtype.developername);
        for(RecordTypeInfo rt : recordtypes){
            if(rt.getName() != 'Master')
            recordtypemap.put(rt.getRecordTypeId(), rt.getName());
        }        
        return recordtypemap.values();
    }
    @AuraEnabled
    public static Id getRecTypeId(String recordTypeLabel){
        Id recid = Schema.SObjectType.Lot__c.getRecordTypeInfosByName().get(recordTypeLabel).getRecordTypeId();        
        return recid;
    }
}