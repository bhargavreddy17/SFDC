public with sharing class changeparentlocation {
    public changeparentlocation() {

    }
    @AuraEnabled
    public static void update_parent_location(id locid,id parentid){
    list<Location__c> loclist = new list<Location__c>();

    Location__c loc = new Location__c();
    loc.Parent_Location__c =parentid;
    loc.id = locid;

    loclist.add(loc);
    update loclist;
    }   
}