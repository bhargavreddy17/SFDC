/* Created by : 1095 emp
Created Date : 08/01/2020
Covered by : ControllerLookup
Called by : WelcomeUser 100%*/
@istest
public class ControllerLookup_Test {

   public static testmethod void searchRecordTest(){
       list<string>  liststring = new list<string>();
       liststring.add('Industry');
       integer acd = 1;
       controllerLookup.searchRecord('Account', 'Name', liststring, 'Acc 1', acd,'s','');
    }
    
    public static testmethod void searchRecordTest1(){
        list<string>  liststring = new list<string>();
        liststring.add('Industry');
        integer acd = 1;
        controllerLookup.searchRecord('Lot__c', 'Priority__c', liststring, 'High', acd,'frfr','');
        controllerLookup.searchRecord('Lot__c', 'Priority__c', liststring, 'High', acd,'frfr','community');
    }
     public static testmethod void searchRecordTest2(){
        list<string>  liststring = new list<string>();
        liststring.add('Default_Shipping__c ');
        integer acd = 1;
        controllerLookup.searchRecord('Location__c', 'Name', liststring, 'High', acd,'frfr','');
    }
}