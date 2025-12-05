public class DisplayLotPackageUnderLotCntrl {
   //ddede
@AuraEnabled
    public static List<Lot_Package__c> getAssets(Id recordId) {
      List<Lot_Package__c>  Lplist;
       Lplist = [select  Id , Name , Status__c  from Lot_Package__c 
                                        where Lot__r.Id =:recordId];
          
        
         return Lplist;
    }
    
    @AuraEnabled
    public static Integer  TotalNos(Id recordId) {
      AggregateResult[] groupedResults = [select count(id) AssetCount  from Lot_Package__c where   Lot__r.ID = :recordId
                         ];
          Integer sum = (Integer)groupedResults[0].get('AssetCount');
          return sum;
    }
   
    
   
}