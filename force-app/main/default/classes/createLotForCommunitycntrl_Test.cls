/*
Created By :Emp 1100                                              Created date  :23/12/2019
Controlled By:createLotForCommunitycntrl                          Lightning Component
Purpose :      test class of trigger AssetTriggerController     coverd 100% 
*/
@isTest 
public class createLotForCommunitycntrl_Test {
    @isTest static void createRecord(){
      Lot__c lot= TestDataFactory.CreateLot(true);
        createLotForCommunitycntrl.createRecord(lot);
        createLotForCommunitycntrl.PriorityMap();
        createLotForCommunitycntrl.PackaetypeMap();
}
    
    @isTest static void GetUSerInfo_test(){
       //createLotForCommunitycntrl.GetUSerInfo();
    }
}