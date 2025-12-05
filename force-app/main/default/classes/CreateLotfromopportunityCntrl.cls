/**
 * Apex class:                    Purpose : 
 * Controlled by:        called by:  
 * **/

public class CreateLotfromopportunityCntrl {
  public static Map<Id, String> recordtypemap {get;set;}
    @auraEnabled
    Public static opportunity GetOpportunity(Id recordID){
    
   list<opportunity> opp= [select Id, accountId,Primary_Contact__c ,ownerId, owner.Name, Amount  
                     from opportunity where Id =:recordID];
      return (! opp.isEmpty())? opp[0] : new opportunity();
    }
   @AuraEnabled        
    public static List<String> fetchRecordTypeValues(){
        List<Schema.RecordTypeInfo> recordtypes = Lot__c.SObjectType.getDescribe().getRecordTypeInfos();    
        recordtypemap = new Map<Id, String>();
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