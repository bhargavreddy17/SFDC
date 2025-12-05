public class GetOpportunityQuoteCal {
    
    @AuraEnabled 
    public static List<Master_Item__c> getMasterItemPriceHistory(String MasterItemId){
        try{
                        Id mIId = (Id)MasterItemId;

            List<Master_Item__c > lstMasterItem = [Select Default_Disposition__c from Master_Item__c Where id =: mIId];
            
            List<Asset__c> listsofsales = new List<Asset__c>();
            List<AggregateResult> Agresult = new  List<AggregateResult>();
            
            Agresult = [select  MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Model__c =: mIId and CreatedDate >= LAST_N_DAYS:30 and Sold_Price__c > 0
                        group by Model__c];
            
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC = new  List<AggregateResult>();
            
            AgQC = [select Master_Item__c, 
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    from Quote_Calculation__c
                    where Master_Item__c =: mIId and CreatedDate >= LAST_N_DAYS:90 and ConsiderForPriceHistory__c = True
                    group by Master_Item__c ];
            
            List<Master_Item__c > listsofMI = new List<Master_Item__c>();
            Master_Item__c MI = New Master_Item__c();
            
            MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            if(Agresult != null && Agresult.size() > 0){
                MI.SO_COUNT_Price__c = (integer)Agresult[0].get('TotalPrice');
                MI.SO_MAX_Price__c = (Decimal)Agresult[0].get('priceMax');
                MI.SO_MIN_Price__c = (Decimal)Agresult[0].get('priceMIN');
                MI.SO_AVG_Price__c = (Decimal)Agresult[0].get('Avgprice');
            }
            
            if(AgQC != null && AgQC.size() > 0){
                MI.QuoteHistoryCount__c = (Integer)AgQC[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice__c = (decimal)AgQC[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice__c = (decimal)AgQC[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice__c = (decimal)AgQC[0].get('MINQuotePrice');
            }
            listsofMI.add(MI);

            for(Master_Item__c mItem :listsofMI){
                IF(mItem.SO_AVG_Price__c != null) {
                    mItem.SO_AVG_Price__c = mItem.SO_AVG_Price__c.SetScale(2);
                } else {
                    mItem.SO_AVG_Price__c = 0.00;
                }
                
                IF(mItem.SO_MAX_Price__c != null) {
                    mItem.SO_MAX_Price__c = mItem.SO_MAX_Price__c.SetScale(2);
                } else {
                    mItem.SO_MAX_Price__c = 0.00;
                }
                
                IF(mItem.SO_MIN_Price__c != null) {
                    mItem.SO_MIN_Price__c = mItem.SO_MIN_Price__c.SetScale(2);
                } else {
                    mItem.SO_MIN_Price__c = 0.00;
                }
                
                IF(mItem.SO_COUNT_Price__c != null) {
                    mItem.SO_COUNT_Price__c = mItem.SO_COUNT_Price__c.SetScale(2);
                } else {
                    mItem.SO_COUNT_Price__c = 0.00;
                }
                
                IF(mItem.QuoteHistoryAvgPrice__c != null){
                    mItem.QuoteHistoryAvgPrice__c = mItem.QuoteHistoryAvgPrice__c.SetScale(2);
                } else {
                    mItem.QuoteHistoryAvgPrice__c=0.00;
                }
                
                IF(mItem.QuoteHistoryMaxPrice__c != null){
                    mItem.QuoteHistoryMaxPrice__c = mItem.QuoteHistoryMaxPrice__c.SetScale(2);
                } else {
                    mItem.QuoteHistoryMaxPrice__c = 0.00;
                }
                
                IF(mItem.QuoteHistoryMinPrice__c != null){
                    mItem.QuoteHistoryMinPrice__c = mItem.QuoteHistoryMinPrice__c.SetScale(2);
                }else {
                    mItem.QuoteHistoryMinPrice__c = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount__c != null){
                    mItem.QuoteHistoryCount__c = mItem.QuoteHistoryCount__c.SetScale(2);
                }else {
                    mItem.QuoteHistoryCount__c = 0.00;
                }
            }
            
            return listsofMI;
        }
        
        catch(DmlException e) {
            //get DML exception message
            throw new AuraHandledException(e.getMessage());
        }catch(Exception e){
            system.debug('avgPrice-'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
    }
    
    @AuraEnabled 
    public static List<Master_Item_SKU__c> getMISKUPriceHistory(String MasterItemSKUId){
        try{
            Integer listresult;
            Id mIId = (Id)MasterItemSKUId;
//            List<Master_Item__c > lstMasterItem = [Select Default_Disposition__c from Master_Item__c Where id =: mIId];
            
            List<Asset__c> listsofsales = new List<Asset__c>();
            List<AggregateResult> Agresult = new  List<AggregateResult>();
            
            Agresult = [select MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Master_Item_SKU__c =: mIId and CreatedDate >= LAST_N_DAYS:90 and Sold_Price__c > 0
                        group by Master_Item_SKU__c];
            
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC = new  List<AggregateResult>();
            
            AgQC = [select  
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    from Quote_Calculation__c
                    where Master_Item_SKU__c =: mIId and CreatedDate >= LAST_N_DAYS:90 and ConsiderForPriceHistory__c = True
                    group by Master_Item_SKU__c ];
            
            List<Master_Item_SKU__c > listsofMISKU = new List<Master_Item_SKU__c>();
            Master_Item_SKU__c MI = New Master_Item_SKU__c();
            
                       
            //MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            if(Agresult != null && Agresult.size() > 0){
                MI.SOCountPrice__c = (integer)Agresult[0].get('TotalPrice');
                MI.SOMaxPrice__c = (Decimal)Agresult[0].get('priceMax');
                MI.SOMinPrice__c = (Decimal)Agresult[0].get('priceMIN');
                MI.SOAvgPrice__c = (Decimal)Agresult[0].get('Avgprice');
            }
            
            if(AgQC != null && AgQC.size() > 0){
                MI.QuoteHistoryCount__c = (Integer)AgQC[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice__c = (decimal)AgQC[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice__c = (decimal)AgQC[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice__c = (decimal)AgQC[0].get('MINQuotePrice');
            }
            
            listsofMISKU.add(MI);

            for(Master_Item_SKU__c mItem :listsofMISKU){
                
                IF(mItem.SOAvgPrice__c != null) {
                    mItem.SOAvgPrice__c = mItem.SOAvgPrice__c.SetScale(2);
                } else { mItem.SOAvgPrice__c = 0.00; }
                
                IF(mItem.SOMaxPrice__c != null) { mItem.SOMaxPrice__c = mItem.SOMaxPrice__c.SetScale(2);  } else { mItem.SOMaxPrice__c = 0.00; }
                
                IF(mItem.SOMinPrice__c != null) { mItem.SOMinPrice__c = mItem.SOMinPrice__c.SetScale(2); } else { mItem.SOMinPrice__c = 0.00;   }
                
                IF(mItem.SOCountPrice__c != null) { mItem.SOCountPrice__c = mItem.SOCountPrice__c.SetScale(2); } else { mItem.SOCountPrice__c = 0.00; }
                
                IF(mItem.QuoteHistoryAvgPrice__c != null){ mItem.QuoteHistoryAvgPrice__c = mItem.QuoteHistoryAvgPrice__c.SetScale(2);   } else {  mItem.QuoteHistoryAvgPrice__c=0.00;              }
                
                IF(mItem.QuoteHistoryMaxPrice__c != null){   mItem.QuoteHistoryMaxPrice__c = mItem.QuoteHistoryMaxPrice__c.SetScale(2);
                } else { mItem.QuoteHistoryMaxPrice__c = 0.00;  }
                
                IF(mItem.QuoteHistoryMinPrice__c != null){                     mItem.QuoteHistoryMinPrice__c = mItem.QuoteHistoryMinPrice__c.SetScale(2);                 }else {
                    mItem.QuoteHistoryMinPrice__c = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount__c != null){  mItem.QuoteHistoryCount__c = mItem.QuoteHistoryCount__c.SetScale(2);                 }else {
                    mItem.QuoteHistoryCount__c = 0.00;
                }
            }
            return listsofMISKU;
        }
        
        catch(DmlException e) {
            //get DML exception message
            throw new AuraHandledException(e.getMessage());
        }catch(Exception e){
            system.debug('avgPrice-'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
    } 
    
    
}