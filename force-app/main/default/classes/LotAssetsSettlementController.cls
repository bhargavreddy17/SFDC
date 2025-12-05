/* Created by : Emp 1100                                    Created Date : 26/12/2019 
Covered by    : LotAssetsSettlementController_Test          Called by :Lightning componeent
Controlled By : LotAssetsSettlement
*/

public class LotAssetsSettlementController {
 @AuraEnabled
    public static List<AggregateResult> getAccounts(Id recordId) {
    
        List <AggregateResult> accList = [select count(id) AssetCount, Category_Config__r.Category__c, Category_Config__r.Subcategory__c   from Asset__c where 
                                  Lot_No__r.ID = :recordId Group By Category_Config__r.Category__c, Category_Config__r.Subcategory__c ];
        return accList;
    }
   
@AuraEnabled
    public static List<AggregateResult> getAssets(Id recordId) {
      
       List <AggregateResult> accList = [select count(id) AssetCount, Asset_Stage__c   from Asset__c where 
                                  Lot_No__r.ID = :recordId   Group By Asset_Stage__c ];
                                 
         return accList;
    }
    
    @AuraEnabled
    public static Integer  TotalNos(Id recordId) {
      AggregateResult[] groupedResults = [select count(id) AssetCount  from Asset__c where   Lot_No__r.ID = :recordId
                          Group By Lot_No__c];
        if(groupedResults.size()> 0){
            Integer sum = (Integer)groupedResults[0].get('AssetCount');
          return sum;
        }
          return 0;
    }
   
    
    @AuraEnabled
    public static List<AggregateResult> GetLotService(Id recordId) {
      List<AggregateResult> accList =[select Sum(Total_Value__c) Acc ,count(Id) ccid, Service_Type__c from Lot_Service__c 
                                        where Lot_Services__r.ID = :recordId
                                          group by Service_Type__c  ];
           return accList;
    }
    
        @AuraEnabled
    public static Decimal TotalSumofservices(Id recordId) {
       
       AggregateResult[] groupedResults = [select Sum(Total_Value__c) AssetCount  from Lot_Service__c where   
                                          Lot_Services__r.ID = :recordId    Group By Lot_Services__c];  //
        Decimal sum = (Decimal)groupedResults[0].get('AssetCount');
         system.debug('XXXX'+sum);
            return sum;
    }
    // Calculating lot services
     @AuraEnabled
    public static integer calculatetotalLotservices(Id recordId){
        system.debug('reached here');
        list<Lot_Service__c> lotserviceslist = New list<Lot_Service__c>();
        lotserviceslist =[Select Id , lot_Services__c   from Lot_Service__c 
                         where  lot_Services__r.Id = :recordId];
        Integer count = lotserviceslist.size();
        return count;
    }  
@AuraEnabled    
public static List<InitDataWrapper> getMasterItems(Id recordId) {
    
    List<InitDataWrapper> wrapperObj = new List<InitDataWrapper>(); 
    List<String> masterItemList = new List<String>();  
    Map<String, String> mapObj = new Map<String, String>();
    Decimal quoteSumcount = 0;
    double QuoteAvgUnitValue = 0.00;
    system.debug('11');
    List <AggregateResult> accLists = [select Model__r.Id modelid,  
                                       count(id) AssetCount, 
                                       AVG(FMV_for_Settlement__c) FMV_for_Settlement__c   from Asset__c where 
                                  Lot_No__r.ID = :recordId   Group By Model__r.Id ];
       set<Id> masteritemId= new set<Id>();
   for(Asset__c ase: [Select id,Model__c from Asset__c where Lot_No__c =: recordId ]){
        masteritemId.add(ase.Model__c);
    }
    
    

    Map<Id, AggregateResult> quotemap = new Map<Id, AggregateResult>();
       
      for(AggregateResult ag: [select  Master_Item__c id, 
                           sum(Quantity__c) quoteQuantity, 
                           AVG(Unit_Value_Manual__c) Avg_Unit_Value_Manual__c from Quote_Calculation__c where 
                                      Master_Item__c in  :masteritemId   Group By  Master_Item__c]){
                                      
                                      quotemap.put((Id) ag.get('id'),ag);
                                      }
    
        system.debug('33');

    for(AggregateResult accList : accLists ){ 
            system.debug('44');

     InitDataWrapper wrapperObj1 = new InitDataWrapper();    
     String ModelId = (String) accList.get('modelid');
     integer AssetCount = (integer) accList.get('AssetCount');
     double SoldAvgPrice = (double) accList.get('FMV_for_Settlement__c');
     
     system.debug('ModelId-'+ModelId);
     system.debug('AssetCount-'+AssetCount);
     system.debug('SoldAvgPrice-'+SoldAvgPrice);
    
     wrapperObj1.assetObj = ModelId;
     
            system.debug('55');

        if(quotemap.size()>0){
                system.debug('66' + quotemap.get(ModelId));
            if(quotemap.containskey(ModelId)){
            AggregateResult mstrItmResult = quotemap.get(ModelId);
            QuoteSumCount = (Decimal) mstrItmResult.get('quoteQuantity');            
            QuoteAvgUnitValue = (double) mstrItmResult.get('Avg_Unit_Value_Manual__c');
            system.debug('QuoteSumCount-'+QuoteSumCount);
            system.debug('QuoteAvgUnitValue-'+QuoteAvgUnitValue);
            }
            
        }
        
     wrapperObj1.QuoteCount = quoteSumcount;
     wrapperObj1.AssetCount = AssetCount;
     wrapperObj1.AvgSoldPrice = SoldAvgPrice ;
     wrapperObj1.AvgQuoteUnitValue = QuoteAvgUnitValue;
        
     wrapperObj.add(wrapperObj1); 
        
    }
    system.debug('mapObj--'+mapObj); 
    return wrapperObj;
    
   
    }
    
    public class InitDataWrapper{
        @AuraEnabled public String assetObj {get; set;}
        @AuraEnabled public Decimal QuoteCount {get; set;}
        @AuraEnabled public Integer AssetCount {get; set;}
        @AuraEnabled public double AvgSoldPrice {get; set;}
        @AuraEnabled public double AvgQuoteUnitValue {get; set;}
    }
}