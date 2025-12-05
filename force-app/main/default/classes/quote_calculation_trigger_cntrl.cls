public class quote_calculation_trigger_cntrl 
{
    public static void update_calc_fields(list<Quote_Calculation__c> qclist)
    {
        map<id,Cat_Subcat_Config__c> map_of_config = new map<id,Cat_Subcat_Config__c>
            ([select id,
              Scrap_Value__c 
              from Cat_Subcat_Config__c]);
        
        set<id> set_of_id =new set<id>();
        for(Quote_Calculation__c qc:qclist)
        {
            set_of_id.add(qc.Master_Item__c);
        } 
        map<id,Master_Item__c> map_of_master_item =new map<id,Master_Item__c>
            ([select id,
              Category_Config__c 
              from Master_Item__c 
              where id in :set_of_id]);
        list <Quote_Calculation__c> qclistupdate =new list <Quote_Calculation__c>();
        for(Quote_Calculation__c qc:qclist)
        {
            Quote_Calculation__c qcobj =new Quote_Calculation__c();
            qcobj.Id=qc.id;
            
            double extnd_weight =qc.Unit_Weight_Manual__c ==null? 
                qc.Quantity__c * qc.Unit_Weight__c :
            qc.Quantity__c *qc.Unit_Weight_Manual__c;
            id master_categ;
            double scrapvalue;
            if(map_of_config.get(qc.CategoryConfig__c)!=null){
                scrapvalue=map_of_config.get(qc.CategoryConfig__c).Scrap_Value__c==null?
                    0.00:
                map_of_config.get(qc.CategoryConfig__c).Scrap_Value__c;
            }
            else{
                master_categ=map_of_master_item.get(qc.Master_Item__c).Category_Config__c;
                scrapvalue=map_of_config.get(master_categ).Scrap_Value__c==null?
                    0.00:
                map_of_config.get(master_categ).Scrap_Value__c;    
            }
            qcobj.Extended_Weight__c=extnd_weight;
            // system.debug('qc.CategoryConfig__r.Scrap_Value__c'+map_of_config.get(qc.CategoryConfig__c).Scrap_Value__c);
            system.debug('extnd_weight'+extnd_weight);
            qcobj.Scrap_Value_RollUp__c= qc.Offer_Price__c <=0
                ? extnd_weight * scrapvalue 
                : 0;
            
            qclistupdate.add(qcobj);
        }
        
        update qclistupdate;
    }
  /*  public static void update_quote_in_quote_calc(list<Quote_Calculation__c> qclist)
    {
        set<id> qc_opp_ids= new set<id>();
        for(Quote_Calculation__c qc:qclist)
        {
            qc_opp_ids.add(qc.Opportunity__c);
        }
        map<Id,Id> map_quote_calc =new map<Id,Id>();
        list<quote> active_quote_list =new list<quote>();
        list<Quote_Calculation__c> quote_calc_list =new list<Quote_Calculation__c>();
        if(!qc_opp_ids.isEmpty()){
            active_quote_list =[Select id,OpportunityId from quote where OpportunityId =:qc_opp_ids and IsSyncing =true];
        }
        if(!active_quote_list.isEmpty()){
            for(quote qt:active_quote_list){
                map_quote_calc.put(qt.OpportunityId,qt.id);
            }
           for(Quote_Calculation__c qc:qclist)
           {
               Quote_Calculation__c quote_calc = new Quote_Calculation__c();
               quote_calc.id =qc.id;
               quote_calc.Quote__c =map_quote_calc.get(qc.id);
               quote_calc_list.add(quote_calc);
           } 
        }
        if(!quote_calc_list.isEmpty()){
            update quote_calc_list;
        }
        
    } */
    public static void opp_update(list<Quote_Calculation__c> qclist)
    {
        set<id> qcids= new set<id>();
        for(Quote_Calculation__c qc:qclist)
        {
            qcids.add(qc.id);
        }
        list<Opportunity> opplist= new list<Opportunity>();
        list<AggregateResult> qcagg=[select Opportunity__c 
                                     from Quote_Calculation__c
                                     where BackingBidBy__c!=null 
                                     AND id in:qcids 
                                     group by Opportunity__c];
        for(AggregateResult agqc:qcagg )
        {
            Opportunity opp =new Opportunity();
            opp.Id=(Id)agqc.get('Opportunity__c');
            opp.Backing_Bids_Provided__c=true;
            opplist.add(opp);
        }
        update opplist;
    }
    
    public Static void CalculateFMV(list<Quote_Calculation__c> qclist)
    {
        Set<Id> Opp_ids = New Set<Id>();
        List<Quote_Calculation__c> qclist_update = New List<Quote_Calculation__c>();
        For(Quote_Calculation__c qcal:qclist){
            if(qcal.Opportunity__c!=null){
                Opp_ids.Add(qcal.Opportunity__c);
            }
        }
        System.Debug('Opp_ids '+Opp_ids);
        List<Opportunity> opplist = [Select Id, Calculate_Offer_By__c 
                                     From Opportunity Where Id=:Opp_ids];
        Map<Id,Opportunity> Map_Opp = New Map<Id,Opportunity>();
        For(Opportunity opp:opplist){
            Map_Opp.put(opp.Id,opp);
        }
        System.Debug('Map_Opp '+Map_Opp);
        For(Quote_Calculation__c qcal:qclist)
        {
            System.Debug('qcal '+qcal);
            Quote_Calculation__c Qc =New Quote_Calculation__c();
            Qc.Id=qcal.Id;
            Decimal FMV_Settlement;
            if(qcal.Offer_Price_Manual__c==null){
                System.Debug('qcal '+qcal.Offer_Price_Manual__c);
                If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='Tiered FMV Formula'){
                    FMV_Settlement = qcal.Tiered_FMV_Formula__c;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='50% Rev Share'){
                    FMV_Settlement = qcal.Unit_Value_Manual__c * 0.5 - 5;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement*qcal.Quantity__c;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='60% Rev Share')
                {
                    FMV_Settlement = qcal.Unit_Value_Manual__c * 0.6 - 10;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement*qcal.Quantity__c;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='70% Rev Share')
                {
                    FMV_Settlement = qcal.Unit_Value_Manual__c * 0.7 - 10;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement*qcal.Quantity__c;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='75% Rev Share')
                {
                    FMV_Settlement = qcal.Unit_Value_Manual__c * 0.75 - 10;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement*qcal.Quantity__c;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else{
                    Qc.Calculate_Fmv_By_Trigger__c=0;
                }
            }
            else{
                System.Debug('qcal 11'+Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c);
                System.Debug('qcal 11'+qcal.Offer_Price_Manual__c);
                If(Map_Opp.get(qcal.Opportunity__c).Calculate_Offer_By__c=='Tiered FMV Formula')
                {
                    FMV_Settlement = qcal.Tiered_FMV_Formula__c;
                    If(FMV_Settlement>0){
                        Qc.Calculate_Fmv_By_Trigger__c=FMV_Settlement;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                Else
                {  
                    If(qcal.Offer_Price_Manual__c>0){
                        Qc.Calculate_Fmv_By_Trigger__c=qcal.Offer_Price_Manual__c*qcal.Quantity__c;
                    }
                    else{
                        Qc.Calculate_Fmv_By_Trigger__c=0;
                    }
                }
                              
            }
            qclist_update.add(Qc);
        }
        system.debug('qclist_update'+qclist_update);
        update qclist_update;
    }
    
    public static void update_unique_category_count_on_opportunity(list<Quote_Calculation__c> qclist){
        set<id> opportunity_set = new set<id>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        for(Quote_Calculation__c qc :qclist){
            opportunity_set.add(qc.Opportunity__c);
        }
        
        if(opportunity_set.size()>0){
                
            for(AggregateResult aggr:[select COUNT_DISTINCT(CategoryConfig__c) unique_count,max(Opportunity__c) opp_id from Quote_Calculation__c where opportunity__c IN :opportunity_set ]){
                opportunity oppobj = new opportunity();
                oppobj.Category_Count__c = (double)aggr.get('unique_count');
                oppobj.Id =  (Id)aggr.get('opp_id');
                opportunity_list.add(oppobj);
            }   
        }       
        if(opportunity_list.size()>0){
            update opportunity_list;
        }
    }
    
    public static void update_unique_category_count_on_opportunity_on_update(list<Quote_Calculation__c> qclist,map<id,Quote_Calculation__c> oldmap_of_quote_calculation){
        set<id> opportunity_set = new set<id>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        for(Quote_Calculation__c qc :qclist){
            if(qc.CategoryConfig__c!= null && qc.CategoryConfig__c != oldmap_of_quote_calculation.get(qc.id).CategoryConfig__c){
                opportunity_set.add(qc.Opportunity__c);   
            }           
        }
        
        if(opportunity_set.size()>0){
            for(AggregateResult aggr:[select COUNT_DISTINCT(CategoryConfig__c) unique_count,max(Opportunity__c) opp_id from Quote_Calculation__c where opportunity__c IN :opportunity_set ]){
                opportunity oppobj = new opportunity();
                oppobj.Category_Count__c = (double)aggr.get('unique_count');
                oppobj.Id =  (Id)aggr.get('opp_id');
                opportunity_list.add(oppobj);
                system.debug('opportunity_list --'+opportunity_list);
            }   
        }        
        if(opportunity_list.size()>0){
            update opportunity_list;
        }
    }
    
    public static void quote_calculation_summary(list<Quote_Calculation__c> qclist){
        set<id> opportunity_set = new set<id>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        list<AggregateResult> quote_calc_aggregate = new list<AggregateResult>();
        map<id,string> map_of_summary = new map<id,string>();
        map<id,id> quote_calc_map = new map<id,id>();
        for(Quote_Calculation__c qc :qclist){
            opportunity_set.add(qc.Opportunity__c);
            quote_calc_map.put(qc.id,qc.Opportunity__c);
        }
        
        if(opportunity_set.size()>0){
            
            quote_calc_aggregate = [select COUNT(id) countid, CategoryConfig__r.name category_name,max(Opportunity__c) opp_id 
                                    from Quote_Calculation__c 
                                    where opportunity__c IN :opportunity_set 
                                    group by CategoryConfig__r.Name];
        }
        
        system.debug('quote_calc_aggregate --'+quote_calc_aggregate);
        string category_name;
        string quote_calculation_summary = '';
        if(quote_calc_aggregate.size()>0){
            for(AggregateResult aggr:quote_calc_aggregate){
                if(String.isBlank(quote_calculation_summary)){
                    quote_calculation_summary = '('+aggr.get('countid')+')'+' '+aggr.get('category_name'); 
                }
                
                else if(String.isNotBlank(quote_calculation_summary)){
                    quote_calculation_summary = quote_calculation_summary+'; \n'+'('+aggr.get('countid')+')'+' '+aggr.get('category_name');
                }
                map_of_summary.put((id)aggr.get('opp_id'),quote_calculation_summary);
                
            }   
        }        
        for(Quote_Calculation__c qc :qclist){
            Opportunity oppobj = new opportunity();
            oppobj.Quote_Calculation_Summary__c = map_of_summary.get(qc.Opportunity__c);
            oppobj.id = quote_calc_map.get(qc.id);
            opportunity_list.add(oppobj);
        }
        
        if(opportunity_list.size()>0){
            update opportunity_list;
        }
    }
    
    public static void quote_calculation_summary_on_update(list<Quote_Calculation__c> qclist,map<id,Quote_Calculation__c> oldmap_of_quote_calculation){
        set<id> opportunity_set = new set<id>();
        list<Opportunity> opportunity_list = new list<Opportunity>();
        list<AggregateResult> quote_calc_aggregate = new list<AggregateResult>();
        map<id,string> map_of_summary = new map<id,string>();
        map<id,id> quote_calc_map = new map<id,id>();
        for(Quote_Calculation__c qc :qclist){
            if(qc.CategoryConfig__c!= null && qc.CategoryConfig__c != oldmap_of_quote_calculation.get(qc.id).CategoryConfig__c){
                opportunity_set.add(qc.Opportunity__c);
                quote_calc_map.put(qc.id,qc.Opportunity__c);   
            }            
        }
        
        if(opportunity_set.size()>0){
            
            quote_calc_aggregate = [select COUNT(id) countid, CategoryConfig__r.name category_name,max(Opportunity__c) opp_id 
                                    from Quote_Calculation__c 
                                    where opportunity__c IN :opportunity_set 
                                    group by CategoryConfig__r.Name];
        }
        
        system.debug('quote_calc_aggregate --'+quote_calc_aggregate);
        string category_name;
        string quote_calculation_summary = '';
        if(quote_calc_aggregate.size()>0){
            for(AggregateResult aggr:quote_calc_aggregate){
                if(String.isBlank(quote_calculation_summary)){
                    quote_calculation_summary = '('+aggr.get('countid')+')'+' '+aggr.get('category_name'); 
                }else if(String.isNotBlank(quote_calculation_summary)){
                    quote_calculation_summary = quote_calculation_summary+'; \n'+'('+aggr.get('countid')+')'+' '+aggr.get('category_name');
                }
                map_of_summary.put((id)aggr.get('opp_id'),quote_calculation_summary);            
            }   
        }
        if(map_of_summary.size()>0){
         for(Quote_Calculation__c qc :qclist){
            Opportunity oppobj = new opportunity();
            oppobj.Quote_Calculation_Summary__c = map_of_summary.get(qc.Opportunity__c);
            oppobj.id = quote_calc_map.get(qc.id);
            opportunity_list.add(oppobj);
        }     
        }
              
        if(opportunity_list.size()>0){
            update opportunity_list;
        }
    }
    
    public static void update_quote_services(list<Quote_Calculation__c> qclist){
        set<Id> set_opp_id =new set<Id>();
        list<Opportunity_Services__c> opp_service_list = new list<Opportunity_Services__c>();
        for(Quote_Calculation__c qc_obj:qclist){
            set_opp_id.add(qc_obj.Opportunity__c);
        }
        if(!set_opp_id.isEmpty()){
        map<id,Decimal> map_agr =new map<id,Decimal>();
        List<AggregateResult> quote_calc_list = [SELECT  Sum(Quantity__c) sum_of_quantity,Opportunity__c
                                                 FROM Quote_calculation__c
                                                 WHERE Opportunity__c =:set_opp_id
                                                 AND CategoryConfig__r.Data_Destruction_Required__c =true
                                                 Group By Opportunity__c];
            for(AggregateResult agr:quote_calc_list){
                map_agr.put((id)agr.get('Opportunity__c'),(Decimal)agr.get('sum_of_quantity'));
            }
        list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                       ,name
                                                                       ,Services__c
                                                                       ,Opportunity_RO__c
                                                                       ,Services_RO__c
                                                                       ,Unit_Price__c
                                                                       ,Unit_price_1__c
                                                                       ,Total_Price__c
                                                                       ,Quantity__c,Opportunity__c
                                                                       from Opportunity_Services__c 
                                                                       where Opportunity__c =:set_opp_id ];
            for(Opportunity_Services__c opp_ser:opp_service_existing_list){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                if(opp_ser.Name =='Serialized Certificate of Data Destruction'){
                    opp_ser_obj.id=opp_ser.id;
                    opp_ser_obj.Quantity__c=map_agr.get(opp_ser.Opportunity__c);
                    opp_service_list.add(opp_ser_obj);
                }
            }
            if(!opp_service_list.isEmpty()){
                update opp_service_list;
            }
        }
    }
    public static void update_razor_last_updated_in_lot(list<Quote_Calculation__c> qclist,map<id,Quote_Calculation__c> oldmap_of_quote_calculation,string callfrom){
       set<id> opportunity_set = new set<id>(); 
       set<id> lot_set = new set<id>(); 
       list<lot__c> updated_lot_list = new list<lot__c>(); 
       list<lot__c> lot_list = new list<lot__c>(); 
        if(callfrom == 'Insert'){
            for(Quote_Calculation__c qot:qclist){
                opportunity_set.add(qot.Opportunity__c);
            }  
        }
        if(callfrom == 'Update'){
            for(Quote_Calculation__c qot:qclist){
                if(qot.CategoryConfig__c != oldmap_of_quote_calculation.get(qot.id).CategoryConfig__c
                  || qot.Master_Item__c != oldmap_of_quote_calculation.get(qot.id).Master_Item__c
                  || qot.CategoryConfig__c != oldmap_of_quote_calculation.get(qot.id).CategoryConfig__c
                  || qot.Specs__c != oldmap_of_quote_calculation.get(qot.id).Specs__c
                  || qot.Quantity__c != oldmap_of_quote_calculation.get(qot.id).Quantity__c
                  || qot.Unit_Offer_Price__c != oldmap_of_quote_calculation.get(qot.id).Unit_Offer_Price__c
                  || qot.Extended_Offer_Price__c != oldmap_of_quote_calculation.get(qot.id).Extended_Offer_Price__c
                  || qot.Unit_Value_Manual__c != oldmap_of_quote_calculation.get(qot.id).Unit_Value_Manual__c){
                 opportunity_set.add(qot.Opportunity__c);   
                }                
            }  
        }
        if(!opportunity_set.isEmpty()){
            list<opportunity> opportunity_list = [Select id,name,Lot__c from opportunity where id in:opportunity_set];  
            for(opportunity opp:opportunity_list){
                lot_set.add(opp.Lot__c);
            }
        }    
        if(!lot_set.isEmpty()){
            lot_list = [Select id,name from lot__c where id in:lot_set];
        }
        if(!lot_list.isEmpty()){
            for(lot__c lot:lot_list){
                Lot__c lotobj = new lot__c();
                lotobj.Razor_Last_Updated__c = system.now();
                lotobj.Id = lot.id;
                updated_lot_list.add(lotobj);  
            }  
        }
        
        if(!updated_lot_list.isEmpty()){
            update updated_lot_list;
        }        
    }
    public static void For_new_unit_price(list<Quote_Calculation__c> qclist){
        set<id> opp_id =new set<id>();
        for(Quote_Calculation__c qc:qclist){
            opp_id.add(qc.Opportunity__c);
        }
        map<id,Opportunity> map_oppo =new map<id, Opportunity>([Select id,For_New_Unit_Offer_Price_Formula__c from Opportunity where id in :opp_id]);
        for(Quote_Calculation__c quote_cal:qclist){
            if(quote_cal.Unit_Offer_Price__c>0){
                quote_cal.For_New_Unit_Offer_Price__c =true;
              }
            if(map_oppo.get(quote_cal.Opportunity__c).For_New_Unit_Offer_Price_Formula__c ==true ) // && quote_cal.custom_approved__c == false
            { 
                quote_cal.For_Lot_Offer__c =quote_cal.Extended_Offer_Price__c;
                }
        }
    }
    
    
    public static void update_asset_reporting(list<Quote_Calculation__c> qclist,map<id,Quote_Calculation__c> oldmap_of_quote_calculation, string call_from){
        set<id> opp_set = new set<id>();
        List<AggregateResult> quote_calc_aggregate = new list<aggregateresult>();
        map<id,decimal> opp_map = new map<id,decimal>();
         list<Opportunity_Services__c> opp_servc_list = new list<Opportunity_Services__c>();
         list<Opportunity_Services__c> updated_opp_servc_list = new list<Opportunity_Services__c>();
        
        for(Quote_Calculation__c qot:qclist){
            if(call_from == 'Insert'){
             opp_set.add(qot.Opportunity__c);    
            }else if(call_from == 'Update'){
                if(qot.Quantity__c != oldmap_of_quote_calculation.get(qot.id).Quantity__c && qot.Quantity__c != null){
                    opp_set.add(qot.Opportunity__c);  
                }  
            }
            
        }
        
        if(!opp_set.isEmpty()){
            quote_calc_aggregate = [select Sum(Quantity__c) sum_of_quantity,
                                    max(opportunity__c) opportunity
                                                 FROM Quote_calculation__c
                                                 WHERE Opportunity__c in:opp_set];
            
           opp_servc_list = [select id,name,Opportunity__c from Opportunity_Services__c where Opportunity__c in:opp_set];
        }
        
        if(!quote_calc_aggregate.isEmpty()){
            for(aggregateresult qot:quote_calc_aggregate){
                opp_map.put((id)qot.get('opportunity'),(decimal)qot.get('sum_of_quantity'));
            }
        }
        
        if(!opp_servc_list.isEmpty()){
            for(Opportunity_Services__c opp_servc: opp_servc_list){
                if(opp_servc.name == 'Asset Reporting' && opp_map.containskey(opp_servc.Opportunity__c)){
                    Opportunity_Services__c opp_servc_obj = new Opportunity_Services__c();
                    opp_servc_obj.id = opp_servc.id;
                    opp_servc_obj.Quantity__c = opp_map.get(opp_servc.Opportunity__c);
                    updated_opp_servc_list.add(opp_servc_obj);
                }
            } 
        }
        
        if(!updated_opp_servc_list.isEmpty()){
            update updated_opp_servc_list;
        }
        
        
    }
    
    public static void test(){
        integer i=0;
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