public class OppQuoteCalcCntrl {
    
    @AuraEnabled 
    public static List<Master_Item__c> getMasterItemPriceHistory(String MasterItemId){
        try{
            Id mIId = (Id)MasterItemId;
            system.debug('mIId-->'+mIId);
            
            List<Master_Item__c > lstMasterItem = [Select Default_Disposition__c, Category_Config__c,Category_Config__r.Name from Master_Item__c Where id =: mIId];
            system.debug('11');
            system.debug('masteritem--'+lstMasterItem[0].Category_Config__r.Name);
            system.debug('12');
           List<Asset__c> listsofsales = new List<Asset__c>();
            
           // 30 Days
            
           List<AggregateResult> Agresult = new  List<AggregateResult>();
            
            Agresult = [select Model__c,  MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Model__c =: mIId and Date_Soldd__c >= LAST_N_DAYS:30 and Sold_Price__c > 0
                        group by Model__c];
            system.debug('Agresult-->'+Agresult);
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC = new  List<AggregateResult>();
            
            AgQC = [select Master_Item__c, 
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice
                   
                    from Quote_Calculation__c
                    where Master_Item__c =: mIId and CreatedDate >= LAST_N_DAYS:30 and ConsiderForPriceHistory__c = True
                    group by Master_Item__c ];
             system.debug('AgQC-->'+AgQC);
            List<Master_Item__c > listsofMI = new List<Master_Item__c>();
            Master_Item__c MI = New Master_Item__c();
           // system.debug('name'+(string)lstMasterItem[0].get('Category_Config__r.Name'));
           
            MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            MI.Category_Config__c = (string)lstMasterItem[0].get('Category_Config__c');
          MI.Category_ConfigName__c = lstMasterItem[0].Category_Config__r.Name;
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
            if(listsofMI.size()>0){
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
            }
            system.debug('seeing what return ' + listsofMI);
            
            
            // 60 Days
            List<AggregateResult> Agresult60 = new  List<AggregateResult>();
            
            Agresult60 = [select Model__c,  MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Model__c =: mIId and Date_Soldd__c >= LAST_N_DAYS:60 and Sold_Price__c > 0
                        group by Model__c];
            system.debug('Agresult-->'+Agresult60);
            List<Quote_Calculation__c > lstQuoteCalculation60 = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC60 = new  List<AggregateResult>();
            
            AgQC60 = [select Master_Item__c, 
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice
                   
                    from Quote_Calculation__c
                    where Master_Item__c =: mIId and CreatedDate >= LAST_N_DAYS:60 and ConsiderForPriceHistory__c = True
                    group by Master_Item__c ];
            system.debug('AgQC60-->'+AgQC60);
        //    List<Master_Item__c > listsofMI60 = new List<Master_Item__c>();
            Master_Item__c MI60 = New Master_Item__c();
           // system.debug('name'+(string)lstMasterItem[0].get('Category_Config__r.Name'));
           
          //  MI60.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
          //  MI60.Category_Config__c = (string)lstMasterItem[0].get('Category_Config__c');
          //  MI60.Category_ConfigName__c = lstMasterItem[0].Category_Config__r.Name;
            if(Agresult60 != null && Agresult60.size() > 0){
                MI.Count_60__c = (integer)Agresult60[0].get('TotalPrice');
                MI.Maximum_Price_60__c = (Decimal)Agresult60[0].get('priceMax');
                MI.Minimum_Price_60__c = (Decimal)Agresult60[0].get('priceMIN');
                MI.Average_Price_60__c = (Decimal)Agresult60[0].get('Avgprice');
            }
            
            if(AgQC60 != null && AgQC60.size() > 0){
                MI.Count_Quote_History_60__c = (Integer)AgQC60[0].get('CountQuotes');
                MI.Average_Price_Quote_History_60__c = (decimal)AgQC60[0].get('AvgQuotePrice');
                MI.Max_Price_Quote_History_60__c = (decimal)AgQC60[0].get('MaxQuotePrice');
                MI.Min_Price_Quote_History_60__c = (decimal)AgQC60[0].get('MINQuotePrice');
            }
          
            if(listsofMI.size()>0){
            for(Master_Item__c mItem :listsofMI){
                IF(mItem.Average_Price_60__c != null) {
                    mItem.Average_Price_60__c = mItem.Average_Price_60__c.SetScale(2);
                } else {
                    mItem.Average_Price_60__c = 0.00;
                }
                
                IF(mItem.Maximum_Price_60__c != null) {
                    mItem.Maximum_Price_60__c = mItem.Maximum_Price_60__c.SetScale(2);
                } else {
                    mItem.Maximum_Price_60__c = 0.00;
                }
                
                IF(mItem.Minimum_Price_60__c != null) {
                    mItem.Minimum_Price_60__c = mItem.Minimum_Price_60__c.SetScale(2);
                } else {
                    mItem.Minimum_Price_60__c = 0.00;
                }
                
                IF(mItem.Count_60__c != null) {
                    mItem.Count_60__c = mItem.Count_60__c.SetScale(2);
                } else {
                    mItem.Count_60__c = 0.00;
                }
                
                IF(mItem.Average_Price_Quote_History_60__c != null){
                    mItem.Average_Price_Quote_History_60__c = mItem.Average_Price_Quote_History_60__c.SetScale(2);
                } else {
                    mItem.Average_Price_Quote_History_60__c=0.00;
                }
                
                IF(mItem.Max_Price_Quote_History_60__c != null){
                    mItem.Max_Price_Quote_History_60__c = mItem.Max_Price_Quote_History_60__c.SetScale(2);
                } else {
                    mItem.Max_Price_Quote_History_60__c = 0.00;
                }
                
                IF(mItem.Min_Price_Quote_History_60__c != null){
                    mItem.Min_Price_Quote_History_60__c = mItem.Min_Price_Quote_History_60__c.SetScale(2);
                }else {
                    mItem.Min_Price_Quote_History_60__c = 0.00;
                }
                
                IF(mItem.Count_Quote_History_60__c != null){
                    mItem.Count_Quote_History_60__c = mItem.Count_Quote_History_60__c.SetScale(2);
                }else {
                    mItem.Count_Quote_History_60__c = 0.00;
                }
            }
            }
          //  listsofMI.add(listsofMI60);
            // 90 Days
            
             List<AggregateResult> Agresult90 = new  List<AggregateResult>();
            
            Agresult90 = [select Model__c,  MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Model__c =: mIId and Date_Soldd__c >= LAST_N_DAYS:90 and Sold_Price__c > 0
                        group by Model__c];
            system.debug('Agresult-->'+Agresult90);
            List<Quote_Calculation__c > lstQuoteCalculation90 = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC90 = new  List<AggregateResult>();
            
            AgQC90 = [select Master_Item__c, 
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice
                   
                    from Quote_Calculation__c
                    where Master_Item__c =: mIId and CreatedDate >= LAST_N_DAYS:90 and ConsiderForPriceHistory__c = True
                    group by Master_Item__c ];
            system.debug('AgQC90-->'+AgQC90);
        //    List<Master_Item__c > listsofMI60 = new List<Master_Item__c>();
            Master_Item__c MI90 = New Master_Item__c();
           // system.debug('name'+(string)lstMasterItem[0].get('Category_Config__r.Name'));
           
         //   MI90.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
         //   MI90.Category_Config__c = (string)lstMasterItem[0].get('Category_Config__c');
         //   MI90.Category_ConfigName__c = lstMasterItem[0].Category_Config__r.Name;
            if(Agresult90 != null && Agresult90.size() > 0){
                MI.Count_90__c = (integer)Agresult90[0].get('TotalPrice');
                MI.Maximum_Price_90__c = (Decimal)Agresult90[0].get('priceMax');
                MI.Minimum_Price_90__c = (Decimal)Agresult90[0].get('priceMIN');
                MI.Average_Price_90__c = (Decimal)Agresult90[0].get('Avgprice');
            }
            
            if(AgQC90 != null && AgQC90.size() > 0){
                MI.Count_Quote_History_90__c = (Integer)AgQC90[0].get('CountQuotes');
                MI.Average_Price_Quote_History_90__c = (decimal)AgQC90[0].get('AvgQuotePrice');
                MI.Max_Price_Quote_History_90__c = (decimal)AgQC90[0].get('MaxQuotePrice');
                MI.Min_Price_Quote_History_90__c = (decimal)AgQC90[0].get('MINQuotePrice');
            }
            system.debug('MI90'+MI90);
          //  listsofMI.add(MI90);
            if(listsofMI.size()>0){
            for(Master_Item__c mItem :listsofMI){
                system.debug('mItem.Average_Price_90__c'+mItem.Average_Price_90__c);
                IF(mItem.Average_Price_90__c != null) {
                    mItem.Average_Price_90__c = mItem.Average_Price_90__c.SetScale(2);
                } else {
                    mItem.Average_Price_90__c = 0.00;
                }
                
                IF(mItem.Maximum_Price_90__c != null) {
                    mItem.Maximum_Price_90__c = mItem.Maximum_Price_90__c.SetScale(2);
                } else {
                    mItem.Maximum_Price_90__c = 0.00;
                }
                system.debug('mItem.Minimum_Price_90__c'+mItem.Minimum_Price_90__c); 
                IF(mItem.Minimum_Price_90__c != null) {
                    mItem.Minimum_Price_90__c = mItem.Minimum_Price_90__c.SetScale(2);
                    system.debug('mItem.Minimum_Price_90__c'+mItem.Minimum_Price_90__c);
                } else {
                    mItem.Minimum_Price_90__c = 0.00;
                }
                
                IF(mItem.Count_90__c != null) {
                    mItem.Count_90__c = mItem.Count_90__c.SetScale(2);
                } else {
                    mItem.Count_90__c = 0.00;
                }
                
                IF(mItem.Average_Price_Quote_History_90__c != null){
                    mItem.Average_Price_Quote_History_90__c = mItem.Average_Price_Quote_History_90__c.SetScale(2);
                } else {
                    mItem.Average_Price_Quote_History_90__c=0.00;
                }
                
                IF(mItem.Max_Price_Quote_History_90__c != null){
                    mItem.Max_Price_Quote_History_90__c = mItem.Max_Price_Quote_History_90__c.SetScale(2);
                } else {
                    mItem.Max_Price_Quote_History_90__c = 0.00;
                }
                
                IF(mItem.Min_Price_Quote_History_90__c != null){
                    mItem.Min_Price_Quote_History_90__c = mItem.Min_Price_Quote_History_90__c.SetScale(2);
                }else {
                    mItem.Min_Price_Quote_History_90__c = 0.00;
                }
                
                IF(mItem.Count_Quote_History_90__c != null){
                    mItem.Count_Quote_History_90__c = mItem.Count_Quote_History_90__c.SetScale(2);
                }else {
                    mItem.Count_Quote_History_90__c = 0.00;
                }
            }
            }
            //12 Months
               List<AggregateResult> Agresult12 = new  List<AggregateResult>();
            
            Agresult12 = [select Model__c,  MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                        AVG(Sold_Price__c) Avgprice 
                        from Asset__c
                        where Model__c =: mIId and Date_Soldd__c >= LAST_N_DAYS:365 and Sold_Price__c > 0
                        group by Model__c];
            system.debug('Agresult-->'+Agresult12);
            List<Quote_Calculation__c > lstQuoteCalculation12 = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC12 = new  List<AggregateResult>();
            
            AgQC12 = [select Master_Item__c, 
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice
                   
                    from Quote_Calculation__c
                    where Master_Item__c =: mIId and CreatedDate >= LAST_N_DAYS:365 and ConsiderForPriceHistory__c = True
                    group by Master_Item__c ];
            system.debug('AgQC12-->'+AgQC12);
        //    List<Master_Item__c > listsofMI60 = new List<Master_Item__c>();
            Master_Item__c MI12 = New Master_Item__c();
           // system.debug('name'+(string)lstMasterItem[0].get('Category_Config__r.Name'));
           
         //   MI90.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
         //   MI90.Category_Config__c = (string)lstMasterItem[0].get('Category_Config__c');
         //   MI90.Category_ConfigName__c = lstMasterItem[0].Category_Config__r.Name;
            if(Agresult12 != null && Agresult12.size() > 0){
                MI.Count_12M__c = (integer)Agresult12[0].get('TotalPrice');
                MI.Maximum_Price_12M__c = (Decimal)Agresult12[0].get('priceMax');
                MI.Minimum_Price_12M__c = (Decimal)Agresult12[0].get('priceMIN');
                MI.Average_Price_12M__c = (Decimal)Agresult12[0].get('Avgprice');
            }
            
            if(AgQC12 != null && AgQC12.size() > 0){
                MI.Count_Quote_History_12M__c = (Integer)AgQC12[0].get('CountQuotes');
                MI.Average_Price_Quote_History_12M__c = (decimal)AgQC12[0].get('AvgQuotePrice');
                MI.Max_Price_Quote_History_12M__c = (decimal)AgQC12[0].get('MaxQuotePrice');
                MI.Min_Price_Quote_History_12M__c = (decimal)AgQC12[0].get('MINQuotePrice');
            }
            system.debug('MI12'+MI12);
          //  listsofMI.add(MI90);
            if(listsofMI.size()>0){
            for(Master_Item__c mItem :listsofMI){
                system.debug('mItem.Average_Price_12M__c'+mItem.Average_Price_12M__c);
                IF(mItem.Average_Price_12M__c != null) {
                    mItem.Average_Price_12M__c = mItem.Average_Price_12M__c.SetScale(2);
                } else {
                    mItem.Average_Price_12M__c = 0.00;
                }
                
                IF(mItem.Maximum_Price_12M__c != null) {
                    mItem.Maximum_Price_12M__c = mItem.Maximum_Price_12M__c.SetScale(2);
                } else {
                    mItem.Maximum_Price_12M__c = 0.00;
                }
                system.debug('mItem.Minimum_Price_12M__c'+mItem.Minimum_Price_12M__c); 
                IF(mItem.Minimum_Price_12M__c != null) {
                    mItem.Minimum_Price_12M__c = mItem.Minimum_Price_12M__c.SetScale(2);
                    system.debug('mItem.Minimum_Price_12M__c'+mItem.Minimum_Price_12M__c);
                } else {
                    mItem.Minimum_Price_12M__c = 0.00;
                }
                
                IF(mItem.Count_12M__c != null) {
                    mItem.Count_12M__c = mItem.Count_12M__c.SetScale(2);
                } else {
                    mItem.Count_12M__c = 0.00;
                }
                
                IF(mItem.Average_Price_Quote_History_12M__c != null){
                    mItem.Average_Price_Quote_History_12M__c = mItem.Average_Price_Quote_History_12M__c.SetScale(2);
                } else {
                    mItem.Average_Price_Quote_History_12M__c=0.00;
                }
                
                IF(mItem.Max_Price_Quote_History_12M__c != null){
                    mItem.Max_Price_Quote_History_12M__c = mItem.Max_Price_Quote_History_12M__c.SetScale(2);
                } else {
                    mItem.Max_Price_Quote_History_12M__c = 0.00;
                }
                
                IF(mItem.Min_Price_Quote_History_12M__c != null){
                    mItem.Min_Price_Quote_History_12M__c = mItem.Min_Price_Quote_History_12M__c.SetScale(2);
                }else {
                    mItem.Min_Price_Quote_History_12M__c = 0.00;
                }
                
                IF(mItem.Count_Quote_History_12M__c != null){
                    mItem.Count_Quote_History_12M__c = mItem.Count_Quote_History_12M__c.SetScale(2);
                }else {
                    mItem.Count_Quote_History_12M__c = 0.00;
                }
            }
            }


            system.debug('seeing what return ' + listsofMI);
     /*       Map<Id, Master_Item__c> historyMap = new Map<Id, Master_Item__c>();
				for(Master_Item__c MIt : listsofMI)
				{
    				 historyMap.put(MI.id, MIt);
				}
            List<Master_Item__c > listsofMI60 = new List<Master_Item__c>();
            listsofMI60.addall(historyMap.values());  */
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
    /*
    @AuraEnabled 
    public static List<Master_Item_SKU__c> getMISKUPriceHistory(String MasterItemSKUId){
        try{
            Integer listresult;
            Id mIId = (Id)MasterItemSKUId;
            //            List<Master_Item__c > lstMasterItem = [Select Default_Disposition__c from Master_Item__c Where id =: mIId];
            
            List<Sales_Order_Item__c > listsofsales = new List<Sales_Order_Item__c>();
            List<AggregateResult> Agresult = new  List<AggregateResult>();
            
            Agresult = [select MAX(Price__c) priceMax, count(Price__c) TotalPrice, MIN(Price__c) priceMIN,
                        AVG(Price__c) Avgprice 
                        from Sales_Order_Item__c
                        where Item__r.Master_Item_SKU__c =: mIId and CreatedDate >= LAST_N_DAYS:30 and Price__c > 0
                        group by Item__r.Master_Item_SKU__c];
            
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC = new  List<AggregateResult>();
            
            AgQC = [select  
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    from Quote_Calculation__c
                    where Master_Item_SKU__c =: mIId and CreatedDate >= LAST_N_DAYS:30 and ConsiderForPriceHistory__c = True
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
                } else {
                    mItem.SOAvgPrice__c = 0.00;
                }
                
                IF(mItem.SOMaxPrice__c != null) {
                    mItem.SOMaxPrice__c = mItem.SOMaxPrice__c.SetScale(2);
                } else {
                    mItem.SOMaxPrice__c = 0.00;
                }
                
                IF(mItem.SOMinPrice__c != null) {
                    mItem.SOMinPrice__c = mItem.SOMinPrice__c.SetScale(2);
                } else {
                    mItem.SOMinPrice__c = 0.00;
                }
                
                IF(mItem.SOCountPrice__c != null) {
                    mItem.SOCountPrice__c = mItem.SOCountPrice__c.SetScale(2);
                } else {
                    mItem.SOCountPrice__c = 0.00;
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
    */
    
    public class AttributePriceHistory{
        /*@AuraEnabled public Integer IMemoryGB{get;set;}
@AuraEnabled public Integer 	IStorageCapacityGB{get;set;}
@AuraEnabled public string 	ICPUModel{get;set;}*/
        @AuraEnabled public Integer SOCountPrice{get;set;}    
        @AuraEnabled public Decimal SOMaxPrice{get;set;}    
        @AuraEnabled public Decimal SOMinPrice{get;set;}    
        @AuraEnabled public Decimal SOAvgPrice{get;set;}    
        @AuraEnabled public Integer QuoteHistoryCount{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMaxPrice{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMinPrice{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryAvgPrice{get;set;} 
        
         @AuraEnabled public Integer SOCountPrice60{get;set;}    
        @AuraEnabled public Decimal SOMaxPrice60{get;set;}    
        @AuraEnabled public Decimal SOMinPrice60{get;set;}    
        @AuraEnabled public Decimal SOAvgPrice60{get;set;}    
        @AuraEnabled public Integer QuoteHistoryCount60{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMaxPrice60{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMinPrice60{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryAvgPrice60{get;set;}
        
         @AuraEnabled public Integer SOCountPrice90{get;set;}    
        @AuraEnabled public Decimal SOMaxPrice90{get;set;}    
        @AuraEnabled public Decimal SOMinPrice90{get;set;}    
        @AuraEnabled public Decimal SOAvgPrice90{get;set;}    
        @AuraEnabled public Integer QuoteHistoryCount90{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMaxPrice90{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMinPrice90{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryAvgPrice90{get;set;}
        
          @AuraEnabled public Integer SOCountPrice12{get;set;}    
        @AuraEnabled public Decimal SOMaxPrice12{get;set;}    
        @AuraEnabled public Decimal SOMinPrice12{get;set;}    
        @AuraEnabled public Decimal SOAvgPrice12{get;set;}    
        @AuraEnabled public Integer QuoteHistoryCount12{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMaxPrice12{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryMinPrice12{get;set;}    
        @AuraEnabled public Decimal QuoteHistoryAvgPrice12{get;set;}
        
    }
    
    public class AttrDataWrapper{
        @AuraEnabled public List<AttributePriceHistory> AttrPriceHistory{get; set;}
    }
    
    
    @AuraEnabled 
    public static AttrDataWrapper getAttributePriceHistory
        ( String CategoryConfigId,
         String MasterItemId,
         string searchpriceby,
         String Cpusearchby,
         String InstalledCPUModelId,
         String InstalledCPUModeltext,
         String MemorySpeed,
         String MemoryCapacity,
         String MemoryType,
         String HardDriveSpeed,
         String HardDriveCapacity,
         String HardDriveType){
        try{
            
            Integer lstResult;
            AttrDataWrapper wrapperObj = new AttrDataWrapper();
            
            List<Cat_Subcat_Config__c> CategoryConfigList = [SELECT Id, Name, Category__c, Subcategory__c 
                                    FROM Cat_Subcat_Config__c
                                    WHERE Id =: CategoryConfigId
                                    LIMIT 1];
            
            String CatConfigName = CategoryConfigList[0].Name;
            system.debug('CatConfigName-->'+CatConfigName);
            system.debug('MasterItemId-->'+MasterItemId);
            
            List<Asset__c> listsofsales = new List<Asset__c>();
            List<AggregateResult> Agresult = new  List<AggregateResult>();
            List<AggregateResult> Agresult60 = new  List<AggregateResult>();
            List<AggregateResult> Agresult90 = new  List<AggregateResult>();
             List<AggregateResult> Agresult12 = new  List<AggregateResult>();
            String cols;
            string colsq;
            String condition ='';
            String GroupBy='';
            String Quotecondition ='';
            String QuoteGroupBy='';
            cols = 'MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN, AVG(Sold_Price__c) Avgprice ';
            system.debug('cols');
            
            if(CatConfigName=='PC - Laptop' || CatConfigName=='PC - Desktop' || CatConfigName=='Component - CPU'){
                if(MasterItemId!='' && MasterItemId!=null && searchpriceby!='Only_Attributes'){
                	condition += ' And Model__c = \''+MasterItemId+'\'';                     
                    Groupby +=  (GroupBy=='')? ' Model__c ' : ', Model__c  ';
                    
                    Quotecondition += ' And Master_Item__c = \''+MasterItemId+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__c ' : ', Master_Item__c  ';
                    
                    
                    system.debug('condition-->'+condition);
                    system.debug('Groupby'+condition);
                }
                system.debug('InstalledCPUModelId'+InstalledCPUModelId);
                if(InstalledCPUModelId!='' && InstalledCPUModelId!=NULL && Cpusearchby=='Exact Match'){
                	condition += ' And CPU_Model__c = \''+InstalledCPUModelId+'\'' ;
                    Groupby +=  (GroupBy=='')? ' CPU_Model__c ' : ', CPU_Model__c  ';
	                    
                    //condition += ' And (CPU_Model__c = \''+InstalledCPUModelId+'\''+ ' Or MI_CPU_Model_IDs__c = \''+InstalledCPUModelId+'\')';
                    //Groupby +=  (GroupBy=='')? ' MI_CPU_Model_IDs__c ' : ', MI_CPU_Model_IDs__c  ';
                    
                    Quotecondition += ' And Installed_CPU_Model__c = \''+InstalledCPUModelId+'\'' ;
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Installed_CPU_Model__c ' : ', Installed_CPU_Model__c  ';
                }
                system.debug('InstalledCPUModeltext'+InstalledCPUModeltext);
                if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
                //	condition += ' And CPU_Model__r.Name like \''+'%'+InstalledCPUModeltext+'%'+'\'' ;
                    condition += ' And (MI_CPU_Model__c like \''+'%'+InstalledCPUModeltext+'%'+'\''+' Or MI_CPU_Models__c like \''+'%'+InstalledCPUModeltext+'%'+'\')' ;
                    Groupby +=  (GroupBy=='')? ' CPU_Model__c ' : ', CPU_Model__c  ';
                    
                    Quotecondition += ' And Installed_CPU_Model__r.Name like \''+'%'+InstalledCPUModeltext+'%'+'\'' ;
                  //  QuoteGroupBy +=  (QuoteGroupBy=='')? ' Installed_CPU_Model__c ' : ', Installed_CPU_Model__c  ';
                }
            }
            
            if(CatConfigName=='Component - Memory'){
                system.debug('searchpriceby'+searchpriceby);
                 if(MasterItemId!='' && MasterItemId!=null && searchpriceby!='Only_Attributes'){
                	condition += ' And Model__c = \''+MasterItemId+'\'';                     
                    Groupby +=  (GroupBy=='')? ' Model__c ' : ', Model__c  ';
                    
                    Quotecondition += ' And Master_Item__c = \''+MasterItemId+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__c ' : ', Master_Item__c  ';
                    
                    
                    system.debug('condition-->'+condition);
                    system.debug('Groupby'+condition);
                }
                if(MemorySpeed!=NULL && MemorySpeed!=''){
                	condition += ' And Model__r.Memory_Speed__c like \''+'%'+MemorySpeed+'%'+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Memory_Speed__c ' : ', Model__r.Memory_Speed__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Memory_Speed__c  like \''+'%'+MemorySpeed+'%'+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Memory_Speed__c ' : ', Master_Item__r.Memory_Speed__c  ';
                }
                if(MemoryCapacity!=NULL && MemoryCapacity!=''){
                	condition += ' And Model__r.Memory_Capacity__c = \''+MemoryCapacity+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Memory_Capacity__c ' : ', Model__r.Memory_Capacity__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Memory_Capacity__c = \''+MemoryCapacity+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Memory_Capacity__c ' : ', Master_Item__r.Memory_Capacity__c  ';
                }
                if(MemoryType!=NULL && MemoryType!=''){
                	condition += ' And Model__r.Memory_Type__c = \''+MemoryType+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Memory_Type__c ' : ', Model__r.Memory_Type__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Memory_Type__c = \''+MemoryType+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Memory_Type__c ' : ', Master_Item__r.Memory_Type__c  ';
                }
            }
            
            if(CatConfigName=='Component - Hard Drive'){
                 if(MasterItemId!='' && MasterItemId!=null && searchpriceby!='Only_Attributes' ){
                	condition += ' And Model__c = \''+MasterItemId+'\'';                     
                    Groupby +=  (GroupBy=='')? ' Model__c ' : ', Model__c  ';
                    
                    Quotecondition += ' And Master_Item__c = \''+MasterItemId+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__c ' : ', Master_Item__c  ';
                    
                    
                    system.debug('condition-->'+condition);
                    system.debug('Groupby'+condition);
                }
                if(HardDriveSpeed!=NULL && HardDriveSpeed!=''){
                	 condition += ' And Model__r.Hard_Drive_Speed__c = \''+HardDriveSpeed+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Hard_Drive_Speed__c ' : ', Model__r.Hard_Drive_Speed__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Hard_Drive_Speed__c = \''+HardDriveSpeed+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Hard_Drive_Speed__c ' : ', Master_Item__r.Hard_Drive_Speed__c  ';
                }
                if(HardDriveCapacity!=NULL && HardDriveCapacity!=''){
                	condition += ' And Model__r.Hard_Drive_Capacity__c = \''+HardDriveCapacity+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Hard_Drive_Capacity__c ' : ', Model__r.Hard_Drive_Capacity__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Hard_Drive_Capacity__c = \''+HardDriveCapacity+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Hard_Drive_Capacity__c ' : ', Master_Item__r.Hard_Drive_Capacity__c  ';
                }
                if(HardDriveType!=NULL && HardDriveType!=''){
                	condition += ' And Model__r.Hard_Drive_Typee__c = \''+HardDriveType+'\'';
                    Groupby +=  (GroupBy=='')? ' Model__r.Hard_Drive_Typee__c ' : ', Model__r.Hard_Drive_Typee__c  ';
                    
                    Quotecondition += ' And Master_Item__r.Hard_Drive_Typee__c = \''+HardDriveType+'\'';
                    QuoteGroupBy +=  (QuoteGroupBy=='')? ' Master_Item__r.Hard_Drive_Typee__c ' : ', Master_Item__r.Hard_Drive_Typee__c  ';
                }
            }
            
            String query = 'select '+cols+' from Asset__c where Date_Soldd__c >= LAST_N_DAYS:30 AND Sold_Price__c > 0 ';
             if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition;
             }
            else{
            query += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition+' GROUP BY '+Groupby;
            }
            system.debug('query'+query);
            Agresult = Database.query(query);

            system.debug('query-'+query);
            system.debug('Agresult-'+Agresult);
            
            
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC = new  List<AggregateResult>();
            colsq = 'Count(Unit_Value_Manual__c) CountQuotes, MAX(Unit_Value_Manual__c) MaxQuotePrice, MIN(Unit_Value_Manual__c) MINQuotePrice,  AVG(Unit_Value_Manual__c) AvgQuotePrice ';
            query = 'select '+colsq+' from  Quote_Calculation__c where CreatedDate >= LAST_N_DAYS:30  AND ConsiderForPriceHistory__c = True ';
            if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition;
            }
            else{
            query += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition+' GROUP BY '+QuoteGroupby;
            }
            system.debug('queryXX-'+query);
            /*AgQC = [select  
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    FROM Quote_Calculation__c
                    WHERE 
                    Installed_CPU_Model__c =: InstalledCPUModel                        
                    AND CreatedDate >= LAST_N_DAYS:30 
                    AND ConsiderForPriceHistory__c = True
                    GROUP BY 
                    //InstalledMemoryGB__c
                    //, InstalledStorageCapacityGB__c
                    Installed_CPU_Model__c
                   ]; */
            AgQC = Database.query(query);
            
            system.debug('AgQC 2222'+AgQC);
            List<AttributePriceHistory > listsofMISKU = new List<AttributePriceHistory>();
            AttributePriceHistory MI = New AttributePriceHistory();
            
            
            //MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            if(Agresult != null && Agresult.size() > 0){
                MI.SOCountPrice = (integer)Agresult[0].get('TotalPrice');
                MI.SOMaxPrice = (Decimal)Agresult[0].get('priceMax');
                MI.SOMinPrice = (Decimal)Agresult[0].get('priceMIN');
                MI.SOAvgPrice = (Decimal)Agresult[0].get('Avgprice');
            }
            
            if(AgQC != null && AgQC.size() > 0){
                MI.QuoteHistoryCount = (Integer)AgQC[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice = (decimal)AgQC[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice = (decimal)AgQC[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice = (decimal)AgQC[0].get('MINQuotePrice');
            }
            
            listsofMISKU.add(MI);
            
            
            for(AttributePriceHistory mItem :listsofMISKU){
                
                IF(mItem.SOAvgPrice != null) {
                    mItem.SOAvgPrice = mItem.SOAvgPrice.SetScale(2);
                } else {
                    mItem.SOAvgPrice = 0.00;
                }
                
                IF(mItem.SOMaxPrice != null) {
                    mItem.SOMaxPrice = mItem.SOMaxPrice.SetScale(2);
                } else {
                    mItem.SOMaxPrice = 0.00;
                }
                
                IF(mItem.SOMinPrice != null) {
                    mItem.SOMinPrice = mItem.SOMinPrice.SetScale(2);
                } else {
                    mItem.SOMinPrice = 0.00;
                }
                
                IF(mItem.SOCountPrice != null) {
                    mItem.SOCountPrice = mItem.SOCountPrice;
                } else {
                    mItem.SOCountPrice = 0;
                }
                
                IF(mItem.QuoteHistoryAvgPrice != null){
                    mItem.QuoteHistoryAvgPrice = mItem.QuoteHistoryAvgPrice.SetScale(2);
                } else {
                    mItem.QuoteHistoryAvgPrice=0.00;
                }
                
                IF(mItem.QuoteHistoryMaxPrice != null){
                    mItem.QuoteHistoryMaxPrice = mItem.QuoteHistoryMaxPrice.SetScale(2);
                } else {
                    mItem.QuoteHistoryMaxPrice = 0.00;
                }
                
                IF(mItem.QuoteHistoryMinPrice != null){
                    mItem.QuoteHistoryMinPrice = mItem.QuoteHistoryMinPrice.SetScale(2);
                }else {
                    mItem.QuoteHistoryMinPrice = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount != null){
                    mItem.QuoteHistoryCount = mItem.QuoteHistoryCount;
                }else {
                    mItem.QuoteHistoryCount = 0;
                }
            }
            
            // 60 Days
            // 
            // 
              String query60 = 'select '+cols+' from Asset__c where Date_Soldd__c >= LAST_N_DAYS:60 AND Sold_Price__c > 0 ';
            if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query60 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition;
            }
            else{
             query60 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition+' GROUP BY '+Groupby;
            }
            system.debug('query60'+query60);
            Agresult60 = Database.query(query60);

            system.debug('query-'+query60);
            system.debug('Agresult60-'+Agresult60);
            
            
          //  List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC60 = new  List<AggregateResult>();
            colsq = 'Count(Unit_Value_Manual__c) CountQuotes, MAX(Unit_Value_Manual__c) MaxQuotePrice, MIN(Unit_Value_Manual__c) MINQuotePrice,  AVG(Unit_Value_Manual__c) AvgQuotePrice ';
            query60 = 'select '+colsq+' from  Quote_Calculation__c where CreatedDate >= LAST_N_DAYS:60 AND ConsiderForPriceHistory__c = True ';
             if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query60 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition;
             }
            else{
                query60 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition+' GROUP BY '+QuoteGroupby;
            }   
            
            system.debug('queryXX-'+query60);
            /*AgQC = [select  
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    FROM Quote_Calculation__c
                    WHERE 
                    Installed_CPU_Model__c =: InstalledCPUModel                        
                    AND CreatedDate >= LAST_N_DAYS:30 
                    AND ConsiderForPriceHistory__c = True
                    GROUP BY 
                    //InstalledMemoryGB__c
                    //, InstalledStorageCapacityGB__c
                    Installed_CPU_Model__c
                   ]; */
            AgQC60 = Database.query(query60);
            
            system.debug('AgQC 2222'+AgQC60);
         //   List<AttributePriceHistory > listsofMISKU = new List<AttributePriceHistory>();
        //    AttributePriceHistory MI = New AttributePriceHistory();
            
            
            //MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            if(Agresult60 != null && Agresult60.size() > 0){
                MI.SOCountPrice60 = (integer)Agresult60[0].get('TotalPrice');
                MI.SOMaxPrice60 = (Decimal)Agresult60[0].get('priceMax');
                MI.SOMinPrice60 = (Decimal)Agresult60[0].get('priceMIN');
                MI.SOAvgPrice60 = (Decimal)Agresult60[0].get('Avgprice');
            }
            
            if(AgQC60 != null && AgQC60.size() > 0){
                MI.QuoteHistoryCount60 = (Integer)AgQC60[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice60 = (decimal)AgQC60[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice60 = (decimal)AgQC60[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice60 = (decimal)AgQC60[0].get('MINQuotePrice');
            }
            
          //  listsofMISKU.add(MI);
            
             system.debug('11111111'+listsofMISKU);
            for(AttributePriceHistory mItem :listsofMISKU){
                system.debug('11111111');
                IF(mItem.SOAvgPrice60 != null) {
                    mItem.SOAvgPrice60 = mItem.SOAvgPrice60.SetScale(2);
                } else {
                    mItem.SOAvgPrice60 = 0.00;
                }
                
                IF(mItem.SOMaxPrice60 != null) {
                    mItem.SOMaxPrice60 = mItem.SOMaxPrice60.SetScale(2);
                } else {
                    mItem.SOMaxPrice60 = 0.00;
                }
                
                IF(mItem.SOMinPrice60 != null) {
                    mItem.SOMinPrice60 = mItem.SOMinPrice60.SetScale(2);
                } else {
                    mItem.SOMinPrice60 = 0.00;
                }
                
                IF(mItem.SOCountPrice60 != null) {
                    mItem.SOCountPrice60 = mItem.SOCountPrice60;
                } else {
                    mItem.SOCountPrice60 = 0;
                }
                
                IF(mItem.QuoteHistoryAvgPrice60 != null){
                    mItem.QuoteHistoryAvgPrice60 = mItem.QuoteHistoryAvgPrice60.SetScale(2);
                } else {
                    mItem.QuoteHistoryAvgPrice60=0.00;
                }
                
                IF(mItem.QuoteHistoryMaxPrice60 != null){
                    mItem.QuoteHistoryMaxPrice60 = mItem.QuoteHistoryMaxPrice60.SetScale(2);
                } else {
                    mItem.QuoteHistoryMaxPrice60 = 0.00;
                }
                system.debug('mItem.QuoteHistoryMaxPrice60'+mItem.QuoteHistoryMaxPrice60);
                
                IF(mItem.QuoteHistoryMinPrice60 != null){
                    mItem.QuoteHistoryMinPrice60 = mItem.QuoteHistoryMinPrice60.SetScale(2);
                }else {
                    mItem.QuoteHistoryMinPrice60 = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount60 != null){
                    mItem.QuoteHistoryCount60 = mItem.QuoteHistoryCount60;
                }else {
                    mItem.QuoteHistoryCount60 = 0;
                }
            }
            
            // 90 Days
            // 
            // 
              String query90 = 'select '+cols+' from Asset__c where Date_Soldd__c >= LAST_N_DAYS:90 AND Sold_Price__c > 0 ';
             if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query90 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition;
             }
            else{
               query90 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition+' GROUP BY '+Groupby; 
            }
            system.debug('query'+query90);
            Agresult90 = Database.query(query90);

            system.debug('query-'+query90);
            system.debug('Agresult-'+Agresult90);
            
            
          //  List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC90 = new  List<AggregateResult>();
            colsq = 'Count(Unit_Value_Manual__c) CountQuotes, MAX(Unit_Value_Manual__c) MaxQuotePrice, MIN(Unit_Value_Manual__c) MINQuotePrice,  AVG(Unit_Value_Manual__c) AvgQuotePrice ';
            query90 = 'select '+colsq+' from  Quote_Calculation__c where CreatedDate >= LAST_N_DAYS:90 AND ConsiderForPriceHistory__c = True ';
            if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query90 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition;
            }
            else{
              query90 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition+' GROUP BY '+QuoteGroupby;  
            }
                
                system.debug('queryXX-'+query90);
            /*AgQC = [select  
                    Count(Unit_Value_Manual__c) CountQuotes, 
                    MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                    MIN(Unit_Value_Manual__c) MINQuotePrice,
                    AVG(Unit_Value_Manual__c) AvgQuotePrice 
                    FROM Quote_Calculation__c
                    WHERE 
                    Installed_CPU_Model__c =: InstalledCPUModel                        
                    AND CreatedDate >= LAST_N_DAYS:30 
                    AND ConsiderForPriceHistory__c = True
                    GROUP BY 
                    //InstalledMemoryGB__c
                    //, InstalledStorageCapacityGB__c
                    Installed_CPU_Model__c
                   ]; */
            AgQC90 = Database.query(query90);
            
            system.debug('AgQC 2222'+AgQC90);
         //   List<AttributePriceHistory > listsofMISKU = new List<AttributePriceHistory>();
         //   AttributePriceHistory MI = New AttributePriceHistory();
            
            
            //MI.Default_Disposition__c = (string)lstMasterItem[0].get('Default_Disposition__c');
            if(Agresult90 != null && Agresult90.size() > 0){
                MI.SOCountPrice90 = (integer)Agresult90[0].get('TotalPrice');
                MI.SOMaxPrice90 = (Decimal)Agresult90[0].get('priceMax');
                MI.SOMinPrice90 = (Decimal)Agresult90[0].get('priceMIN');
                MI.SOAvgPrice90 = (Decimal)Agresult90[0].get('Avgprice');
            }
            
            if(AgQC != null && AgQC.size() > 0){
                MI.QuoteHistoryCount90 = (Integer)AgQC90[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice90 = (decimal)AgQC90[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice90 = (decimal)AgQC90[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice90 = (decimal)AgQC90[0].get('MINQuotePrice');
            }
            
          //  listsofMISKU.add(MI);
            
            
            for(AttributePriceHistory mItem :listsofMISKU){
                
                IF(mItem.SOAvgPrice90 != null) {
                    mItem.SOAvgPrice90 = mItem.SOAvgPrice90.SetScale(2);
                } else {
                    mItem.SOAvgPrice90 = 0.00;
                }
                
                IF(mItem.SOMaxPrice90 != null) {
                    mItem.SOMaxPrice90 = mItem.SOMaxPrice90.SetScale(2);
                } else {
                    mItem.SOMaxPrice90 = 0.00;
                }
                
                IF(mItem.SOMinPrice90 != null) {
                    mItem.SOMinPrice90 = mItem.SOMinPrice90.SetScale(2);
                } else {
                    mItem.SOMinPrice90 = 0.00;
                }
                
                IF(mItem.SOCountPrice90 != null) {
                    mItem.SOCountPrice90 = mItem.SOCountPrice90;
                } else {
                    mItem.SOCountPrice90 = 0;
                }
                
                IF(mItem.QuoteHistoryAvgPrice90 != null){
                    mItem.QuoteHistoryAvgPrice90 = mItem.QuoteHistoryAvgPrice90.SetScale(2);
                } else {
                    mItem.QuoteHistoryAvgPrice90=0.00;
                }
                
                IF(mItem.QuoteHistoryMaxPrice90 != null){
                    mItem.QuoteHistoryMaxPrice90 = mItem.QuoteHistoryMaxPrice90.SetScale(2);
                } else {
                    mItem.QuoteHistoryMaxPrice90 = 0.00;
                }
                
                IF(mItem.QuoteHistoryMinPrice90 != null){
                    mItem.QuoteHistoryMinPrice90 = mItem.QuoteHistoryMinPrice90.SetScale(2);
                }else {
                    mItem.QuoteHistoryMinPrice90 = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount90 != null){
                    mItem.QuoteHistoryCount90 = mItem.QuoteHistoryCount90;
                }else {
                    mItem.QuoteHistoryCount90 = 0;
                }
            }
            
            //12Months
               String query12 = 'select '+cols+' from Asset__c where Date_Soldd__c >= LAST_N_DAYS:365 AND Sold_Price__c > 0 ';
            if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query12 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition;
            }
            else{
             query12 += 'and Model__r.Category_Config__c=\''+CategoryConfigId +'\' '+condition+' GROUP BY '+Groupby;
            }
            system.debug('query60'+query12);
            Agresult12 = Database.query(query12);

            system.debug('query-'+query12);
            system.debug('Agresult60-'+Agresult12);
            
            
          //  List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> AgQC12 = new  List<AggregateResult>();
            colsq = 'Count(Unit_Value_Manual__c) CountQuotes, MAX(Unit_Value_Manual__c) MaxQuotePrice, MIN(Unit_Value_Manual__c) MINQuotePrice,  AVG(Unit_Value_Manual__c) AvgQuotePrice ';
            query12 = 'select '+colsq+' from  Quote_Calculation__c where CreatedDate >= LAST_N_DAYS:365 AND ConsiderForPriceHistory__c = True ';
             if(InstalledCPUModeltext !='' && InstalledCPUModeltext !=NULL && Cpusearchby=='Contains'){
            query12 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition;
             }
            else{
                query12 += 'and Master_Item__r.Category_Config__c=\''+CategoryConfigId +'\' '+Quotecondition+' GROUP BY '+QuoteGroupby;
            }   
            
            system.debug('queryXX-'+query12);
            AgQC12 = Database.query(query12);
            
            system.debug('AgQC 2222'+AgQC12);
        
            if(Agresult12 != null && Agresult12.size() > 0){
                MI.SOCountPrice12 = (integer)Agresult12[0].get('TotalPrice');
                MI.SOMaxPrice12 = (Decimal)Agresult12[0].get('priceMax');
                MI.SOMinPrice12 = (Decimal)Agresult12[0].get('priceMIN');
                MI.SOAvgPrice12 = (Decimal)Agresult12[0].get('Avgprice');
            }
            
            if(AgQC12 != null && AgQC12.size() > 0){
                MI.QuoteHistoryCount12 = (Integer)AgQC12[0].get('CountQuotes');
                MI.QuoteHistoryAvgPrice12 = (decimal)AgQC12[0].get('AvgQuotePrice');
                MI.QuoteHistoryMaxPrice12 = (decimal)AgQC12[0].get('MaxQuotePrice');
                MI.QuoteHistoryMinPrice12 = (decimal)AgQC12[0].get('MINQuotePrice');
            }
            
          //  listsofMISKU.add(MI);
            
             system.debug('11111111'+listsofMISKU);
            for(AttributePriceHistory mItem :listsofMISKU){
                system.debug('11111111');
                IF(mItem.SOAvgPrice12 != null) {
                    mItem.SOAvgPrice12 = mItem.SOAvgPrice12.SetScale(2);
                } else {
                    mItem.SOAvgPrice12 = 0.00;
                }
                
                IF(mItem.SOMaxPrice12 != null) {
                    mItem.SOMaxPrice12 = mItem.SOMaxPrice12.SetScale(2);
                } else {
                    mItem.SOMaxPrice12 = 0.00;
                }
                
                IF(mItem.SOMinPrice12 != null) {
                    mItem.SOMinPrice12 = mItem.SOMinPrice12.SetScale(2);
                } else {
                    mItem.SOMinPrice12 = 0.00;
                }
                
                IF(mItem.SOCountPrice12 != null) {
                    mItem.SOCountPrice12 = mItem.SOCountPrice12;
                } else {
                    mItem.SOCountPrice12 = 0;
                }
                
                IF(mItem.QuoteHistoryAvgPrice12 != null){
                    mItem.QuoteHistoryAvgPrice12 = mItem.QuoteHistoryAvgPrice12.SetScale(2);
                } else {
                    mItem.QuoteHistoryAvgPrice12=0.00;
                }
                
                IF(mItem.QuoteHistoryMaxPrice12 != null){
                    mItem.QuoteHistoryMaxPrice12 = mItem.QuoteHistoryMaxPrice12.SetScale(2);
                } else {
                    mItem.QuoteHistoryMaxPrice12 = 0.00;
                }
                system.debug('mItem.QuoteHistoryMaxPrice12'+mItem.QuoteHistoryMaxPrice12);
                
                IF(mItem.QuoteHistoryMinPrice12 != null){
                    mItem.QuoteHistoryMinPrice12 = mItem.QuoteHistoryMinPrice12.SetScale(2);
                }else {
                    mItem.QuoteHistoryMinPrice12 = 0.00;
                }
                
                IF(mItem.QuoteHistoryCount12 != null){
                    mItem.QuoteHistoryCount12 = mItem.QuoteHistoryCount12;
                }else {
                    mItem.QuoteHistoryCount12 = 0;
                }
            }
            
            
            
            system.debug('listsofMISKU 3333-->'+listsofMISKU);
            
            wrapperObj.AttrPriceHistory = listsofMISKU;
            system.debug('AttrDataWrapper-'+wrapperObj);
            return wrapperObj;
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
    public static Cat_Subcat_Config__c getCategoryConfigInfo(String CategoryConfigId){
        List<Cat_Subcat_Config__c> CategoryConfigList = [SELECT Id, Name, Category__c, Subcategory__c 
                                    FROM Cat_Subcat_Config__c
                                    WHERE Id =: CategoryConfigId
                                    LIMIT 1];
        system.debug('CategoryConfigId-'+CategoryConfigId);
        system.debug('CategoryConfigList-'+CategoryConfigList);
        return (! CategoryConfigList.isEmpty())? CategoryConfigList[0] : null;
    }
    
    
    /*
    @AuraEnabled
    public static InitDataWrapper initializeScreen(String recordId){
        InitDataWrapper wrapperObj = new InitDataWrapper();
        wrapperObj.hasDestructionItem = false;
        try{
            
            List<Asset__c> assetList = [SELECT Id, Asset_Stage__c, R2_Status__c,
                                        Condition__c, Model__r.Data_Destruction__c,
                                        Model__r.Category__c, Model__r.Sub_Category__c
                                        FROM Asset__c
                                        WHERE Id =: recordId
                                        AND Model__c != null
                                        LIMIT 1];
            
            List<Asset_Data_Destruction__c> assetDestructionList = [SELECT Id
                                                                    FROM Asset_Data_Destruction__c
                                                                    WHERE Asset__c =: recordId];
            
            if(! assetList.isEmpty()){
                wrapperObj.assetObj = assetList[0];
            }
            if(! assetDestructionList.isEmpty()){
                wrapperObj.hasDestructionItem = true;
            }
            wrapperObj.assetStageOptions = getPicklistValues('Asset__c', 'Asset_Stage__c');
            wrapperObj.assetR2StatusOptions = getPicklistValues('Asset__c', 'R2_Status__c');
            wrapperObj.assetDestructiveOptions = getPicklistValues('Asset__c', 'Destruction_Override__c');
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return wrapperObj;
    }
    
    @AuraEnabled
    public static Asset__c getAssetInfo(String recordId){
        List<Asset__c> assetList = [SELECT Id, Serial_Number__c
                                    FROM Asset__c
                                    WHERE Id =: recordId
                                    LIMIT 1];
        return (! assetList.isEmpty())? assetList[0] : null;
    }
    
    @AuraEnabled
    public static Map<String, String> updateAssetDetails(Asset__c assetObj){
        Map<String, String> response = new Map<String, String>();
        try{
            upsert assetObj;
            response.put('success', 'Records Saved');
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            response.put('error', ex.getMessage());
        }
        return response;
    }
    
    //get picklist options
    public static List<PickListWrapper> getPicklistValues(String objectApiName, String fieldName) {
        List<PickListWrapper> pickListWrapperList = new List<PickListWrapper>();
        try {
            Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectApiName); //From the Object Api name retrieving the SObject
            Sobject objectName = targetType.newSObject();
            Schema.sObjectType sObjectType = objectName.getSObjectType(); //grab the sobject that was passed
            Schema.DescribeSObjectResult sObjectDescribe = sObjectType.getDescribe(); //describe the sobject
            Map<String, Schema.SObjectField> fieldMap = sObjectDescribe.fields.getMap(); //get a map of fields for the passed sobject
            List<Schema.PicklistEntry> pickListValues = fieldMap.get(fieldName).getDescribe().getPickListValues(); //grab the list of picklist values for the passed field on the sobject
            for (Schema.PicklistEntry pl :pickListValues) {
                //for all values in the picklist list
                if(pl.isActive()) {
                    PickListWrapper pickListdetailobj = new PickListWrapper();
                    pickListdetailobj.label = pl.getLabel();
                    pickListdetailobj.value = pl.getValue();
                    pickListWrapperList.add(pickListdetailobj); //add the value  to our final list
                }
            }
        } catch(Exception ex) {
            System.debug('Exception msg :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber() + ' cause :: ' + ex.getCause());
        }
        return pickListWrapperList;
    }
    
    public class InitDataWrapper{
        @AuraEnabled public Asset__c assetObj{get; set;}
        @AuraEnabled public Boolean hasDestructionItem{get; set;}
        @AuraEnabled public List<PickListWrapper> assetStageOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetR2StatusOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetDestructiveOptions{get; set;}
    }
    
    public class PicklistWrapper{
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
    */
    
}