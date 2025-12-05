/*
Created By :Emp 1100                                              Created date  :\
Controlled By:createLotForCommunity                                Lightning Component
Purpose :      Helper class of lightning  createLotForCommunity     
*/

public class createLotForCommunitycntrl {
    @AuraEnabled
    public static void createRecord (Lot__c lot){
        
        try{
            
           User u= [SELECT Id, name, Contact.AccountId,contactId,contact.name, Contact.Account.Name FROM User 
                     where  Id =:UserInfo.getUSerId() AND isPortalEnabled = true limit 500];
       RecordType  Rt =[select Id from RecordType where Name = 'In-house' and SobjectType = 'Lot__c' ];
            
            if(lot != null){
                Lot__c lott = lot.clone();
                lott.RecordTypeId = Rt.Id;
                lott.Account__c =u.Contact.AccountId;
                lott.Contact__c =u.contactId;
                 insert lott;
            }
            
        } catch (Exception ex){
            
        }
    }
    @AuraEnabled 
    public static Map<String,String> PriorityMap(){
        Map<String, String> options = new Map<String, String>();
        Schema.DescribeFieldResult fieldResult = Lot__c.Priority__c.getDescribe();
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    @AuraEnabled 
    public static Map<String,String> PackaetypeMap(){
        Map<String, String> options = new Map<String, String>();
        Schema.DescribeFieldResult fieldResult = Lot__c.Package_Type__c.getDescribe();
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    @AuraEnabled
    public static  User GetUSerInfo(){
      User u= [SELECT Id, name, Contact.AccountId,contactId,contact.name, Contact.Account.Name FROM User 
                     where  Id =:UserInfo.getUSerId() AND isPortalEnabled = true limit 1];
        return u;
        
    }
}