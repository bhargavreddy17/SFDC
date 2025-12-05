public with sharing class lot_complete_calculation_cntrl {
    
    @AuraEnabled
    public static boolean check_lot_data_archive(id lot_id){
    boolean archived_data;     
    lot__c lot_obj = [select id,name,Data_Archive__c from Lot__c where id=:lot_id ];    
        if(lot_obj.Data_Archive__c == false){
            archived_data = false;
        }else{
            archived_data = true;
        }
        return archived_data;
    }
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
        
        list<lot__c> lot_list1=[select Actual_Price_to_Downstream__c,Total_Revenue__c,Total_Number_of_Assets__c
                                ,DataDestructionCount__c,Total_Value_Estimate_for_Inventory__c,Revenue_RO__c
                                ,New_Settlement_Amount__c,opportunity__r.Lot_Offer__c,
                                Scrap_Value__c,Labor_Cost__c,Revenue__c,Serialized_Assets__c
                                ,Total_Acquisition_Cost__c,Total_FMV_For_Settlement__c
                                ,Actual_Shipping_Charges__c,GP_Percent__c,Additional_Service_Cost__c
                                ,Secondary_Shipping_Vendor_Actual_Charges__c,FMVBlankCount__c from Lot__c where id IN :lot_ids];
        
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

        Map<Id, Integer> map_asset_Count = new Map<Id, Integer>();
        summarised_asset_records sum_ast = new summarised_asset_records();        
        
        for(Lot__c lot:lot_list1){
                
            	sum_ast.LotrecID=lot.id;
                sum_ast.asstcnt = lot.Total_Number_of_Assets__c;
                sum_ast.Aqusition_cost = lot.Total_Acquisition_Cost__c;
                sum_ast.DDcnt = lot.DataDestructionCount__c;
                sum_ast.inventory_sales_price = lot.Revenue__c;
                sum_ast.fmv_for_settlement = lot.Total_FMV_For_Settlement__c;
                sum_ast.FMV_blank_count = lot.FMVBlankCount__c;
                sum_ast.LotFinCount= map_lotfin_Count.get(lot.id);
                sum_ast.labour_cost =lot.Labor_Cost__c;
                sum_ast.scrap_value =lot.Scrap_Value__c;
            /* 
                sum_ast.asset_wo_parent=map_asset_Count.get(lot.id);
                sum_ast.Serialized_asset=Map_serializedAsset.get(lot.id);
               double settlement =0;
                   if(lot.Opportunity__r.Lot_Offer__c==null || lot.Opportunity__r.Lot_Offer__c==0){
settlement = map_lot_aggregation.get(lot.id).Aqusition_cost 
- (map_lotserc.get(lot.id)!=null?map_lotserc.get(lot.id):0);
}else{
settlement=  lot.Opportunity__r.Lot_Offer__c 
- (map_lotserc.get(lot.id)!=null?map_lotserc.get(lot.id):0);     
}
*/
                decimal totalrev= lot.Revenue__c !=null 
                                  ? lot.Revenue__c : 0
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
                               
                system.debug(totalrev.setScale(2));
                system.debug(lot.Total_Revenue__c.setScale(2));     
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
        @AuraEnabled public decimal asstcnt=0;
        @AuraEnabled public double Aqusition_cost=0.00;
        @AuraEnabled public Double DDcnt=0; 
        @AuraEnabled public double inventory_sales_price=0.00;
        @AuraEnabled public decimal FMV_blank_count=0;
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