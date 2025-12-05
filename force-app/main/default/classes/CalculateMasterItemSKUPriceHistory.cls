Global class CalculateMasterItemSKUPriceHistory implements schedulable{
    
    Global void execute(SchedulableContext ctx) {
        //Update Master Item based on Sales Order
        List<Asset__c> listsofsales = new List<Asset__c>();
        List<AggregateResult> Agresult = new  List<AggregateResult>();
        
        Agresult = [select  Master_Item_SKU__c, MAX(Sold_Price__c) priceMax, count(Sold_Price__c) TotalPrice, MIN(Sold_Price__c) priceMIN,
                    AVG(Sold_Price__c) Avgprice 
                    from Asset__c
                    where Master_Item_SKU__c != Null and Date_Soldd__c >= LAST_N_DAYS:30 and Sold_Price__c > 0
                    group by Master_Item_SKU__c];
        
		system.debug('Agresult-->'+Agresult);
        List<Master_Item_SKU__c > listsofMI = new List<Master_Item_SKU__c>();
        if(Agresult != null && Agresult.size() > 0){
            system.debug('@@@'+Agresult.size());
            for(AggregateResult Ar :Agresult){
                Master_Item_SKU__c MI = New Master_Item_SKU__c();
                MI.Id = (Id)Ar.get('Master_Item_SKU__c');
                MI.SOAvgPrice__c = (decimal)Ar.get('Avgprice');
                MI.SOCountPrice__c = (decimal)Ar.get('TotalPrice');
                MI.SOMAXPrice__c = (decimal)Ar.get('priceMax');
                MI.SOMINPrice__c = (decimal)Ar.get('priceMIN');
                listsofMI.add(MI);
            }
            
            system.debug('listsofMI--->'+listsofMI);
            update listsofMI;
            
            //Update Master Item based on Quotation Calculation
            List<Quote_Calculation__c > lstQuoteCalculation = new List<Quote_Calculation__c>();
            List<AggregateResult> lstAggregateQC = new  List<AggregateResult>();
            
            lstAggregateQC = [select Master_Item_SKU__c, 
                              Count(Unit_Value_Manual__c) CountQuotes, 
                              MAX(Unit_Value_Manual__c) MaxQuotePrice, 
                              MIN(Unit_Value_Manual__c) MINQuotePrice,
                              AVG(Unit_Value_Manual__c) AvgQuotePrice 
                              from Quote_Calculation__c
                              where Master_Item_SKU__c != Null and CreatedDate >= LAST_N_DAYS:30 and ConsiderForPriceHistory__c = True
                              group by Master_Item_SKU__c ];
            
            List<Master_Item_SKU__c > lstQuoteMI = new List<Master_Item_SKU__c>();
            if(lstAggregateQC != null && lstAggregateQC.size() > 0){
                //system.debug('@@@'+Agresult.size());
                for(AggregateResult ARQC :lstAggregateQC){
                    Master_Item_SKU__c MI = New Master_Item_SKU__c();
                    MI.Id = (Id)ARQC.get('Master_Item_SKU__c');
                    MI.QuoteHistoryCount__c = (decimal)ARQC.get('CountQuotes');
                    MI.QuoteHistoryMaxPrice__c = (decimal)ARQC.get('MaxQuotePrice');
                    MI.QuoteHistoryMinPrice__c = (decimal)ARQC.get('MINQuotePrice');
                    MI.QuoteHistoryAvgPrice__c = (decimal)ARQC.get('AvgQuotePrice');
                    lstQuoteMI.add(MI);
                }
                
                system.debug('listsofMI--->'+listsofMI);
                update lstQuoteMI;
                
                
            }
        }
    }

}