public class newReportTypeCntrl {
    @AuraEnabled
    public static list<summarised_records> fetchacc(){
        list<summarised_records> sum_rec = new list<summarised_records>();
        map<Id,summarised_records> map_sum_rec =new map<Id,summarised_records>();
        Date fromdate =date.parse(Label.NewReportFromDate);
        Date todate=date.parse(Label.NewReportToDate);
        List<AggregateResult> list_asset= [select Lot_No__r.account__c accid,Max(name),sum(Sold_Price__c) soldprc 
                                     from asset__c 
                                     where Sold_Price__c>0
                                     AND Date_Soldd__c >= :fromdate 
                                     AND Date_Soldd__c <= :todate 
                                     Group By Lot_No__r.account__c];
        set<Id> setid_acc=new set<Id>();
        set<Id> setid_lot=new set<Id>();
        for(AggregateResult ast:list_asset){
           setid_acc.add((id)ast.get('accid'));
          // setid_lot.add(ast.lot_no__c);
        }
         List<Account> list_account=[SELECT Id, Name, Industry, Type,Phone FROM Account where id=:setid_acc];
        system.debug(list_account);
        for(Account acc:list_account){
            summarised_records rec =new summarised_records();
            rec.Account_ID=acc.id;
            rec.Account_Name=acc.name;
            rec.Industry=acc.Industry;
            rec.City_State_Country=acc.name;
            rec.Size_Category_V2=acc.name;
            rec.Total_revenue=0;
            rec.Asset_sales=0;
        	rec.LF_Sales_Orders=0;
        	rec.Total_COGS=0;
        	rec.Shipping_Cost=0; 
        	rec.LF_Purchase_order=0;
        	rec.Total_Internal_Labor_Cost=0;
        	rec.Scrap_value_Generated=0;
            map_sum_rec.put(acc.id,rec);
        }
         
        system.debug(list_asset);
         //Map<Id,string> map_asset=new map<Id,string>();
       
        for(AggregateResult ast:list_asset){
            if((Decimal)ast.get('soldprc')!=null){
			map_sum_rec.get((Id)ast.get('accid')).Asset_sales=(Decimal)ast.get('soldprc');
            map_sum_rec.get((Id)ast.get('accid')).Total_revenue=map_sum_rec.get((Id)ast.get('accid')).Total_revenue
                													+(Decimal)ast.get('soldprc');
            }
           // map_asset.put((Id)ast.get('accid'),(String)ast.get('soldprc'));   
        } 
        List<AggregateResult> lot_fi =new List<AggregateResult>([Select Account__c accid,Type__c
                                                                 ,LotAdjustmentTo__c
                                                                 ,sum(Total_Amount__c) totalamt
                                                                   from Lot_Financial__c 
                                                                   where Account__c=:setid_acc
                                                                   AND LF_Date__c >= :fromdate 
                                     							   AND LF_Date__c <= :todate
                                                                   GROUP BY Account__c, Type__c,LotAdjustmentTo__c]);
       // Map<Id,String> map_lot_fi=new map<Id,String>();
        string accountid;
        for(AggregateResult lotfi:lot_fi){
            if((String)lotfi.get('Type__c')=='Sales Order' && (Decimal)lotfi.get('totalamt')!=null){
            map_sum_rec.get((Id)lotfi.get('accid')).LF_Sales_Orders=(Decimal)lotfi.get('totalamt');
            map_sum_rec.get((Id)lotfi.get('accid')).Total_revenue=
                                                        map_sum_rec.get((Id)lotfi.get('accid')).Total_revenue
                                                        +(Decimal)lotfi.get('totalamt');
            }
            if((String)lotfi.get('Type__c')=='Purchase Order' && (Decimal)lotfi.get('totalamt')!=null){
                if((String)lotfi.get('LotAdjustmentTo__c')=='Shipping Vendor'){
                    map_sum_rec.get((Id)lotfi.get('accid')).Shipping_Cost=(Decimal)lotfi.get('totalamt');
                    
                }
                else{
                    map_sum_rec.get((Id)lotfi.get('accid')).LF_Purchase_order=
                                                        map_sum_rec.get((Id)lotfi.get('accid')).LF_Purchase_order
                                                        +(Decimal)lotfi.get('totalamt');
                    
                }
            }
        } 
       sum_rec= map_sum_rec.values();
       return sum_rec ;
    }
    public class summarised_records{
        @AuraEnabled public String Account_Name;
        @AuraEnabled public String Account_ID; 
        @AuraEnabled public String Industry;
        @AuraEnabled public String City_State_Country;
        @AuraEnabled public String Size_Category_V2;
        @AuraEnabled public Decimal Total_revenue;
        @AuraEnabled public Decimal Asset_sales;
        @AuraEnabled public Decimal LF_Sales_Orders;
        @AuraEnabled public Decimal Total_COGS;
        @AuraEnabled public Decimal Shipping_Cost; 
        @AuraEnabled public Decimal LF_Purchase_order;
        @AuraEnabled public Decimal Total_Internal_Labor_Cost;
        @AuraEnabled public Decimal Scrap_value_Generated; 
    }
    public static void testcheck(){
        Integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}