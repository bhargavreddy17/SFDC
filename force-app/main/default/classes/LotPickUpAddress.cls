public with sharing class LotPickUpAddress {
    @AuraEnabled
    public static List<Account_Address__c> getAccoutAddress(id acc){
    list<Account_Address__c> list_acc_address=[Select id,Name,Street__c,City__c,Country__c,Full_Address__c 
                                            from Account_Address__c where Account__c=:acc];
    system.debug(list_acc_address);
     Return list_acc_address;       
    }
    @AuraEnabled(cacheable=true)
    public static List<List<sObject>> getalladdress(String searchKey,id acc){
     
        List<List<sObject>> searchResult = [FIND :searchKey
                                            IN ALL FIELDS RETURNING
                                            Account_Address__c (Id, Name, Street__c,City__c, Country__c,Full_Address__c where Account__c=:acc)];
        return searchResult;
     
    }
    
    @AuraEnabled
    public static List<lot__c> getdetails(id lotId){
        system.debug(lotId);
    list<lot__c> list_acc_address=[Select id,Name,Account__c,Pickup_Address__c 
                                            from lot__c where Id=:lotId];
    system.debug(list_acc_address);
     Return list_acc_address;       
    }
    @AuraEnabled
    public static List<lot__c> updaterec(id recid,id locid){
        list<lot__c> lotlist =new list<lot__c>();
       	lot__c lot = new lot__c();
        lot.id=recid;
        lot.Pickup_Address__c=locid;
        lotlist.add(lot);
        system.debug(lotlist);
        update lotlist;
    
     Return lotlist;       
    }
    
}