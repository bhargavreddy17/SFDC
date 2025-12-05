public with sharing class Assets_consolidation {
    @AuraEnabled
    public static summarised_asset_records Lot_calculations(list<lot__c> lot_list,id recid,boolean isupdate){
        set<Id> lot_ids=new set<Id>();
        if(lot_list==null){
           lot_ids.add(recid); 
        }else{
            for(lot__c lot:lot_list){
                 lot_ids.add(lot.Id);
            }
        }
        List<String> set_categ_Not_IN =New List<String>();
        String check ;
        String Str_AssetNotIn=Label.List_Asset_Categ_Not_In;
		set_categ_Not_IN  =Str_AssetNotIn.split(','); 
        
        for(String str:set_categ_Not_IN){
            if(String.isBlank(check)){
           		check = 'like \'%'+str+'%\'';
            }else{
                check = check+' or Name like \'%'+str+'%\'';
            }
        }
        string query='Select Name From Cat_Subcat_Config__c where (Name '+check+')';
        system.debug(query);
        list<Cat_Subcat_Config__c> categorylist =Database.query(query); 
        system.debug(categorylist);
        AggregateResult[]  serializedAsset =[Select count(Id)AssetCount
                                             ,Lot_No__c
                                             FROM Asset__c 
                                             WHERE (Category_Config__c Not IN :categorylist) 
                                             AND Lot_No__c in:lot_ids 
                                             GROUP BY Lot_No__c];
        map<String,Integer> Map_serializedAsset = new map<String,Integer>();
        For(AggregateResult asts:serializedAsset){
            Map_serializedAsset.put((id)asts.get('Lot_No__c'),(Integer)asts.get('AssetCount'));
        }
        
        list<lot__c> lot_list1=[select Actual_Price_to_Downstream__c,Total_Revenue__c,
                                Revenue_RO__c,New_Settlement_Amount__c,opportunity__r.Lot_Offer__c,
                                Scrap_Value__c,Labor_Cost__c,Revenue__c,Serialized_Assets__c
                                ,Total_Acquisition_Cost__c,Total_FMV_For_Settlement__c
                                ,Actual_Shipping_Charges__c,GP_Percent__c,Additional_Service_Cost__c
                                ,Secondary_Shipping_Vendor_Actual_Charges__c,isSettled__c,Total_Number_of_Assets__c,DataDestructionCount__c from Lot__c where id IN :lot_ids];//Modified By Pradeep Barla for 1089
        
        map<Id, Lot__c> Map_lot=new map<Id, Lot__c>();
        
        for(lot__c lot:lot_list1){
            Map_lot.put(lot.id,lot);           
        }
        
        list<AggregateResult>lotservice =[select Lot_Services__c, sum(Total_Value__c) totalsum 
                                          from Lot_Service__c 
                                          where Lot_Services__c IN:lot_ids
                                          group by Lot_Services__c];
        
        Map<Id, Double> map_lotserc = new Map<Id, Double>();
        
        for(AggregateResult lotser:lotservice){
            map_lotserc.put((Id)lotser.get('Lot_Services__c'),(Double)lotser.get('totalsum'));
        }
        
        List<AggregateResult> lotfinancilaCount = [SELECT Lot_No__c, Count(Id) countofrec
                                                   FROM Lot_Financial__c
                                                   WHERE Lot_No__c IN :lot_ids
                                                   Group By Lot_No__c];
        
        Map<Id, Integer> map_lotfin_Count = new Map<Id, Integer>();
        
        for(AggregateResult lotfin:lotfinancilaCount){
            map_lotfin_Count.put((Id)lotfin.get('Lot_No__c'),(Integer)lotfin.get('countofrec'));
        }
        
        List<AggregateResult> asset_list =[SELECT Lot_No__c,count(id) countofasset 
                                           FROM asset__c
                                           WHERE Lot_No__c IN :lot_ids AND Parent_Asset__c=null 
                                           GROUP BY Lot_No__c];

        Map<Id, Integer> map_asset_Count = new Map<Id, Integer>();

        for(AggregateResult asset:asset_list){
            map_asset_Count.put((Id)asset.get('Lot_No__c'),(Integer)asset.get('countofasset'));
        }
        
        AggregateResult[]  TotalAcquisitionCost ;
        TotalAcquisitionCost = [Select Sum(Calculate_FMV_For_Settlement__c) TotalAqCost
                                , Sum(Data_Destruction_Count__c) DataDestructionCount
                                , Count(Id) assetsCount
                                , Lot_No__c
                                , Sum(Sold_Price__c) LotSoldPrice
                                , Sum(FMV_for_Settlement__c) lotfmv
                                FROM Asset__c 
                                WHERE Lot_No__c in:lot_ids 
                                GROUP BY Lot_No__c];
        
        Map<Id,lot_aggregation> map_lot_aggregation = new Map<Id,lot_aggregation>();
        
        for(AggregateResult a:TotalAcquisitionCost){
            lot_aggregation lot_agg =new lot_aggregation();
            lot_agg.LotAggID=(Id) a.get('Lot_No__c');
            lot_agg.asstcnt = (Integer) a.get('assetsCount');
            lot_agg.Aqusition_cost = (Decimal) a.get('TotalAqCost');
            lot_agg.DDcnt = (double) a.get('DataDestructionCount');
            lot_agg.inventory_sales_price = (Decimal) a.get('LotSoldPrice');
            lot_agg.fmv_for_settlement=(Decimal) a.get('lotfmv');
            map_lot_aggregation.put((Id) a.get('Lot_No__c'),lot_agg);
        }
        
        
        List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countofrec
                                                     FROM Asset__c
                                                     WHERE Lot_No__c IN: lot_ids
                                                     AND (Asset_Stage__c = 'Testing And Data Destruction'
                                                          OR Asset_Stage__c = 'Resale')
                                                     AND Category_Name__c not in ('Component - Hard Drive','Component - Memory')
                                                     AND FMV_for_Settlement__c = Null
                                                     Group By Lot_No__c
                                                    ];
        
        Map<Id, Integer> map_FmvBlank_Count = new Map<Id, Integer>();

        for(AggregateResult lotfin:listLotTestingCount){
            map_FmvBlank_Count.put((Id)lotfin.get('Lot_No__c'),(Integer)lotfin.get('countofrec'));
        }
     /*   
        List<AggregateResult> listoflabour = [SELECT 
                                              Sum(Resale_Cost_from_Config__c) sumofresale
                                              , Lot_No__c
                                              FROM Asset__c
                                              WHERE Lot_No__c IN: lot_ids
                                              AND Asset_Stage__c not in  ('Recycle','Part Harvest - Recycle')
                                              Group By Lot_No__c
                                             ]; 
    */
        List<AggregateResult> listoflabour = [SELECT 
                                              Sum(Resale_Cost_from_Config__c) sumofresale
                                              , Lot_No__c
                                              FROM Asset__c
                                              WHERE Lot_No__c IN: lot_ids
                                              AND Asset_Stage__c in  ('Resale','Testing and Data Destruction','Packaging','Sold','QC')
                                              Group By Lot_No__c
                                             ];
        
        Map<Id, Double> map_labourCost = new Map<Id, Double>();
        
        for(AggregateResult lotfin:listoflabour){
            map_labourCost.put((Id)lotfin.get('Lot_No__c'),(Double)lotfin.get('sumofresale'));
        }
        
        List<AggregateResult> listofscrap = [SELECT 
                                             Sum(Scrap_Value_Config__c) sumofscrap
                                             , Lot_No__c
                                             FROM Asset__c
                                             WHERE Lot_No__c IN: lot_ids
                                             AND Asset_Stage__c  in  ('Recycle','Part Harvest - Recycle')
                                             Group By Lot_No__c
                                            ];
        
        Map<Id, Double> map_scrapValue = new Map<Id, Double>();
        
        for(AggregateResult lotfin:listofscrap){
            map_scrapValue.put((Id)lotfin.get('Lot_No__c'),(Double)lotfin.get('sumofscrap'));
        }
        
        list<lot__c> Lot_list_update=new list<Lot__c>();
        summarised_asset_records sum_ast = new summarised_asset_records();
        
        for(Lot__c lot:lot_list1){
            sum_ast.LotrecID=lot.id;
            //Modified By Pradeep Barla for 1089 Code Starts
             if(lot.isSettled__c == true){
                sum_ast.asstcnt = lot.Total_Number_of_Assets__c != null ? lot.Total_Number_of_Assets__c.intValue() : 0;
                sum_ast.Aqusition_cost = lot.Total_Acquisition_Cost__c != null ? lot.Total_Acquisition_Cost__c : 0.00;
                sum_ast.DDcnt = lot.DataDestructionCount__c != null ? lot.DataDestructionCount__c : 0;
                sum_ast.inventory_sales_price = lot.Revenue__c != null ? lot.Revenue__c : 0.00;
                sum_ast.fmv_for_settlement = lot.Total_FMV_For_Settlement__c != null ? lot.Total_FMV_For_Settlement__c : 0.00;
                sum_ast.FMV_blank_count = map_FmvBlank_Count.get(lot.id) != null ? map_FmvBlank_Count.get(lot.id) : 0;
                sum_ast.LotFinCount = map_lotfin_Count.get(lot.id) != null ? map_lotfin_Count.get(lot.id) : 0;
                sum_ast.labour_cost = lot.Labor_Cost__c != null ? lot.Labor_Cost__c : 0.00;
                sum_ast.scrap_value = lot.Scrap_Value__c != null ? lot.Scrap_Value__c : 0.00;
                sum_ast.asset_wo_parent = map_asset_Count.get(lot.id) != null ? map_asset_Count.get(lot.id) : 0;
                sum_ast.Serialized_asset = lot.Serialized_Assets__c != null ? lot.Serialized_Assets__c : 0;
                sum_ast.Total_Revenue = lot.Total_Revenue__c != null ? lot.Total_Revenue__c : 0.00;
                sum_ast.GP_percentage = lot.GP_Percent__c != null ? lot.GP_Percent__c : 0.00;
                sum_ast.grossprofit = (lot.Total_Revenue__c != null ? lot.Total_Revenue__c : 0.00)
                    - (lot.New_Settlement_Amount__c > 0 ? lot.New_Settlement_Amount__c : 0)
                    - (lot.Actual_Shipping_Charges__c != null ? lot.Actual_Shipping_Charges__c : 0)
                    - (lot.Additional_Service_Cost__c != null ? lot.Additional_Service_Cost__c : 0)
                    - (lot.Secondary_Shipping_Vendor_Actual_Charges__c != null ? lot.Secondary_Shipping_Vendor_Actual_Charges__c : 0);
             } else if(map_lot_aggregation.size()>0){
                  //Code Ends
                sum_ast.asstcnt = map_lot_aggregation.get(lot.id).asstcnt;
                sum_ast.Aqusition_cost = map_lot_aggregation.get(lot.id).Aqusition_cost;
                sum_ast.DDcnt = map_lot_aggregation.get(lot.id).DDcnt;
                sum_ast.inventory_sales_price = map_lot_aggregation.get(lot.id).inventory_sales_price;
                sum_ast.fmv_for_settlement = map_lot_aggregation.get(lot.id).fmv_for_settlement;
                sum_ast.FMV_blank_count = map_FmvBlank_Count.get(lot.id);
                sum_ast.LotFinCount= map_lotfin_Count.get(lot.id);
                sum_ast.labour_cost =map_labourCost.get(lot.id);
                sum_ast.scrap_value =map_scrapValue.get(lot.id);
                sum_ast.asset_wo_parent=map_asset_Count.get(lot.id);
                sum_ast.Serialized_asset=Map_serializedAsset.get(lot.id);
               /* double settlement =0;
                   if(lot.Opportunity__r.Lot_Offer__c==null || lot.Opportunity__r.Lot_Offer__c==0){
settlement = map_lot_aggregation.get(lot.id).Aqusition_cost 
- (map_lotserc.get(lot.id)!=null?map_lotserc.get(lot.id):0);
}else{
settlement=  lot.Opportunity__r.Lot_Offer__c 
- (map_lotserc.get(lot.id)!=null?map_lotserc.get(lot.id):0);     
}
*/
                decimal totalrev= (map_lot_aggregation.get(lot.id).inventory_sales_price !=null 
                                  ? map_lot_aggregation.get(lot.id).inventory_sales_price : 0)
                    + (lot.Actual_Price_to_Downstream__c !=null ? lot.Actual_Price_to_Downstream__c : 0) 
                    + ( lot.New_Settlement_Amount__c < 0 ? lot.New_Settlement_Amount__c*-1 : 0);
                
             /*   double gross_profit=((lot.Actual_Price_to_Downstream__c!=null?lot.Actual_Price_to_Downstream__c:0)
                                     +(map_lot_aggregation.get(lot.id).inventory_sales_price!=null?map_lot_aggregation.get(lot.id).inventory_sales_price:0)) 
                    -(lot.New_Settlement_Amount__c>0?lot.New_Settlement_Amount__c:0) 
                    -(lot.Actual_Shipping_Charges__c!=null?lot.Actual_Shipping_Charges__c:0) 
                    -(lot.Additional_Service_Cost__c!=null? lot.Additional_Service_Cost__c:0)
                    -(lot.Secondary_Shipping_Vendor_Actual_Charges__c!=null?lot.Secondary_Shipping_Vendor_Actual_Charges__c:0); 
                
			*/ 
                decimal gross_profit=(totalrev
                                     -(lot.New_Settlement_Amount__c>0 ? lot.New_Settlement_Amount__c : 0) 
                                     -(lot.Actual_Shipping_Charges__c!=null ? lot.Actual_Shipping_Charges__c : 0) 
                                     -(lot.Additional_Service_Cost__c!=null ? lot.Additional_Service_Cost__c : 0)
                                     -(lot.Secondary_Shipping_Vendor_Actual_Charges__c!=null 
                                       ? lot.Secondary_Shipping_Vendor_Actual_Charges__c : 0)); 
                
             /*   decimal total_gpper=((((lot.Actual_Price_to_Downstream__c!=null?lot.Actual_Price_to_Downstream__c:0)
                                       + (map_lot_aggregation.get(lot.id).inventory_sales_price!=null?map_lot_aggregation.get(lot.id).inventory_sales_price:0)) - 
                                      (lot.New_Settlement_Amount__c!=null?lot.New_Settlement_Amount__c:0) 
                                      - (lot.Actual_Shipping_Charges__c!=null?lot.Actual_Shipping_Charges__c:0))/(
                                          (map_lot_aggregation.get(lot.id).inventory_sales_price!=null?map_lot_aggregation.get(lot.id).inventory_sales_price:0) +  
                                          (lot.Actual_Price_to_Downstream__c !=null? lot.Actual_Price_to_Downstream__c:0) + 
                                          ( lot.New_Settlement_Amount__c < 0? lot.New_Settlement_Amount__c*-1:0)))*100;
               */
                decimal total_gpper;
                if(totalrev>0){
                    total_gpper=(gross_profit/totalrev)*100;
                }else{
                    total_gpper=0;
                }
				double total_gp_per=total_gpper.setScale(2);
                
                sum_ast.Total_Revenue=totalrev;                
                sum_ast.GP_percentage=total_gp_per;
                sum_ast.grossprofit=gross_profit;
                Lot__c lot_obj=new Lot__c();
                lot_obj.Total_Number_of_Assets__c=map_lot_aggregation.get(lot.id).asstcnt;
                lot_obj.DataDestructionCount__c=map_lot_aggregation.get(lot.id).DDcnt;
                lot_obj.Total_Acquisition_Cost__c=map_lot_aggregation.get(lot.id).Aqusition_cost;
                lot_obj.Scrap_Value__c=map_scrapValue.get(lot.id);
                lot_obj.Labor_Cost__c=map_labourCost.get(lot.id);
                lot_obj.Revenue__c=map_lot_aggregation.get(lot.id).inventory_sales_price;
                lot_obj.Total_FMV_For_Settlement__c=map_lot_aggregation.get(lot.id).fmv_for_settlement;
                lot_obj.Id=lot.id;

                Lot_list_update.add(lot_obj); 

                system.debug(totalrev.setScale(2));
                system.debug(lot.Total_Revenue__c.setScale(2));
                if(totalrev.setScale(2)!=lot.Total_Revenue__c.setScale(2)){
                    sum_ast.diff_totalrevenue=true;
                }
                if(total_gp_per!=lot.GP_Percent__c){
                    sum_ast.diff_gppercentage=true;
                }
                if(map_labourCost.get(lot.id)!=lot.Labor_Cost__c){
                    sum_ast.diff_labourcost=true;
                }
                if(map_scrapValue.get(lot.id)!=lot.Scrap_Value__c){
                    sum_ast.diff_scrapvalue=true; 
                }
                if(map_lot_aggregation.get(lot.id).Aqusition_cost!=lot.Total_Acquisition_Cost__c){
                    sum_ast.diff_aqusition=true; 
                }
                if(map_lot_aggregation.get(lot.id).inventory_sales_price!=lot.Revenue__c){
                    sum_ast.diff_soldprice=true;
                }
                 
                if(map_lot_aggregation.get(lot.id).fmv_for_settlement!=lot.Total_FMV_For_Settlement__c){
                    sum_ast.diff_fmv_settle=true;
                }
            }
        } 
        system.debug('lot__list'+Lot_list_update);
        if(isupdate && !Lot_list_update.isEmpty()){//Modified By Pradeep Barla for 1089
            update Lot_list_update;
            system.debug('Revenue');
        }
        return sum_ast;
        
    }
    public class lot_aggregation{
        @AuraEnabled public integer asstcnt;
        @AuraEnabled public double Aqusition_cost;
        @AuraEnabled public Double DDcnt; 
        @AuraEnabled public double inventory_sales_price;
        @AuraEnabled public id LotAggID;
        @AuraEnabled public double fmv_for_settlement;       
    }
    
    public class summarised_asset_records{
        @AuraEnabled public id LotrecID;
        @AuraEnabled public double fmv_for_settlement;
        @AuraEnabled public integer asstcnt=0;
        @AuraEnabled public double Aqusition_cost=0.00;
        @AuraEnabled public Double DDcnt=0; 
        @AuraEnabled public double inventory_sales_price=0.00;
        @AuraEnabled public integer FMV_blank_count=0;
        @AuraEnabled public integer LotFinCount=0;
        @AuraEnabled public double labour_cost=0.00;
        @AuraEnabled public double scrap_value=0.00;
        @AuraEnabled public double Total_Revenue=0.00;
        @AuraEnabled public double GP_percentage=0.00;
        @AuraEnabled public double grossprofit=0;
        @AuraEnabled public double asset_wo_parent=0;
        @AuraEnabled public boolean diff_aqusition;
        @AuraEnabled public boolean diff_soldprice;
        @AuraEnabled public boolean diff_labourcost; 
        @AuraEnabled public boolean diff_scrapvalue; 
        @AuraEnabled public boolean diff_totalrevenue;
        @AuraEnabled public boolean diff_gppercentage;
        @AuraEnabled public boolean diff_fmv_settle;
        @AuraEnabled public Decimal Serialized_asset=0;
    }
}