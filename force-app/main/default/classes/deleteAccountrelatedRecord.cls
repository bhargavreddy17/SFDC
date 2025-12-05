global class deleteAccountrelatedRecord  implements Schedulable{
    @auraenabled
    public static void deleterelatedrecord(){

      set<id> setofaccids =new set<id>{'0012E00002OsP8hQAF','0012E000023zRsAQAU','0012E00002OvBjLQAV'};
      set<id> setofaccid =new set<id>(); 
        for(ID acclistid : setofaccids) {
            setofaccid.add(acclistid);
        }
        list<opportunity> opplist=[select id from opportunity where AccountId =:setofaccid];
        list<Lot__c> lotlist=[select id from Lot__c where Account__c =:setofaccid];
        list<Lot_Package__c> lplist=[select id from Lot_Package__c where Lot__c =:lotlist];
        list<Asset__c> assetlist=[select id from Asset__c where AccountID__c =:setofaccid];
        list<WFHRequest__c>wfhlist=[SELECT Id FROM WFHRequest__c WHERE Lot__c=:lotlist ];
        list<WFHRequestAsset__c>wfhassetlist =[SELECT Id FROM WFHRequestAsset__c where WFH_Request__c=:wfhlist];
        list<WFHRequestPackage__c> wfhpackagelist=[SELECT Id FROM WFHRequestPackage__c where WFHRequest__c=:wfhlist];
        list<Third_Party_COD__c> tplist =[SELECT Id FROM Third_Party_COD__c where Lot_No__c=:lotlist];
        
         delete wfhassetlist;
        delete wfhpackagelist;
        delete wfhlist;
        delete assetlist;
        delete tplist;
        delete lplist;       
        delete lotlist;
        RecursiveTriggerHandler.skip_all_opportunity_trigger = true;
        delete opplist;
        
    }
    global void execute(SchedulableContext scon) {
        deleteAccountrelatedRecord.deleterelatedrecord();
    }
}