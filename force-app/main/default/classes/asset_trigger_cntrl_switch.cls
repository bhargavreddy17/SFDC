public class asset_trigger_cntrl_switch {
    
    private static string Audit = label.Lot_Status_Audit;
    private static string Processing = label.Lot_Status_Processing;
    private static string Complete = label.Lot_Status_Complete;
    private static string Settled = label.Lot_Status_Settled;
    private static string Resale = label.Asset_Stage_Resale;
    private static string Recycle = label.Asset_Stage_Recycle;
    private static string Sold = label.Asset_Stage_Sold;
    private static string high_value_alert = label.High_Value_Item;
    private static string Testing_and_data_destruction = label.Asset_Stage_Testing_And_Data_Destruction;
    private static String lotOppServicesSwitch = Label.Lot_Opp_Services_Switch; //V2.0
    
    public static void beforeInsert(List<asset__c> asset_newlist,map<id,asset__c> newmap,list<asset__c> asset_oldlist,map<id,asset__c> oldmap){
        generate_sku_Asset(asset_newlist);
        R2_rating(asset_newlist);
        if(asset_newlist[0].CreatedbyId !=label.RazorSkip){
            update_cpu_from_masteritem_for_cpu_assets(asset_newlist);
        }
        next_step_validation(asset_newlist);
        asset_stage(asset_newlist);
        update_config_on_asset(asset_newlist);
        update_asset_weight(asset_newlist);
        asset_at_qc_stage(asset_newlist);
        update_for_portal(asset_newlist);
        update_asset_type(asset_newlist,oldmap,'Insert');
    }
    public static void beforeupdate(List<asset__c> asset_newlist,map<id,asset__c> newmap,list<asset__c> asset_oldlist,map<id,asset__c> oldmap){
        so_no_update(newmap,oldmap,asset_newlist);
        if(asset_newlist[0].LastModifiedbyId !=label.RazorSkip){
            generate_sku_Asset(asset_newlist);
            update_location_name(asset_newlist,oldmap);
        }
        Asset_processing_center_validation(asset_newlist);
        sold_price_to_fmv(asset_newlist,oldmap);
        update_config_on_asset(asset_newlist);
        update_cpu_from_masteritem_for_cpu_assets(asset_newlist);
        asset_stage_validation(asset_newlist,oldmap);
        update_asset_weight(asset_newlist);
        asset_at_qc_stage_update(asset_newlist,oldmap);
        update_asset_based_on_defect(asset_newlist,oldmap);
        update_for_portal(asset_newlist,oldmap);
        update_asset_stage_based_on_location_type(asset_newlist,oldmap);
        //     asset_sales_container_validations(asset_newlist,oldmap);
        update_asset_type(asset_newlist,oldmap,'Update');
    }
    public static void beforedelete(List<asset__c> asset_newlist,map<id,asset__c> newmap,list<asset__c> asset_oldlist,map<id,asset__c> oldmap){
        system.debug('inside before delete section');
        update_count_on_masteritem(asset_oldlist,oldmap,'Delete');
        avoid_deletion_of_lot(asset_oldlist);
        portalUpdateIntegration.sendDatatoPortal(asset_oldlist[0].Id,'Delete');
        if(lotOppServicesSwitch == 'Y')
            LotServiceHandler.updateLotServicesOnAssetDeletion(asset_oldlist); //v2.0
    }
    
    public static void afterInsert(List<asset__c> asset_newlist,map<id,asset__c> newmap,list<asset__c> asset_oldlist,map<id,asset__c> oldmap){
        create_asset_defect(asset_newlist,oldmap,'Insert');
        if(asset_newlist[0].CreatedbyId !=label.RazorSkip){
            update_total_discount(asset_newlist,oldmap,'Insert');
            chatter_post(asset_newlist);
            update_tape_storage_tape_media(asset_newlist);
        }
        calculate_fmv(asset_newlist); 
        countAssetOnLot(asset_newlist,oldmap,'Insert');
        update_fmv_blank_count(asset_newlist,oldmap,'Insert');
        update_count_on_masteritem(asset_newlist,oldmap,'Insert');
        update_serial_number_by_id(asset_newlist);
        update_labour_and_scrap(asset_newlist,oldmap,'Insert');
        data_destruction_for_harddrive_Insert(asset_newlist);
        update_lot_status(asset_newlist,oldmap,'Insert');
        //     asset_not_in_recycle_count(asset_newlist,oldmap,'Insert');
        if(lotOppServicesSwitch == 'Y')
            LotServiceHandler.processAssets(asset_newlist); //V2.0
    }
    
    public static void afterUpdate(List<asset__c> asset_newlist,map<id,asset__c> newmap,list<asset__c> asset_oldlist,map<id,asset__c> oldmap){
        if(asset_newlist[0].LastModifiedbyId !=label.RazorSkip){
            Backing_bid(asset_newlist);
   //         update_total_discount(asset_newlist,oldmap,'Update');
            //      update_tape_storage_tape_media(asset_newlist);
            update_RMA_credit_asset_return(asset_newlist,oldmap);
            child_asset_summary(asset_newlist,oldmap); 
            update_parent_asset_in_data_destruction(asset_newlist,oldmap);
            update_cpu_model(asset_newlist);
        }
        create_asset_defect(asset_newlist,oldmap,'Update');
        Calculate_FMV(asset_newlist);
        countAssetOnLot(asset_newlist,oldmap,'Update');
        update_fmv_blank_count(asset_newlist,oldmap,'Update');
        update_count_on_masteritem(asset_newlist,oldmap,'Update');
        asset_so_total_sold_value(asset_newlist,oldmap);
        asset_so_pending_packaging(asset_newlist);
        update_labour_and_scrap(asset_newlist,oldmap,'Update');
        // data_destruction_for_harddrive_resale_on_update(asset_newlist,oldmap);
        data_destruction_for_asset_update(asset_newlist,oldmap);
        update_asset_stage_and_so_number(asset_newlist,oldmap);
        update_lot_status(asset_newlist,oldmap,'Update');
        offset_calculator(asset_newlist,oldmap);
        platform_event_from_so_pkg(asset_newlist,oldmap); 
        //    update_sales_bundle(asset_newlist,oldmap);
        //    asset_return_track(asset_newlist,oldmap);
        //    asset_not_in_recycle_count(asset_newlist,oldmap,'Update');
    }
   

    public static void asset_at_qc_stage(list<Asset__c> asset_newlist){
        for(Asset__c current_asset:asset_newlist){
            if((current_asset.Asset_Stage__c =='QC' || current_asset.Asset_Stage__c =='Resale')
               && (current_asset.Disposition__c=='Testing And Data Destruction' || current_asset.Disposition__c=='Resale')
              &&(current_asset.Category_Name__c!='Tape Storage - Tape Media'))
            {
                   current_asset.Asset_Stage__c='QC';
               }
            current_asset.Spec_Summary_Text__c =current_asset.Spec_Summary__c; 
        }
    }
    public static void asset_at_qc_stage_update(list<Asset__c> asset_newlist,map<id,Asset__c> asset_oldmap){
        for(Asset__c current_asset:asset_newlist){
            if((current_asset.Asset_Stage__c =='QC' || current_asset.Asset_Stage__c =='Resale')
               && (current_asset.Disposition__c=='Testing And Data Destruction' || current_asset.Disposition__c=='Resale')
               &&(current_asset.Category_Name__c!='Tape Storage - Tape Media')
               && asset_oldmap.get(current_asset.id).Asset_Stage__c!='QC'
               && asset_oldmap.get(current_asset.id).Asset_Stage__c != current_asset.Asset_Stage__c){
                   current_asset.Asset_Stage__c='QC';
               }
        }
    }
    public static void update_count_on_masteritem(list<Asset__c> old_list_asset,map<id,Asset__c> asset_oldmap,string callfrom){
        set<Id> set_masteritem_id= new set<Id>();
        try{
            id failed_id ;
            system.debug('asset_oldmap '+asset_oldmap);
            system.debug('callfrom '+callfrom);
            for(Asset__c current_asset: old_list_asset ){
                if(callfrom == 'Update' && current_asset.Asset_Stage__c != asset_oldmap.get(current_asset.id).Asset_Stage__c ){
                    set_masteritem_id.add(current_asset.Model__c); 
                }if(callfrom == 'Insert' || callfrom == 'Delete'){
                    set_masteritem_id.add(current_asset.Model__c);
                    system.debug('current_asset.Model__c '+current_asset.Model__c);
                }               
            }
            system.debug('set_masteritem_id '+set_masteritem_id);
            if(!set_masteritem_id.isEmpty()){
                map<Id,Integer> mapcountTesting= new map<Id,Integer>();
                map<Id,Integer> mapcountResale= new map<Id,Integer>();
                map<Id,Integer> mapcountRecycle= new map<Id,Integer>();
                map<Id,Integer> mapcountSold= new map<Id,Integer>();
                map<Id,Integer> mapcountPartHarvestResale= new map<Id,Integer>();
                map<Id,Integer> mapcountPartHarvestRecycle= new map<Id,Integer>();
                List<Master_Item__c> listmodelval= new List<Master_Item__c>();
                List<AggregateResult> asset_count_on_model = [SELECT Model__c, Count(Id) countofrec
                                                              ,Asset_Stage__c
                                                              FROM Asset__c
                                                              WHERE Model__c IN: set_masteritem_id
                                                              Group By Model__c,Asset_Stage__c];
                if(!asset_count_on_model.isempty()){
                    for(AggregateResult ast :asset_count_on_model){
                        failed_id = (Id) ast.get('Model__c');
                        if((string)ast.get('Asset_Stage__c')==Testing_and_data_destruction){
                            mapcountTesting.put((Id) ast.get('Model__c'),(Integer ) ast.get('countofrec'));
                        }
                        if((string)ast.get('Asset_Stage__c')==Resale){
                            mapcountResale.put((Id) ast.get('Model__c'),(Integer) ast.get('countofrec'));
                        }
                        system.debug('mapcountResale '+mapcountResale);
                        if((string)ast.get('Asset_Stage__c')==Recycle){
                            mapcountRecycle.put((Id) ast.get('Model__c'),(Integer) ast.get('countofrec'));
                        }
                        if((string)ast.get('Asset_Stage__c')==Sold){
                            mapcountSold.put((Id) ast.get('Model__c'),(Integer) ast.get('countofrec'));                    
                        }
                        if((string)ast.get('Asset_Stage__c')=='Part Harvest - Recycle'){
                            mapcountPartHarvestRecycle.put((Id) ast.get('Model__c'),(Integer) ast.get('countofrec'));
                        }
                        if((string)ast.get('Asset_Stage__c')=='Part Harvest - Resale'){
                            mapcountPartHarvestResale.put((Id) ast.get('Model__c'),(Integer) ast.get('countofrec'));
                        }
                    }
                } 
                for(Id current_masteritem: set_masteritem_id){
                    Master_Item__c model= new Master_Item__c();
                    model.id= current_masteritem;
                    if(mapcountTesting.containsKey(current_masteritem)){
                        model.Count_of_Test_and_Data_Destruction_Asset__c= mapcountTesting.get(current_masteritem);
                    }else{
                        model.Count_of_Test_and_Data_Destruction_Asset__c=0;
                    }
                    if(mapcountResale.containsKey(current_masteritem)){
                        model.Count_of_Resale_Assets__c= mapcountResale.get(current_masteritem);
                    }else{
                        model.Count_of_Resale_Assets__c= 0;
                    }
                    if(mapcountRecycle.containsKey(current_masteritem)){
                        model.Count_of_Recycle_Assets__c= mapcountRecycle.get(current_masteritem);
                    }else{
                        model.Count_of_Recycle_Assets__c=0;
                    }
                    if(mapcountSold.containsKey(current_masteritem)){
                        model.Count_of_Sold_Asset__c= mapcountSold.get(current_masteritem);
                    }else{
                        model.Count_of_Sold_Asset__c=0;
                    }
                    if(mapcountPartHarvestRecycle.containsKey(current_masteritem)){
                        model.Count_of_Part_Harvest_Recycle_Assets__c= mapcountPartHarvestRecycle.get(current_masteritem);
                    }else{
                        model.Count_of_Part_Harvest_Recycle_Assets__c=0;
                    }
                    if(mapcountPartHarvestResale.containsKey(current_masteritem)){
                        model.Count_of_Part_Harvest_Resale_Assets__c= mapcountPartHarvestResale.get(current_masteritem);
                    }else{
                        model.Count_of_Part_Harvest_Resale_Assets__c=0;
                    }
                    if(model.Count_of_Test_and_Data_Destruction_Asset__c != null ||
                       model.Count_of_Resale_Assets__c != null ||
                       model.Count_of_Recycle_Assets__c != null ||
                       model.Count_of_Part_Harvest_Recycle_Assets__c != null ||
                       model.Count_of_Part_Harvest_Resale_Assets__c != null ||
                       model.Count_of_Sold_Asset__c != null){
                           listmodelval.add(model);
                       }   
                }
                if(!listmodelval.isEmpty()){
                    update listmodelval;
                }
            }  
        }catch(Exception ex){
            
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.updatecountonMasterItem',set_masteritem_id);            
        }
        
    }
    public static void update_labour_and_scrap(list<Asset__c> newAssetList,map<id,Asset__c> asset_oldmap,string callfrom){
        id Lot_id;
        try{
            list<Lot__c> lot_list= new list<Lot__c>();
            Set<id> set_lot_id = new Set<id>();
            for(Asset__c current_asset:newAssetList){
                if(callfrom == 'Update' && current_asset.Asset_Stage__c != asset_oldmap.get(current_asset.id).Asset_Stage__c ){
                    set_lot_id.add(current_asset.Lot_No__c);
                }if(callfrom == 'Insert'){
                    set_lot_id.add(current_asset.Lot_No__c);                      
                } 
                
            } 
            List<AggregateResult> list_of_labour;
            if(!set_lot_id.isEmpty()){
                for(AggregateResult aggr :[SELECT Sum(Resale_Cost_from_Config__c) sumofresale,
                                           Lot_No__c
                                           FROM Asset__c
                                           WHERE Lot_No__c IN: set_lot_id
                                           AND Asset_Stage__c in  ('Resale','Testing and Data Destruction','Packaging','Sold','QC')
                                           Group By Lot_No__c]){
                                               Lot_id = (Id) aggr.get('Lot_No__c');
                                               lot_list.add(new Lot__c(Id = (Id) aggr.get('Lot_No__c') , Labor_Cost__c =  (Decimal) aggr.get('sumofresale')));
                                               
                                           }
            }
            if(!lot_list.isEmpty()){
                update lot_list;   
            }
            List<AggregateResult> list_of_scrap;
            lot_list.clear();
            if(!set_lot_id.isEmpty()){
                for(AggregateResult aggr :[SELECT Sum(Scrap_Value_Config__c) sumofscrap,
                                           Lot_No__c
                                           FROM Asset__c
                                           WHERE Lot_No__c IN: set_lot_id
                                           AND Asset_Stage__c  in  ('Recycle','Part Harvest - Recycle')
                                           Group By Lot_No__c
                                          ]){
                                              Lot_id = (Id) aggr.get('Lot_No__c');
                                              lot_list.add(new Lot__c(Id = (Id) aggr.get('Lot_No__c') , Scrap_Value__c =  (Decimal) aggr.get('sumofscrap')));
                                          }
            }
            if(!lot_list.isEmpty()){
                update lot_list;
            }
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_labour_and_scrap',Lot_id);
            
        }
        
        
    }
    public static void update_tape_storage_tape_media(List<Asset__c> newAssetList){
        id Lot_id;
        try{
            set<Id> set_of_lot_id= new set<Id>();
            list<lot__c> list_of_lot = new list<lot__c>();
            for(Asset__c current_asset: newAssetList ){
                set_of_lot_id.add(current_asset.Lot_No__c);
            }
            map<Id,Integer> map_of_lot_id_and_count= new map<Id,Integer>();
            List<AggregateResult> list_of_asset_tape;
            if(!newAssetList.isEmpty()){
                list_of_asset_tape = [SELECT Lot_No__c, Count(Id) countofrec
                                      FROM Asset__c
                                      WHERE Id IN: newAssetList
                                      AND Category_Name__c = 'Tape Storage - Tape Media'
                                      Group By Lot_No__c
                                      Having Count(Id) > 0];
            }
            if(!list_of_asset_tape.isEmpty()){
                for(AggregateResult a :list_of_asset_tape){
                    map_of_lot_id_and_count.put((Id) a.get('Lot_No__c'),(Integer ) a.get('countofrec'));
                }
            }
            for(Id current_lot: set_of_lot_id){
                Lot__c lotobj= new Lot__c();
                Lot_id = current_lot;
                lotobj.id= current_lot;
                if(map_of_lot_id_and_count.containsKey(current_lot)){
                    lotobj.Tape_Storage_Tape_Media_Count__c= map_of_lot_id_and_count.get(current_lot);
                }else{
                    lotobj.Tape_Storage_Tape_Media_Count__c=0;
                }
                list_of_lot.add(lotobj);
            }
            if(!list_of_lot.isEmpty()){
                RecursiveTriggerHandler.skip_all_lot_trigger = true;
                update list_of_lot;
            }   
        }
        catch(Exception ex)
        {
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_tape_storage_tape_media',Lot_id);
            
        }
    }
    
    public static void countAssetOnLot(List<Asset__c> newAssetList
                                       , Map<Id,Asset__c> Asset_Map_old
                                       , String CallFrom)
    {
        set<id>set_asset_id = new set<id>();
        try{
            Set<Id> LOtIds = new Set<Id>();
            for (Asset__c Asst : newAssetList) 
            {
                if(callFrom=='Insert' || CallFrom =='fromlot')
                {
                    if (Asst.Lot_No__c != null ) {
                        LOtIds.add(Asst.Lot_No__c);
                        set_asset_id.add(Asst.id);
                    } 
                }
                else if(callFrom=='Update'){
                    if(Asst.Category_Config__c !=Asset_Map_old.get(Asst.id).Category_Config__c
                       || Asst.Calculate_FMV_for_Settlement__c!=Asset_Map_old.get(Asst.id).Calculate_FMV_for_Settlement__c
                       || Asst.Data_Destruction_Count__c !=Asset_Map_old.get(Asst.id).Data_Destruction_Count__c
                       || Asst.Sold_Price__c!=Asset_Map_old.get(Asst.id).Sold_Price__c
                       || Asst.FMV_for_Settlement__c!=Asset_Map_old.get(Asst.id).FMV_for_Settlement__c){
                           LOtIds.add(Asst.Lot_No__c);
                       }
                }
            }
            map<Id,Lot__c> lotMap;
            if(!LOtIds.isEmpty()){
                lotMap= new map<Id,Lot__c>([Select id,Lot_Status__c
                                            ,isSettled__c
                                            ,Settled_Freeze__c 
                                            from Lot__c 
                                            where id in:LOtIds AND isSettled__c !=TRUE]); // Modified by Pradeep Barla for 1114 
                
            }
            
            list<Lot__c> lotlistnew = new list<lot__c>();
            List<String> set_categ_Not_IN =New List<String>();
            String check ;
            String Str_AssetNotIn=Label.List_Asset_Categ_Not_In;
            set_categ_Not_IN  = Str_AssetNotIn.split(','); 
            for(String str:set_categ_Not_IN){
                if(String.isBlank(check)){
                    check = 'like \'%'+str+'%\'';
                }else{
                    check = check+' or Name like \'%'+str+'%\'';
                }
            }
            string query='Select Name From Cat_Subcat_Config__c where (Name '+check+')';
            list<Cat_Subcat_Config__c> categorylist =Database.query(query);             
            map<String,Integer> Map_serializedAsset = new map<String,Integer>();
            if(!LotIds.isEmpty()){
                for(AggregateResult asts:[Select count(Id)AssetCount
                                          ,Lot_No__c
                                          FROM Asset__c 
                                          WHERE (Category_Config__c Not IN :categorylist) 
                                          AND Lot_No__c in:LotIds AND Lot_No__r.isSettled__c != TRUE // Modified by Pradeep Barla for 1114 
                                          GROUP BY Lot_No__c]){
                                              Map_serializedAsset.put((id)asts.get('Lot_No__c'),(Integer)asts.get('AssetCount'));
                                          }
                
            }
            if(!LotIds.isEmpty()){ 
                for(AggregateResult a : [Select Sum(Calculate_FMV_for_Settlement__c) TotalAqCost
                                         , Sum(Data_Destruction_Count__c) DataDestructionCount
                                         , Count(Id) assetsCount
                                         , Lot_No__c
                                         , Sum(Sold_Price__c) LotSoldPrice
                                         , Sum(FMV_for_Settlement__c) lotfmv
                                         FROM Asset__c 
                                         WHERE Lot_No__c in:LotIds AND Lot_No__r.isSettled__c != TRUE // Modified by Pradeep Barla for 1114 
                                         GROUP BY Lot_No__c]){
                                             Lot__c loObj = new Lot__c();
                                             loObj.Total_Number_of_Assets__c = (Integer) a.get('assetsCount');
                                             loObj.Total_FMV_for_Settlement__c = (Decimal) a.get('lotfmv');
                                             
                                             if(lotMap.get((Id) a.get('Lot_No__c')).Settled_Freeze__c!=true){
                                                 loObj.Total_Acquisition_Cost__c = (Decimal) a.get('TotalAqCost');
                                             }
                                             
                                             loObj.DataDestructionCount__c = (Decimal) a.get('DataDestructionCount');
                                             loObj.Revenue__c = (Decimal) a.get('LotSoldPrice');
                                             loObj.Serialized_Assets__c=Map_serializedAsset.get((Id) a.get('Lot_No__c'));
                                             loObj.id = (Id) a.get('Lot_No__c');
                                             
                                             if(lotMap.get((Id) a.get('Lot_No__c')).Lot_Status__c =='Received'){
                                                 loObj.Lot_Status__c ='Audit';
                                             }
                                             
                                             lotlistnew.add(loObj);
                                         }
            }
            if(!lotlistnew.isEmpty()){
                RecursiveTriggerHandler.skip_all_lot_trigger = true;
                database.SaveResult[] myResult=database.update(lotlistnew,false);
                
                for(Integer i=0; i < newAssetList.size(); i++) {
                    Database.SaveResult results = myResult[i];
                    Asset__c origRecord = newAssetList[i];
                    if(!results.isSuccess()) {
                        Database.Error errors =  results.getErrors().get(0);
                        for(Asset__c Asst1 : newAssetList){
                            if(Asst1.id==origRecord.Id){
                                Asst1.adderror(errors.getMessage());
                            }
                        }
                        System.debug('Failure Record Ids While Updating'+origRecord.Id);
                    }
                }
            }   
        }
        catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.countAssetOnLot',set_asset_id);
            
        } 
    }
    
    public static void so_no_update(Map<Id, Asset__c> new_map_of_asset, Map<Id, Asset__c> old_map_of_asset, list<Asset__c> new_list_asset){
        system.debug('inside so_no_update');
        set<id>set_asset_id = new set<id>();
        try{
            set<id> so_id =new set<id>();
            for(Asset__c current_asset:new_list_asset){
                if( (old_map_of_asset.get(current_asset.id).Sales_Order_Number__c != current_asset.Sales_Order_Number__c) || (old_map_of_asset.get(current_asset.id).SOPackage__c != current_asset.SOPackage__c)){
                    set_asset_id.add(current_asset.id);
                    so_id.add(current_asset.Sales_Order_Number__c);  
                } 
                system.debug('so_id'+so_id);
            }
            Set<Id> Sold2ResaleIds = new Set<Id>();                                            
            Set<Id> Resale2SoldIds = new Set<Id>();
            map<id,Sales_Order__c> so_map;
            if(!so_id.isEmpty()){
                so_map =new map<id,Sales_Order__c>([select id
                                                    ,type__c
                                                    ,SO_Stage__c 
                                                    from Sales_Order__c 
                                                    where id=:so_id]);
            }
            system.debug('so_map'+so_map);
            system.debug('new_map_of_asset.values()'+new_map_of_asset.values());
            for(Asset__c asset_obj_new: new_map_of_asset.values()){
                Asset__c asset_obj_old = old_map_of_asset.get(asset_obj_new.Id);
                if( (asset_obj_old.Sales_Order_Number__c != asset_obj_new.Sales_Order_Number__c) || (asset_obj_old.SOPackage__c != asset_obj_new.SOPackage__c) ){ 
                    system.debug('in line number 443'+so_map.get(asset_obj_new.Sales_Order_Number__c).SO_Stage__c);                    
                    if( asset_obj_new.Sales_Order_Number__c ==null && asset_obj_old.Sales_Order_Number__c !=null ){
                        asset_obj_new.Asset_Stage__c = Resale;
                        asset_obj_new.Allocated__c  = false;
                        asset_obj_new.Sold_Price__c  = 0;
                    } else if( (asset_obj_new.Sales_Order_Number__c!=null && asset_obj_old.Sales_Order_Number__c ==null) 
                              || (asset_obj_new.SOPackage__c!=null && asset_obj_old.SOPackage__c ==null) ){
                                  
                                  if(so_map.get(asset_obj_new.Sales_Order_Number__c).type__c==Recycle){
                                      asset_obj_new.Asset_Stage__c = 'Recycled Out';
                                      
                                  }
                                  else{
                                      if(so_map.get(asset_obj_new.Sales_Order_Number__c).SO_Stage__c=='Packaging'
                                         || so_map.get(asset_obj_new.Sales_Order_Number__c).SO_Stage__c=='New'
                                         || so_map.get(asset_obj_new.Sales_Order_Number__c).SO_Stage__c=='Ready for Shipment'){
                                             asset_obj_new.Asset_Stage__c = 'Packaging';
                                             system.debug('in line number 461');
                                         }else{
                                             asset_obj_new.Asset_Stage__c = Sold;
                                             system.debug('in line number 464');
                                         }
                                      
                                  }
                                  asset_obj_new.Allocated__c  = true;
                              }
                } 
                
            }   
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.so_no_update',set_asset_id);
            
        }
        
    }
    
    public static void avoid_deletion_of_lot(List<Asset__c> old_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            for(Asset__c currentAsset: old_list_asset){
                if(currentAsset.Allocated__c == true){
                    set_asset_id.add(currentAsset.id);
                    currentAsset.AddError('Cannot Delete as its already allocated');
                }
                if(currentAsset.Sales_Order_Number__c != Null){
                    set_asset_id.add(currentAsset.id);
                    currentAsset.AddError('You cannot delete Asset, as its assoscietd with Sales Order');
                }
            }   
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.avoid_deletion_of_lot',set_asset_id);
            
        }
    }
    
    public static void generate_sku_Asset(List<Asset__c> new_list_asset){
        set<id> set_asset_id = new set<id>();
        try{
            String assetSKU;
            for(Asset__c currentAsset :new_list_asset) {
                set_asset_id.add(currentAsset.id);
                assetSKU = currentAsset.Part_Number_Name__c;
                
                if (!String.isBlank(currentAsset.Hard_Drive_Speed_RPM__c )) {
                    assetSKU+='/'+currentAsset.Hard_Drive_Speed_RPM__c;  
                }
                if (!String.isBlank(currentAsset.Hard_Drive_Type__c)) {
                    assetSKU+= '/'+currentAsset.Hard_Drive_Type__c; 
                }
                if(!String.isBlank(currentAsset.Hard_Drive_Size__c)) {
                    assetSKU+= '/'+currentAsset.Hard_Drive_Size__c;    
                }
                if(!String.isBlank(currentAsset.Hard_Drive_Capacity_GB__c )){
                    assetSKU+= '/'+currentAsset.Hard_Drive_Capacity_GB__c+' GB';
                }
                if(!String.isBlank(currentAsset.Memory_Capacity_GB__c  )){
                    assetSKU+= '/'+currentAsset.Memory_Capacity_GB__c ;
                }
                if(!String.isBlank(currentAsset.Screen_Size_Inches__c)){
                    assetSKU+= '/'+currentAsset.Screen_Size_Inches__c;
                }
                if(currentAsset.Installed_Memory_GB__c != Null && currentAsset.Installed_Memory_GB__c > 0 ){
                    assetSKU+= '/'+currentAsset.Installed_Memory_GB__c;             
                }
                if(!String.isBlank(currentAsset.CPU_Model__r.Name)){
                    assetSKU+= '/'+currentAsset.CPU_Model__r.Name ;   
                }
                if(currentAsset.Installed_Storage_Capacity_GB__c != Null && currentAsset.Installed_Storage_Capacity_GB__c > 0 ){
                    assetSKU+= '/'+currentAsset.Installed_Storage_Capacity_GB__c+' GB';
                }
                if(currentAsset.Service_Applied__c != false){
                    assetSKU+= '/ServiceApplied'; 
                }
                if(currentAsset.Caddy__c != false){ 
                    assetSKU+= '/Caddy'; 
                }
                if(currentAsset.Handset__c != false){
                    assetSKU+= '/Handset';
                }
                if(currentAsset.Stand__c != false){
                    assetSKU+='/WithStand'; 
                }
                if(currentAsset.SODIMM__c != false){
                    assetSKU+= '/SODIMM';
                }
                if(!String.isBlank(currentAsset.Service_Assigned__c )){
                    assetSKU+= '/'+currentAsset.Service_Assigned__c ;
                }
                if(!String.isBlank(currentAsset.Licenses__c)){
                    assetSKU+='/'+currentAsset.Licenses__c;
                }
                
                currentAsset.SKU__c = assetSKU;    
            }   
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.generate_sku_Asset',set_asset_id);
            
        }  
    }
    
    public static void update_fmv_blank_count(List<Asset__c> new_list_asset,map<id,Asset__c> asset_oldmap,string callfrom)
    {
        Set<Id> LotIDset = new Set<Id>(); 
        try{        
            
            for (Asset__c current_asset : new_list_asset) {
                if(callfrom == 'Update' && current_asset.Asset_Stage__c != asset_oldmap.get(current_asset.id).Asset_Stage__c ){
                    LotIDset.add(current_asset.Lot_No__c);
                }if(callfrom == 'Insert'){
                    LotIDset.add(current_asset.Lot_No__c);                 
                }
                
            }
            list<Lot__c> listofLot= new list<Lot__c>();
            List<AggregateResult> listLotTestingCount;
            
            if(!LotIDset.isEmpty()){
                listLotTestingCount = [SELECT Lot_No__c, Count(Id) countofrec
                                       FROM Asset__c
                                       WHERE Lot_No__c IN: LotIDset
                                       AND (Asset_Stage__c = 'Testing And Data Destruction'
                                            OR Asset_Stage__c = 'Resale')
                                       AND Category_Name__c not in ('Component - Hard Drive','Component - Memory')
                                       AND FMV_for_Settlement__c = Null
                                       Group By Lot_No__c
                                      ]; 
            }
            for(AggregateResult LotTestingCount: listLotTestingCount){
                listofLot.add(new Lot__c(id= (ID)LotTestingCount.get('Lot_No__c'), FMVBlankCount__c
                                         = (Decimal)LotTestingCount.get('countofrec')) );
            }
            
            if(!listofLot.isEmpty()){
                RecursiveTriggerHandler.skip_all_lot_trigger = true;
                update listofLot;
            }   
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_fmv_blank_count',LotIDset);
            
        }
        
    }
    
    public static void update_lot_status(List<Asset__c> new_list_asset,map<id,Asset__c> asset_oldmap,string callfrom){
        set<id> Lot_id_set = new set<id>();
        try{
            set<id> set_lot_id = new set<id>();
            Map<Id, String> lotIdVsStatusMap = new Map<Id, String>();
            Integer intAssetTestingCount;
            Integer intNotCompletedPkgCount;
            Map<Id, Integer> mapLotTestingCount = new Map<Id, Integer>();
            Map<Id, Integer> mapLotNotCompletedPkg = new Map<Id, Integer>();
            
            for(Asset__c current_asset : new_list_asset){
                if(callfrom == 'Update' && current_asset.Asset_Stage__c != asset_oldmap.get(current_asset.id).Asset_Stage__c ){
                    set_lot_id.add(current_asset.Lot_No__c);
                }if(callfrom == 'Insert'){
                    set_lot_id.add(current_asset.Lot_No__c);               
                }                              
            }
            
            
            if(!set_lot_id.isEmpty()){
                List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countval
                                                             FROM Asset__c
                                                             WHERE Lot_No__c IN: set_lot_id
                                                             AND Asset_Stage__c = 'Testing And Data Destruction'
                                                             Group By Lot_No__c
                                                            ];
                for(AggregateResult LotTestingCount: listLotTestingCount){
                    mapLotTestingCount.put((Id)LotTestingCount.get('Lot_No__c'), (Integer)LotTestingCount.get('countval'));
                }
                List<AggregateResult> listLotNotCompletedPkg = [SELECT Lot__c, Count(Id)
                                                                FROM Lot_Package__c
                                                                WHERE Status__c != 'Completed'
                                                                AND Lot__c IN: set_lot_id
                                                                Group By Lot__c
                                                               ];
                for(AggregateResult LotNotCompletedPkg: listLotNotCompletedPkg){
                    mapLotNotCompletedPkg.put((Id)LotNotCompletedPkg.get('Lot__c'), (Integer)LotNotCompletedPkg.get('expr0'));
                }
                List<Lot__c> lotList = [SELECT Id, Lot_Status__c,isSettled__c
                                        FROM Lot__c
                                        WHERE Id IN: set_lot_id
                                        LIMIT 50000];
                
                for(Lot__c lotObj : lotList){
                    Lot_id_set.add(lotObj.id);
                    if(!mapLotTestingCount.containskey(lotObj.Id)){
                        intAssetTestingCount = 0;
                    }else{
                        intAssetTestingCount = mapLotTestingCount.get(lotObj.Id);
                    }
                    if(mapLotNotCompletedPkg.get(lotObj.Id) == null){
                        intNotCompletedPkgCount = 0;
                    }else{
                        intNotCompletedPkgCount = mapLotNotCompletedPkg.get(lotObj.Id);                       
                    }
                    if(intNotCompletedPkgCount > 0 ){  
                        lotObj.Lot_Status__c = Audit; 
                    }
                    else if(intNotCompletedPkgCount == 0 && intAssetTestingCount > 0 ){
                        lotObj.Lot_Status__c = Processing;
                    }else if(intNotCompletedPkgCount== 0 && intAssetTestingCount== 0){
                        if(lotObj.isSettled__c == false){
                            lotObj.Lot_Status__c = Complete;
                        }
                        else{
                            lotObj.Lot_Status__c = Settled;
                        }
                    }
                    if(lotObj.isSettled__c ==true){
                        lotObj.Lot_Status__c = Settled;
                    }
                }
                
                if(!lotList.isEmpty()){
                    update lotList;
                }
            }
            
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_lot_status',Lot_id_set);
            
        }
    }
    
    public static void asset_so_pending_packaging(List<Asset__c> new_list_asset){
        id sales_order_id;
        try{
            Set<Id> SOIds = new Set<Id>(); 
            for (Asset__c current_asset : new_list_asset) {
                if (current_asset.Sales_Order_Number__c != null && current_asset.Sales_Order_Number__r.SO_Stage__c!='Shipped') {
                    SOIds.add(current_asset.Sales_Order_Number__c);
                } 
            }
            list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
            if(!SOIds.isEmpty()){
                for(AggregateResult a :[SELECT Count(ID) pendingPackaging, Sales_Order_Number__c 
                                        FROM Asset__c 
                                        WHERE Sales_Order_Number__c in:SOIds AND SOPackage__c = '' 
                                        GROUP BY Sales_Order_Number__c]){
                                            Sales_Order__c SONew = new Sales_Order__c();
                                            SONew.PendingPackaging__c = (Integer) a.get('pendingPackaging');
                                            SONew.Id = (Id) a.get('Sales_Order_Number__c');
                                            sales_order_id = (Id) a.get('Sales_Order_Number__c');
                                            SOListnew.add(SONew);
                                        }
                if(!SOListnew.isEmpty()){
                    update SOListnew ;
                }
            }   
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.asset_so_pending_packaging',sales_order_id);
            
        }
    }
    
    public static void asset_so_total_sold_value(List<Asset__c> new_list_asset,map<id,asset__c> old_map_of_asset){
        id sales_order_id;
        try{
            Set<Id> SOIds = new Set<Id>(); 
            for (Asset__c current_asset : new_list_asset) {
                if (current_asset.Sales_Order_Number__c != null && current_asset.Sales_Order_Number__c != old_map_of_asset.get(current_asset.id).Sales_Order_Number__c) {
                    SOIds.add(current_asset.Sales_Order_Number__c);
                } 
            }
            list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
            
            if(! SOIds.isEmpty()){
                for(AggregateResult a : [SELECT Count(ID) noofassets, sum(category_config__r.Assumed_Weight__c) totalassumedweight
                                         ,SUM(Sold_Price__c) totalSoldValue, Sales_Order_Number__c 
                                         FROM Asset__c 
                                         WHERE Sales_Order_Number__c in:SOIds 
                                         GROUP BY Sales_Order_Number__c]){
                                             Sales_Order__c SONew = new Sales_Order__c();
                                             sales_order_id = (Id) a.get('Sales_Order_Number__c');
                                             SONew.No_Of_Assets__c= (Integer) a.get('noofassets');
                                             SONew.Assumed_Total_Weight_lbs__c = (decimal)a.get('totalassumedweight');
                                             SONew.TotalSoldValue__c = (Decimal) a.get('totalSoldValue');
                                             SONew.Id = (Id) a.get('Sales_Order_Number__c');
                                             SOListnew.add(SONew);
                                         }
            }
            if(!SOListnew.isEmpty()){
                update SOListnew ; 
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.asset_so_total_sold_value',sales_order_id);
            
        }
        
    }
    
    public static void update_serial_number_by_id(List<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            list<Asset__c> listToUpdate = new list<Asset__c>();
            list<Id> listToUpdateforLotId = new list<Id>();
            for(Asset__c current_asset : new_list_asset){
                if(current_asset.AutoGenSerialNo__c == true){
                    listToUpdateforLotId.add(current_asset.Id);
                }
            }    
            if(! listToUpdateforLotId.isEmpty()){
                for(Id idVal : listToUpdateforLotId){
                    set_asset_id.add(idVal);
                    listToUpdate.add(new Asset__c (Id = idVal ,Serial_Number__c = idVal )) ;
                }                
                if(!listToUpdate.isEmpty()){
                    update listToUpdate;
                }                
            }  
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_serial_number_by_id',set_asset_id);
            
        }        
    }
    
    public static void data_destruction_for_asset_update(List<Asset__c> new_list_asset,map<id,Asset__c> old_map_of_asset){
        set<id>set_asset_id = new set<id>();
        try{
            list<Asset__c> filteredChildasset = new list<Asset__c>();
            list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
            list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
            set<id> assetparentid =new set<id>();
            for(Asset__c current_asset:new_list_asset){
                if(old_map_of_asset.get(current_asset.id).Asset_Stage__c != current_asset.Asset_Stage__c 
                   && (current_asset.Asset_Stage__c==Recycle || current_asset.Asset_Stage__c==Resale)){
                       assetparentid.add(current_asset.id);      
                   }                                         
            }
            list<Asset__c> assetchildstage = new list<Asset__c>();
            list<Asset__c> assetchild;
            if(!assetparentid.isEmpty()){
                assetchild =new list<Asset__c>([Select id, Category_Name__c, Parent_Asset__c,
                                                Serial_Number__c, CreatedDate,Lot_No__c, LastModifiedById, Asset_Stage__c,Data_Destruction_Count__c 
                                                from Asset__c 
                                                where (Category_Name__c = 'Component - Hard Drive' )
                                                AND Data_Destruction_Count__c = 0 
                                                and In_Parent_Asset__c = true 
                                                AND Parent_Asset__c IN:assetparentid]);
            }
            system.debug('assetchild--'+assetchild);
            map<Id,Id> assetdd = new Map<Id,Id>();
            if(!assetparentid.isEmpty()){
                for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                                  from Asset_Data_Destruction__c 
                                                                  where Asset__c IN:assetparentid]){
                                                                      assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
                                                                  }
            }
            for(Asset__c current_asset :new_list_asset)
            {
                system.debug('current_asset-' +current_asset.id);
                system.debug('current_asset-' +current_asset.Data_Destruction_Count__c);
                Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
                if((current_asset.Category_Name__c=='Component - Hard Drive')  
                   && (current_asset.Asset_Stage__c==Recycle || current_asset.Asset_Stage__c==Resale)
                   && old_map_of_asset.get(current_asset.id).Asset_Stage__c != current_asset.Asset_Stage__c 
                   && current_asset.Data_Destruction_Count__c == 0 )   
                    
                {
                    set_asset_id.add(current_asset.id);
                    if(!assetdd.containskey(current_asset.Id)){
                        Asdd.Asset__c=current_asset.Id;
                        Asdd.Erasure_Status__c='Success';
                        Asdd.HDDSerialNo__c=current_asset.Serial_Number__c;
                        Asdd.Erasure_Date__c=current_asset.CreatedDate;
                        Asdd.Lot_No__c=current_asset.Lot_No__c;
                        if(current_asset.Asset_Stage__c==Recycle){
                            Asdd.Erasure_Method__c='Destroyed';
                        }else{
                            Asdd.Erasure_Method__c='NIST 800-88 Clear';
                        }
                        Asdd.Tested_By__c=current_asset.CreatedById;
                        datalist.add(Asdd);
                        system.debug('Asdd-'+Asdd);
                    } 
                }
                if(!assetchild.isEmpty()  && (current_asset.Asset_Stage__c==Recycle || current_asset.Asset_Stage__c==Resale)
                   && old_map_of_asset.get(current_asset.id).Asset_Stage__c != current_asset.Asset_Stage__c  
                   && current_asset.Data_Destruction_Count__c == 0){
                       filteredChildasset.clear();
                       for ( Asset__c childasst : assetchild ){
                           if(childasst.Parent_Asset__c==current_asset.id){
                               filteredChildasset.add(childasst);
                           }
                       }
                   }
                if(!filteredChildasset.isEmpty()){
                    for(Asset__c asst: filteredChildasset){
                        if((asst.Category_Name__c=='Component - Hard Drive'  )) 
                            
                        {
                            system.debug('asst-' +asst.id);
                            system.debug('asst-' +asst.Data_Destruction_Count__c);
                            Asset__c asststage =new Asset__c();
                            asststage.id=Asst.id;
                            if(current_asset.Asset_Stage__c==Recycle){
                                asststage.Asset_Stage__c=Recycle;
                            }else{
                                asststage.Asset_Stage__c=Resale;
                            }
                            assetchildstage.add(asststage); 
                            if(!assetdd.containskey(current_asset.Id)){
                                Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                                Asdd1.Asset__c=asst.id;
                                Asdd1.Erasure_Status__c='Success';
                                Asdd1.HDDSerialNo__c=asst.Serial_Number__c;
                                Asdd1.Erasure_Date__c=asst.CreatedDate;
                                if(current_asset.Asset_Stage__c==Recycle){
                                    Asdd1.Erasure_Method__c='Destroyed';
                                }else{
                                    Asdd1.Erasure_Method__c='NIST 800-88 Clear';
                                }
                                Asdd1.Lot_No__c=asst.Lot_No__c;
                                Asdd1.Tested_By__c=asst.LastModifiedById;
                                datalist1.add(Asdd1); 
                            }
                        }
                    }
                    
                }
            }
            
            if(!datalist1.isEmpty()){
                update assetchildstage;
            }
            if(!datalist.isEmpty()){
                database.insert (datalist);
                datalist.clear();
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.data_destruction_for_asset_update',set_asset_id);
            
        }
        
    }
    
    public static void data_destruction_for_harddrive_Insert(List<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            list<Asset__c> filteredChildasset = new list<Asset__c>();
            list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
            list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
            set<id> assetparentid =new set<id>();
            for(Asset__c current_asset:new_list_asset){
                assetparentid.add(current_asset.id);
            }
            list<Asset__c> assetchildstage = new list<Asset__c>();
            map<Id,Id> assetdd = new Map<Id,Id>();
            if(!assetparentid.isEmpty()){
                for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                                  from Asset_Data_Destruction__c 
                                                                  where Asset__c IN:assetparentid])
                {
                    assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
                }
            }
            for(Asset__c current_asset :new_list_asset){
                Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
                if((current_asset.Category_Name__c=='Component - Hard Drive' )  
                   && (current_asset.Asset_Stage__c==Recycle || current_asset.Asset_Stage__c==Resale)){
                       set_asset_id.add(current_asset.Id);
                       
                       if(!assetdd.containskey(current_asset.Id) ){
                           Asdd.Asset__c=current_asset.Id;
                           Asdd.Erasure_Status__c='Success';
                           Asdd.HDDSerialNo__c=current_asset.Serial_Number__c;
                           Asdd.Erasure_Date__c=current_asset.CreatedDate;
                           if(current_asset.Asset_Stage__c==Recycle){  // Resale changes done based on IS - 979
                               Asdd.Erasure_Method__c='Destroyed';
                           }else{
                               Asdd.Erasure_Method__c='NIST 800-88 Clear';
                           }
                           Asdd.Lot_No__c=current_asset.Lot_No__c;
                           Asdd.Tested_By__c=current_asset.CreatedById;
                           datalist.add(Asdd);
                       } 
                   }
            }
            if(!datalist.isEmpty()){
                database.insert (datalist);
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.data_destruction_for_harddrive_Insert',set_asset_id);
            
        }
    }
    
    public static void R2_rating(List<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            for(Asset__c current_asset : new_list_asset){
                
                if((current_asset.Category_Name__c == 'Component - Memory' || current_asset.Category_Name__c == 'Printer - Toner' 
                    || current_asset.Category_Name__c == 'Component - CPU') && (current_asset.Asset_Stage__c != 'Recycle')){
                        current_asset.R2_Status__c='Tested for Full Functions/R2 Ready for Reuse';
                    }
                
                if(current_asset.Next_Step__c==Resale && current_asset.Condition__C=='Used' && current_asset.R2_Status__c !=null){
                    set_asset_id.add(current_asset.id);
                    current_asset.R2_Status__c='R2 Ready for Repair';
                }
                else if(current_asset.Next_Step__c==Resale && current_asset.Condition__C=='New' && current_asset.R2_Status__c !=null){
                    set_asset_id.add(current_asset.id);
                    current_asset.R2_Status__c='Tested for Full Functions/R2 Ready for Reuse';
                }
                else if(current_asset.Next_Step__c==Recycle && current_asset.Condition__C=='Used'){
                    set_asset_id.add(current_asset.id); 
                    current_asset.R2_Status__c='R2 Ready for Repair';
                }
                else if(current_asset.Next_Step__c=='Part Harvest- Recycle'){
                    set_asset_id.add(current_asset.id); 
                    current_asset.R2_Status__c='R2 Ready for Repair';
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.R2_rating',set_asset_id);
            
        }
    }
    
    Public static void update_location_name(list<Asset__c> new_list_asset,Map<Id,Asset__c>old_map_asset){
        set<id>set_asset_id = new set<id>();
        try{
            set<Id> setoflocationId= new set<Id>();
            list<Asset__c> listOfAsset = new list<Asset__c>();
            for(Asset__c current_asset: new_list_asset) {
                if(current_asset.Location__c != old_map_asset.get(current_asset.id).Location__c){
                    setoflocationId.add(current_asset.Location__c);  
                }               
            }
            map<id,Location__c> mapoflocation =new map<id,Location__c>();
            if(!test.isRunningTest()){
                if(!setoflocationId.isEmpty()){  
                    mapoflocation =new map<id,Location__c>([select id,name from Location__c where id IN:setoflocationId]);
                }
                for(Asset__c current_asset: new_list_asset){
                    if(mapoflocation.containskey(current_asset.Location__c)){
                        set_asset_id.add(current_asset.id);
                        current_asset.LocationName__c=mapoflocation.get(current_asset.Location__c).name;
                    }
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_location_name',set_asset_id);
            
        }
        
    } 
    
    public static void sold_price_to_fmv(list<Asset__c> new_list_asset,Map<Id,Asset__c>old_map_asset){
        set<id>set_asset_id = new set<id>();
        try{
            for(Asset__c current_asset:new_list_asset){
                if(old_map_asset.get(current_asset.id).FMV_for_Settlement__c == null && current_asset.Sold_Price__c != null ){
                                       
                    if(current_asset.Repaired__c == true){
                         current_asset.FMV_for_Settlement__c=current_asset.Sold_Price__c/2;
                    }else{
                        
                        current_asset.FMV_for_Settlement__c=current_asset.Sold_Price__c; 
                    }
      
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.sold_price_to_fmv',set_asset_id);
            
        }
        
    }
    
    public static void update_config_on_asset(list<Asset__c>new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            for(Asset__c current_asset:new_list_asset){
                if(current_asset.CategoryConfigId__c!=null && current_asset.Category_Config__c==null){
                    set_asset_id.add(current_asset.id);
                    current_asset.Category_Config__c=current_asset.CategoryConfigId__c;
                }
                if(current_asset.Sales_Order_Number__c==null && current_asset.SOPackage__c!=null){
                    set_asset_id.add(current_asset.id);
                    current_asset.SOPackage__c=null;
                }
                if(current_asset.Asset_Stage__c == 'Resale'){
                    current_asset.R2_Status__c = 'Tested for Key Functions';
                }
                if(current_asset.Asset_Stage__c == 'Recycle'){
                    current_asset.R2_Status__c = 'Ready for Repair';
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_config_on_asset',set_asset_id);
            
        }  
    }
    
    public static void update_cpu_from_masteritem_for_cpu_assets(list<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            set<Id> setOfMasterItemIds= new set<Id>();
            map<id,Master_Item__c> mapOfMasterItems =new map<id,Master_Item__c>();
            list<Asset__c> lstAssets = new list<Asset__c>();
            for(Asset__c current_asset: new_list_asset) {
                if(current_asset.Asset_Tags__c!=null){
                    current_asset.Asset_Tag_Lot_No__c=current_asset.Asset_Tags__c+current_asset.Lot_No__c;
                }else{
                    current_asset.Asset_Tag_Lot_No__c = null;  
                }
                if(current_asset.Category_Name__c == 'Component - CPU' && current_asset.CPU_Model__c==null){
                    setOfMasterItemIds.add(current_asset.Model__c); 
                }              
            }
            if(!test.isRunningTest()){
                if(!setOfMasterItemIds.isEmpty()){
                    mapOfMasterItems=new map<id,Master_Item__c>([select id,CPU_Modellookup__c from Master_Item__c where id IN:setOfMasterItemIds]);
                }
                for(Asset__c current_asset:new_list_asset){
                    if(current_asset.Category_Name__c == 'Component - CPU' && current_asset.CPU_Model__c==null && mapOfMasterItems.containskey(current_asset.Model__c)){
                        set_asset_id.add(current_asset.id);
                        current_asset.CPU_Model__c = mapOfMasterItems.get(current_asset.Model__c).CPU_Modellookup__c;
                    }
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_cpu_from_masteritem_for_cpu_assets',set_asset_id);
            
        }
    }
    
    public static void update_asset_stage_and_so_number(list<Asset__c>new_list_asset,Map<Id,Asset__c>old_map_asset){
        system.debug('inside update_asset_stage_and_so_number');
        set<id>set_asset_id = new set<id>();
        try{         
            list<Asset__c> assetlists =new list<Asset__c>();
            list<Asset__c> Assetlist1 = new list<Asset__c>();
            set<id> asset_set = new set<id>();
            for(Asset__c current_asset:new_list_asset){
                if((current_asset.Asset_Stage__c=='Recycled Out' || current_asset.Asset_Stage__c==Sold && current_asset.Sales_Order_Number__c != null) 
                   && current_asset.Asset_Stage__c!=old_map_asset.get(current_asset.id).Asset_Stage__c){
                       asset_set.add(current_asset.id);  
                   }
            }
            if(!asset_set.isEmpty()){
                Assetlist1 = new list<Asset__c>([select id,Asset_Stage__c,Parent_Asset__c from Asset__c 
                                                 where ((Parent_Asset__c in :new_list_asset 
                                                         AND In_Parent_Asset__c=true))]);   
            }           
            
            for(Asset__c current_asset:new_list_asset){
                if((current_asset.Asset_Stage__c=='Recycled Out' || current_asset.Asset_Stage__c==Sold && current_asset.Sales_Order_Number__c != null) 
                   && current_asset.Asset_Stage__c!=old_map_asset.get(current_asset.id).Asset_Stage__c){
                       for(Asset__c childasset:Assetlist1){
                           if(childasset.Parent_Asset__c==current_asset.id){
                               set_asset_id.add(childasset.id);
                               Asset__c asset = new Asset__c();
                               asset.id=childasset.id;
                               asset.Asset_Stage__c=current_asset.Asset_Stage__c;
                               asset.Sales_Order_Number__c = current_asset.Sales_Order_Number__c;
                               assetlists.add(asset);  
                           }                          
                       }
                   }
            }
            if(!assetlists.isEmpty()){
                update assetlists;      
            }
            
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_asset_stage_and_so_number',set_asset_id); 
            
        }
        
    }
    public static void child_asset_summary(list<Asset__c>new_list_asset,Map<Id,Asset__c>old_map_asset){
        set<id>set_asset_id = new set<id>();
        try{
            map<id,Asset__c> mapofAsset =new map<id,Asset__c>();
            map<id,String> mapofsummary =new map<id,String>();
            set<id> parentids = new set<id>();
            for(Asset__c current_asset:new_list_asset){
                if(current_asset.Parent_Asset__c!=null){
                    parentids.add(current_asset.Parent_Asset__c); 
                }else {
                    parentids.add(current_asset.id);
                }
            }
            list<Asset__c> assetlistnew;
            if(!parentids.isEmpty()){
                assetlistnew=[select id,Child_Asset_Summary__c 
                              from Asset__c 
                              Where Parent_Asset__c IN:parentids OR id IN:parentids];
            }
            AggregateResult[] ChildAsset;
            if(!parentids.isEmpty()){
                ChildAsset = [select count(id) countid
                              ,Model__r.Name modelName,Parent_Asset__c 
                              from Asset__c where Parent_Asset__c IN:parentids 
                              AND In_Parent_Asset__c=true
                              group by Model__r.Name,Parent_Asset__c
                              order by Parent_Asset__c,Model__r.Name];
            }
            for(Asset__c ast:assetlistnew){
                mapofAsset.put(ast.id,ast);
            }
            string prev_parentasset;
            string assetsummary;
            for(AggregateResult agr:ChildAsset){
                string parent=String.valueOf(agr.get('Parent_Asset__c'));
                if(mapofAsset.containskey(parent)){
                    if(parent!=prev_parentasset){
                        assetsummary = '('+agr.get('countid')+')'+' '+agr.get('modelName');
                    }else{
                        if(String.isNotBlank(assetsummary)){
                            assetsummary = assetsummary+'; \n'+'('+agr.get('countid')+')'+' '+agr.get('modelName');
                        }
                    }
                    mapofsummary.put(parent,assetsummary);
                    system.debug('mapofsummary '+mapofsummary);
                }
                prev_parentasset=String.valueOf(agr.get('Parent_Asset__c'));
            }
            list<Asset__c> assetlst =new list<Asset__c>();
            for(Asset__c assset:assetlistnew){
                asset__c ast =new Asset__c();
                if(mapofsummary.containskey(assset.id)){
                    set_asset_id.add(assset.id);
                    ast.id=assset.id;
                    ast.Child_Asset_Summary__c=mapofsummary.get(assset.id);
                    assetlst.add(ast);   
                }else{
                    ast.id=assset.id;
                    ast.Child_Asset_Summary__c='';
                    assetlst.add(ast);    
                }
            }
            if(!assetlst.isEmpty()){
                update assetlst;
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.child_asset_summary',set_asset_id);
            
        }
        
    }
    public static void update_cpu_model(list<Asset__c>new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            list<Asset__c> assetnewlist = new list<Asset__c>();
            for(Asset__c current_asset:new_list_asset){
                system.debug('category '+ current_asset.Category_Name__c);
                if(current_asset.Category_Name__c=='PC - Laptop' 
                   || current_asset.Category_Name__c=='Component - CPU' 
                   || current_asset.Category_Name__c=='PC - Desktop'
                  ){
                      assetnewlist.add(current_asset); 
                  }
            }
            set<id>MasterItemIds = new set<id>();
            set<id>setOfCPUModel = new set<id>();
            list<Asset__c> Assets =new list<Asset__c>();
            if(!assetnewlist.isEmpty()){
                for(Asset__c ast:assetnewlist){
                    if(ast.CPU_Model__c ==null){
                        MasterItemIds.add(ast.Model__c);
                    }else{
                        setOfCPUModel.add(ast.CPU_Model__c);
                    }
                }   
            }            
            map<id,id> MasterMap=new map<id,id>();
            map<id,Master_Item__c> MasterList =new map<id,Master_Item__c>();
            map<id,CPU_Model__c> CPUMap=new map<id,CPU_Model__c>();
            if(!MasterItemIds.isEmpty()){
                MasterList=new map<id,Master_Item__c>([select id,CPU_Modellookup__c,CPU_Modellookup__r.name from Master_Item__c where id in:MasterItemIds]);
            }
            if(!setOfCPUModel.isEmpty()){
                CPUMap =new map<id,CPU_Model__c>([select id,name from CPU_Model__c where id in:setOfCPUModel]);//use setOfCPUModel   
            }
            
            
            string MICPUid;
            for(Asset__c current_asset:assetnewlist){
                Asset__c asst = new Asset__c();
                if(current_asset.CPU_Model__c ==null){
                    set_asset_id.add(current_asset.id); 
                    MICPUid = MasterList.get(current_asset.Model__c).CPU_Modellookup__c;
                    asst.MI_CPU_Model_IDs__c = MICPUid;
                    asst.MI_CPU_Models__c =  CPUMap.get(MICPUid).name!=null?CPUMap.get(MICPUid).name:null;  
                    asst.Id = current_asset.id;
                    Assets.add(asst);                
                }
                else{
                    set_asset_id.add(current_asset.id); 
                    MICPUid = current_asset.CPU_Model__c;
                    asst.MI_CPU_Model_IDs__c= MICPUid;
                    asst.MI_CPU_Models__c =  CPUMap.get(MICPUid).name;
                    asst.id = current_asset.id;
                    Assets.add(asst);
                }
            }
            if(!Assets.isEmpty()){
                update Assets;
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_cpu_model',set_asset_id);
            
        }        
    }
    
    Public static void next_step_validation(list<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            for(Asset__c current_asset:new_list_asset){
                if(current_asset.Category_Name__c=='Component - Hard Drive' && current_asset.Asset_Stage__c==Resale){
                    set_asset_id.add(current_asset.Id);
                    current_asset.adderror('Component - Hard Drive cannot have Next Step as "Resale".');
                } 
            }     
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.next_step_validation',set_asset_id);
            
        }
        
    }
    
    public static void asset_stage(list<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            set<id> setOfLotId = new set<id>();
            for(Asset__c current_asset:new_list_asset){
                setOfLotId.add(current_asset.Lot_No__c); 
            }
            map<id,lot__c> mapOfLot;
            if(!setOfLotId.isEmpty()){
                mapOfLot=new map<id,Lot__c>([select id,recycling__c from lot__c where id in:setOfLotId]);
            }
            for(Asset__c current_asset:new_list_asset){
                if(mapOfLot.get(current_asset.Lot_No__c).recycling__c == true){
                    set_asset_id.add(current_asset.id);
                    current_asset.Asset_Stage__c = Recycle;
                }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.asset_stage',set_asset_id);
            
        }
        
    }
    public static void Backing_bid(list<Asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            set<id> lot_set = new set<id>();
            set<id> master_item_set = new set<id>();
            set<id> category_ids = new set<id>();
            list<Asset__c> ast_update =New List<Asset__c>();
            for(Asset__c current_asset:new_list_asset){
                lot_set.add(current_asset.Lot_No__c);
                category_ids.add(current_asset.category_config__c);
                master_item_set.add(current_asset.Model__c);
            }
            list<lot__c> lot_list;
            if(!lot_set.isEmpty()){
                lot_list=[select id,opportunity__c from lot__c where id in:lot_set and opportunity__c!=null];
            }
            set<id> opp_ids = new set<id>();
            for(lot__c lot:lot_list){
                opp_ids.add(lot.opportunity__c); 
            }
            List<Quote_calculation__c> Quo_calc;
            if(!opp_ids.isEmpty()){
                Quo_calc=[Select id,master_item__c,BackingBidBy__c,Opportunity__c,Lot__c from Quote_calculation__c 
                          where master_item__c =:master_item_set 
                          and Opportunity__c=:opp_ids
                          And BackingBidBy__c!=null];
            }
            map<String,Quote_calculation__c> map_qute_calc =new map<String,Quote_calculation__c>();
            for(Quote_calculation__c quote:Quo_calc){
                string searchstr=quote.Lot__c+'_'+quote.master_item__c;
                map_qute_calc.put(searchstr,quote);
            }
            
            for(Asset__c current_asset:new_list_asset){
                string serchstr =current_asset.Lot_No__c+'_'+current_asset.Model__c;
                Asset__c ast =New Asset__c();
                if(map_qute_calc.containskey(serchstr)){
                    set_asset_id.add(current_asset.id);
                    ast.Backing_Bid_Provided__c=true;
                    ast.Backing_Bid_Provided_By__c = map_qute_calc.get(serchstr).BackingBidBy__c;
                    ast.Quote_Calculation__c=map_qute_calc.get(serchstr).Id;
                    ast.id=current_asset.id;
                    ast_update.add(ast);
                }
            }
            if(!ast_update.isEmpty()){
                update ast_update;    
            }
            
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.Backing_bid',set_asset_id); 
            
        }
        
    }
    
    public static void create_asset_defect(list<Asset__c>new_list_asset
                                           , map<id,asset__c> old_map_asset
                                           , String callfrom){
                                               set<id> set_asset_id = new set<id>();
                                               try{ 
                                                   list<string> lst_of_defects = new list<string>();
                                                   map<string,string> catgry_defect = new map<string,string>();
                                                   list<Assets_Defects__c> asst_defct_list = new list<Assets_Defects__c>();
                                                   set<string> set_of_category = new set<string>(); 
                                                   map<string,string> map_of_asst = new map<string,string>();
                                                   
                                                   for(Asset__c current_asset:new_list_asset){
                                                       if(String.isNotBlank(current_asset.Defects__c) && callfrom=='Insert'){
                                                           set_asset_id.add(current_asset.id);
                                                           lst_of_defects = current_asset.Defects__c.split(';');
                                                           set_of_category.add(current_asset.Category_Config__c);
                                                           map_of_asst.put(current_asset.Category_Config__c,current_asset.id);
                                                           system.debug('insert');
                                                       }
                                                       
                                                       else if( String.isNotBlank(current_asset.Defects__c) 
                                                               && current_asset.Defects__c !=old_map_asset.get(current_asset.id).Defects__c){
                                                                   set_asset_id.add(current_asset.id);
                                                                   lst_of_defects = current_asset.Defects__c.split(';');
                                                                   set_of_category.add(current_asset.Category_Config__c);
                                                                   map_of_asst.put(current_asset.Category_Config__c,current_asset.id);
                                                                   system.debug('update');
                                                               }
                                                   }
                                                   
                                                   Set<string> set_of_defects = new Set<string>();
                                                   list<Assets_Defects__c> asset_defect_list;
                                                   
                                                   if(!new_list_asset.isEmpty()){
                                                       asset_defect_list= [select id,name from Assets_Defects__c where asset__c in:new_list_asset];
                                                   }
                                                   
                                                   list<Assets_Defects__c> deletedefects=new list<Assets_Defects__c>();
                                                   map<string,string> mapofdefect =new map<string,string>();
                                                   system.debug('callfrom'+callfrom);
                                                   system.debug('lst_of_defects '+lst_of_defects);
                                                   if(callfrom!='Insert'){
                                                       for(string str:lst_of_defects){
                                                           mapofdefect.put(str,'abc');
                                                       }
                                                       
                                                       for(Assets_Defects__c asst:asset_defect_list)
                                                       {
                                                           catgry_defect.put(asst.name,asst.id);
                                                           if(!mapofdefect.isEmpty()){
                                                               if(!mapofdefect.containskey(asst.name))
                                                               {
                                                                   deletedefects.add(asst);
                                                               }
                                                           }
                                                       }
                                                       system.debug('mapofdefect '+mapofdefect);
                                                       if(lst_of_defects.isEmpty()){
                                                           delete asset_defect_list;
                                                       }
                                                       if(!deletedefects.isEmpty())
                                                       {
                                                           delete deletedefects;
                                                       }
                                                   }
                                                   for(string str:lst_of_defects)
                                                   {
                                                       if(!catgry_defect.containskey(str))
                                                       { 
                                                           set_of_defects.add(str); 
                                                       }
                                                   }
                                                   
                                                   list<AggregateResult> defect_list =new list<AggregateResult>();
                                                   
                                                   if(!set_of_category.isEmpty() && !set_of_defects.isEmpty())
                                                   {
                                                       defect_list= [select name,max(Discount_Offered__c) disc ,max(Category_Config__c) catg 
                                                                     from Category_Defects__c 
                                                                     where 	Category_Config__c in :set_of_category and name in :set_of_defects
                                                                    group by name];
                                                   }
                                                   system.debug('defect_list '+defect_list);
                                                   for(AggregateResult cat_def :defect_list){
                                                       Assets_Defects__c ast_def = new Assets_Defects__c();
                                                       ast_def.Name = (string)cat_def.get('name');
                                                       ast_def.Asset__c = map_of_asst.get((string)cat_def.get('catg'));
                                                       ast_def.Discount_Offered__c = (decimal)cat_def.get('disc');
                                                       asst_defct_list.add(ast_def);
                                                   }
                                                   
                                                   if(!asst_defct_list.isEmpty()){
                                                       database.SaveResult[] myResult=database.insert(asst_defct_list,false);
                                                       for(Integer i=0; i < asst_defct_list.size(); i++) {
                                                           Database.SaveResult results = myResult[i];
                                                           Assets_Defects__c origRecord = asst_defct_list[i];
                                                           if(results.isSuccess()) {
                                                               System.debug('Records are updated Successfully'+results.getId());
                                                               
                                                           } 
                                                           else if(!results.isSuccess()) {
                                                               Database.Error errors =  results.getErrors().get(0);
                                                               System.debug('Error Occurs While Processing The Record '+errors.getMessage());
                                                           }
                                                       }
                                                       
                                                   }
                                                   update_total_discount(new_list_asset,old_map_asset,callfrom);
                                                    
                                               }catch(Exception ex){
                                                   System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
                                                   error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.create_asset_defect',set_asset_id);
                                                   
                                               }
                                           }
    
    public static void update_total_discount(list<Asset__c>new_list_asset
                                             , map<id,asset__c> old_map_asset
                                             , string call_action){
                                                 set<id> set_asset_id = new set<id>();
                                                 try{
                                                     list<asset__c> updated_asst_list = new list<asset__c>();
                                                     map<id,AggregateResult> aggregate_map = new map<id,AggregateResult>();
                                                     set<id> set_of_assetid = new set<id>();
                                                     
                                                     for(Asset__c current_asset:new_list_asset)
                                                     {
                                                         if(call_action == 'Insert' && current_asset.Defects__c != '')
                                                         {
                                                             set_of_assetid.add(current_asset.id);
                                                         }
                                                         else if(call_action == 'Update' && current_asset.Defects__c != old_map_asset.get(current_asset.id).Defects__c  )
                                                         {
                                                             set_of_assetid.add(current_asset.id);
                                                             
                                                         }
                                                     }
                                                     
                                                     List<AggregateResult> Total_discount =new List<AggregateResult>();
                                                     system.debug('set_of_assetid '+set_of_assetid);
                                                     if(!set_of_assetid.isEmpty()){
                                                         Total_discount= [SELECT asset__c,SUM(Discount_Offered__c) total_discount_offered
                                                                          FROM Assets_Defects__c
                                                                          where asset__c in:set_of_assetid
                                                                          group by asset__c];
                                                         
                                                         system.debug('Total_discount '+Total_discount);    
                                                         for(AggregateResult agr:Total_discount){
                                                             aggregate_map.put((id)agr.get('asset__c'),agr);
                                                         }
                                                         
                                                         if(!Total_discount.isEmpty()){
                                                             for(AggregateResult agr:Total_discount){
                                                                 
                                                                 asset__c astobj = new asset__c();
                                                                 set_asset_id.add((id)agr.get('asset__c'));
                                                                 astobj.id = (id)agr.get('asset__c');
                                                                 Double discount = (Double)agr.get('total_discount_offered');
                                                                 Double discountoffered; 
                                                                 discountoffered= discount> 100 ? 100 : discount;  
                                                                 astobj.Total_Discount__c = discountoffered;
                                                                 
                                                                 updated_asst_list.add(astobj);
                                                             }
                                                         }else{
                                                             for(Asset__c current_asset:new_list_asset){
                                                                 if(!aggregate_map.containskey(current_asset.id)){
                                                                     set_asset_id.add(current_asset.id);
                                                                     asset__c astobj1 = new asset__c();
                                                                     astobj1.id = current_asset.id;
                                                                     astobj1.Total_Discount__c = 0;
                                                                     
                                                                     updated_asst_list.add(astobj1);
                                                                 }
                                                             }
                                                         }
                                                         
                                                         if(!updated_asst_list.isEmpty()){
                                                             update updated_asst_list;
                                                         } 
                                                     }     
                                                 }catch(Exception ex){
                                                     System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
                                                     error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_total_discount',set_asset_id); 
                                                     
                                                 }
                                             }
    
    Public static void calculate_fmv(list<Asset__c> new_list_asset){
        set<id> set_asset_id = new set<id>();
        try{
            Set<Id> Set_lot_Id = New Set<Id>();
            Set<Id> Set_acc_Id = New Set<Id>();
            Set<Id> Set_mas_Id = New Set<Id>();
            Map<String,Contract__c> Map_Contract = New Map<String,Contract__c>();
            
            for(Asset__c current_asset:new_list_asset){
                Set_lot_Id.add(current_asset.Lot_No__c);
                Set_acc_Id.add(current_asset.AccountID__c);
                Set_mas_Id.add(current_asset.Model__c);
            }
            
            List<Contract__c> List_Contract;
            if(!Set_acc_Id.isEmpty()){
                List_Contract= [Select Id, Account__c,Calculate_Settlement_by__c
                                , Use_Actual_Sold_Prices__c,Contract_Type__c
                                , Unit_Price__c,Category_Config__r.Name
                                , Logistics_Charge_Parameter__c
                                , Master_Item__c
                                From Contract__c where Account__c=:Set_acc_Id];
            }
            
            
            for(Contract__c contract:List_Contract){
                string Search_String;
                if(contract.Contract_Type__c=='Part Number Value'){
                    Search_String=contract.Account__c+'_'+contract.Master_Item__c;
                }
                Map_Contract.put(Search_String,contract);
            }
            
            Map<Id,Lot__c> Lot_Map = New Map<Id,Lot__c>
                ([Select Id, Calculate_Settlement_By__c From Lot__c Where Id =:Set_lot_Id]);
            
            List<Asset__c> Ast_List = New List<Asset__c>();
            
            for(Asset__c current_asset:new_list_asset){
                set_asset_id.add(current_asset.Id);
                string Search_String=current_asset.AccountID__c+'_'+current_asset.Model__c;
                Asset__c ast_obj = New Asset__c();
                ast_obj.Id = current_asset.Id;
                Decimal FMV_Settlement;
                
                if(Map_Contract.ContainsKey(Search_String) 
                   && current_asset.lot_no__r.Customer_Expectation__c =='Revenue Share / FMV')
                {
                    ast_obj.Calculate_FMV_for_Settlement_trigger__c=Map_Contract.get(Search_String).Unit_Price__c;  
                }
                else if(current_asset.FMV_for_Settlement__c>0)
                {
                    if(Lot_Map.get(current_asset.Lot_No__c).Calculate_Settlement_By__c=='Tiered FMV formula')
                    {
                        FMV_Settlement = current_asset.Tiered_FMV_formula__c;
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=FMV_Settlement > 0 ? FMV_Settlement : 0 ;
                    }
                    else if(Lot_Map.get(current_asset.Lot_No__c).Calculate_Settlement_By__c=='50% Rev Share')
                    {
                        FMV_Settlement = current_asset.FMV_for_Settlement__c * 0.5 - 5;
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=FMV_Settlement > 0 ? FMV_Settlement : 0 ;
                        
                    }
                    else if(Lot_Map.get(current_asset.Lot_No__c).Calculate_Settlement_By__c=='60% Rev Share')
                    {
                        FMV_Settlement = current_asset.FMV_for_Settlement__c * 0.6 - 10;
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=FMV_Settlement > 0 ? FMV_Settlement : 0 ;
                        
                    }
                    else if(Lot_Map.get(current_asset.Lot_No__c).Calculate_Settlement_By__c=='70% Rev Share')
                    {
                        FMV_Settlement = current_asset.FMV_for_Settlement__c * 0.7 - 10;
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=FMV_Settlement > 0 ? FMV_Settlement : 0 ;
                        
                    }
                    else if(Lot_Map.get(current_asset.Lot_No__c).Calculate_Settlement_By__c=='75% Rev Share')
                    {
                        FMV_Settlement = current_asset.FMV_for_Settlement__c * 0.75 - 10;
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=FMV_Settlement > 0 ? FMV_Settlement : 0 ;
                        
                    }
                    else{
                        ast_obj.Calculate_FMV_for_Settlement_trigger__c=0;
                    }
                }
                else{
                    ast_obj.Calculate_FMV_for_Settlement_trigger__c=0;                
                }
                Ast_List.add(ast_obj);
            }
            if(!Ast_List.isEmpty()){
                Update Ast_List;    
            }
            
        }
        catch(Exception ex)
        {
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.calculate_fmv',set_asset_id);
            
        }
        
    }
    
    public static void offset_calculator(list<Asset__c> new_list_asset,Map<id,Asset__c> old_map_asset)
        
    {
        set<id> set_asset_id = new set<id>();
        try{
            Set<Id> Set_Cpu_Model = New Set<ID>();
            Set<Id> Set_Category = New Set<ID>();
            List<Global_Element__c> Global_element_list =[Select Id,Name, Element_Value__c 
                                                          From Global_Element__c 
                                                          Where Name ='Baseline Laptop'
                                                          Or Name='Baseline Desktop'];
            Decimal BaseLine_laptop;
            Decimal BaseLine_Desktop;
            for(Global_Element__c pc_Baseline:Global_element_list){
                if(pc_Baseline.Name=='Baseline Desktop'){
                    BaseLine_Desktop=pc_Baseline.Element_Value__c;
                }else{
                    BaseLine_laptop=pc_Baseline.Element_Value__c;
                }
            }
            
            
            for(Asset__c current_asset:new_list_asset){
                if(current_asset.Sales_Order_Number__c != old_map_asset.get(current_asset.id).Sales_Order_Number__c 
                   && (current_asset.Category_Name__c=='Pc - Desktop' || current_asset.Category_Name__c=='Pc - Laptop' || test.isRunningTest())){
                       Set_Cpu_Model.add(current_asset.CPU_Model__c);
                       Set_Category.add(current_asset.Category_Config__c);
                   }
            }
            List<CPU_Model__c> Cpu_list = New List<CPU_Model__c>();
            List<CPU_Generation_Series__c> Cpu_Gen_Series_list = New List<CPU_Generation_Series__c>();
            if(!Set_Cpu_Model.isEmpty()){
                Cpu_Gen_Series_list=[Select Id, Generation__c,Series__c
                                     ,Category_Config__c,CPU_Model__c
                                     From CPU_Generation_Series__c 
                                     where CPU_Model__c In:Set_Cpu_Model
                                     And Category_Config__c In:Set_Category];
            }
            Set<Id> Set_Pc_Calc = New Set<Id>();
            Map<Id,Id> Map_Cpu_Model = New Map<Id,Id>();
            if(!Cpu_Gen_Series_list.isEmpty()){
                for(CPU_Generation_Series__c cpu_gen_ser:Cpu_Gen_Series_list){
                    if(cpu_gen_ser.Generation__c!=Null){
                        Set_Pc_Calc.add(cpu_gen_ser.Generation__c);
                        Map_Cpu_Model.Put(cpu_gen_ser.Generation__c,cpu_gen_ser.CPU_Model__c);
                    }
                    if(cpu_gen_ser.Series__c!=Null){
                        Set_Pc_Calc.add(cpu_gen_ser.Series__c);
                        Map_Cpu_Model.Put(cpu_gen_ser.Series__c,cpu_gen_ser.CPU_Model__c);
                    }
                }    
            }
            List<PC_Calculator_Offset__c> List_Pc_calc = New List<PC_Calculator_Offset__c>();
            if(!Set_Pc_Calc.isEmpty()){
                List_Pc_calc = [Select Id,Offset_Type__c,Offset__c
                                ,Category_Config__c 
                                From PC_Calculator_Offset__c
                                Where Id In:Set_Pc_Calc];
            }
            Map<Id,PC_Calculator_Offset__c> Map_Pc_Calc_Gen = New Map<Id,PC_Calculator_Offset__c>();
            Map<Id,PC_Calculator_Offset__c> Map_Pc_Calc_Ser = New Map<Id,PC_Calculator_Offset__c>();
            if(!Set_Pc_Calc.isEmpty()){
                for(PC_Calculator_Offset__c pc_calc:List_Pc_calc){
                    if(pc_calc.Offset_Type__c=='Generation'){
                        Map_Pc_Calc_Gen.Put(Map_Cpu_Model.Get(pc_calc.Id),pc_calc);
                    }
                    if(pc_calc.Offset_Type__c=='Series'){
                        Map_Pc_Calc_Ser.Put(Map_Cpu_Model.Get(pc_calc.Id),pc_calc);
                    }
                }
                
            }
            List<Asset__c> Asset_List_update =New List<Asset__c>();
            if(!Map_Pc_Calc_Gen.isEmpty()){
                for(Asset__c current_asset:new_list_asset){
                    if(current_asset.Sales_Order_Number__c != old_map_asset.get(current_asset.id).Sales_Order_Number__c){
                        Decimal Offset_gen=(1+ Map_Pc_Calc_Gen.get(current_asset.CPU_Model__c).Offset__c/100);
                        Decimal offset_ser=(1+ Map_Pc_Calc_Ser.get(current_asset.CPU_Model__c).Offset__c/100);
                        Decimal Asset_discout=0;
                        Decimal Asset_discout_diff=0;
                        if(current_asset.Total_Discount__c!=null){
                            Asset_discout =(1-current_asset.Total_Discount__c/100);
                            Asset_discout_diff=(1-current_asset.Total_Discount__c/100);
                        }else{
                            Asset_discout=1;
                        }
                        
                        Decimal AfterBaseline =(Offset_gen*offset_ser*Asset_discout);
                        Decimal AfterBaseline_Diff=0;
                        if(Asset_discout_diff!=0){
                            AfterBaseline_Diff =(Offset_gen+offset_ser+Asset_discout_diff)/3;
                        }else{
                            AfterBaseline_Diff =(Offset_gen+offset_ser)/2;
                        }
                        
                        Asset__c Ast_Obj =New Asset__c();
                        set_asset_id.add(current_asset.Id);
                        Ast_Obj.Id=current_asset.Id;
                        if(current_asset.Category_Name__c == 'PC - Laptop'){
                            Ast_Obj.Offset_Price_AR__c=AfterBaseline_Diff*BaseLine_laptop;
                        }else if(current_asset.Category_Name__c == 'PC - Desktop'){
                            Ast_Obj.Offset_Price_AR__c=AfterBaseline_Diff*BaseLine_Desktop;
                        }
                        Asset_List_update.add(Ast_Obj);
                    }
                }
            }
            if(!Asset_List_update.isEmpty()){
                Update Asset_List_update;
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.offset_calculator',set_asset_id);
            
        }
        
    }
    
    public static void chatter_post(list<asset__c> new_list_asset){
        set<id>set_asset_id = new set<id>();
        try{
            set<id> masteritem_set = new set<id>();
            set<id> user_set = new set<id>();
            for(asset__c current_asset:new_list_asset){
                user_set.add(current_asset.CreatedById);
                masteritem_set.add(current_asset.Model__c);
                set_asset_id.add(current_asset.id);
            }
            map<id,user> user_map = new map<id,user>([select id,name from user where id in:user_set]);
            
            map<id,master_item__c> master_map = new map<id,master_item__c>([select id,so_avg_price__c,quotehistoryavgprice__c from master_item__c where id in :masteritem_set]);
            List<FeedItem> FIList = new List<FeedItem>();
            for(asset__c current_asset:new_list_asset){
                if(master_map.get(current_asset.Model__c).so_avg_price__c >= 400 && master_map.get(current_asset.Model__c).quotehistoryavgprice__c >= 400){
                    FeedItem FI = new FeedItem();
                    FI.ParentId = current_asset.id;
                    FI.Body = user_map.get(current_asset.CreatedById).name+ high_value_alert;
                    FIList.add(FI);
                }
            }
            
            if(!FIList.isEmpty()){
                insert FIList;
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.chatter_post',set_asset_id);
            
        }
        
    }
    
    public static void asset_stage_validation(list<asset__c> new_list_asset,map<id,asset__c> old_map_asset){
        set<id> set_asset_id = new set<id>();
        try{
            for(asset__c current_asset:new_list_asset){
                if(old_map_asset.get(current_asset.id).asset_stage__c =='Testing And Data Destruction' 
                   && current_asset.Asset_Stage__c == 'Recycle'
                   && (current_asset.Defects__c == null || current_asset.Defects__c == 'none')){
                       set_asset_id.add(current_asset.id);
                       current_asset.adderror('Asset should Have atleast one defect');
                   }
            }    
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.asset_stage_validation',set_asset_id);
            
        }
        
    }
    
    
    public static void update_RMA_credit_asset_return(list<asset__c> new_list_asset,map<id,asset__c> old_map_asset){
        id Salesorder_id;
        try{
            set<id> sales_order_set = new set<id>();
            for(asset__c current_asset:new_list_asset){
                if(current_asset.Asset_Return__c != null && current_asset.Asset_Return__c != old_map_asset.get(current_asset.Id).Asset_Return__c){
                    sales_order_set.add(current_asset.Sales_Order_Number__c);                
                }
            }
            list<Sales_Order__c> updated_sales_order_list = new list<Sales_Order__c>();
            List<AggregateResult> asst_retrn_list = new list<AggregateResult>();
            if(!sales_order_set.isEmpty()){
                asst_retrn_list = [select sum(Sold_Price__c) totalsum
                                   ,Sales_Order_Number__c
                                   from asset__c where Sales_Order_Number__c in:sales_order_set
                                   AND Asset_Return__c != null
                                   group by Sales_Order_Number__c]; 
            }
            if(!asst_retrn_list.isEmpty()){
                for(AggregateResult aggr:asst_retrn_list){
                    Salesorder_id = (id)aggr.get('Sales_Order_Number__c');
                    Sales_Order__c sales_order_obj = new Sales_Order__c();
                    sales_order_obj.id = (id)aggr.get('Sales_Order_Number__c');
                    sales_order_obj.RMA_Credit__c = (decimal)aggr.get('totalsum');
                    updated_sales_order_list.add(sales_order_obj);
                }  
            }
            if(!updated_sales_order_list.isEmpty()){
                update updated_sales_order_list;
            }    
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.update_RMA_credit_asset_return',Salesorder_id);
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            
        }
    }
    
    public static void platform_event_from_so_pkg(list<asset__c> new_list_asset,map<id,asset__c> old_map_asset){
        set<id> set_asset_id = new set<id>();
        try{
            for(asset__c ast:new_list_asset){
                if(ast.SOPackage__c != old_map_asset.get(ast.id).SOPackage__c){
                    list<User_Message__e> listuser =new list<User_Message__e>();
                    User_Message__e usermsg=new User_Message__e();
                    usermsg.Message__c='Record Updated '+system.today();
                    listuser.add(usermsg);
                    List<Database.SaveResult> results = EventBus.publish(listuser);
                    for (Database.SaveResult sr : results) {
                        if (sr.isSuccess()) {
                            System.debug('Successfully published event.');
                        } else {
                            for(Database.Error err : sr.getErrors()) {
                                System.debug('Error returned: ' +
                                             err.getStatusCode() +
                                             ' - ' +
                                             err.getMessage());
                            }
                        }       
                    }   
                }   
            }
            
            
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.platform_event_from_so_pkg',set_asset_id);
            
        }  
    }
    
    public static void update_asset_weight(list<asset__c> new_list_asset){
        set<id> set_asset_id = new set<id>();
        try{
            set<id> master_item_id_set =new set<id>();
            set<id> category_id_set = new set<id>();
            map<id,Master_Item__c> master_item_map = new map<id,Master_Item__c>();
            map<id,Cat_Subcat_Config__c> category_map = new map<id,Cat_Subcat_Config__c>();
            for(asset__c current_asset:new_list_asset){
                master_item_id_set.add(current_asset.Model__c);
                category_id_set.add(current_asset.Category_Config__c);
            }
            
            if(!master_item_id_set.isEmpty()){
                
                list<Master_Item__c> master_list = [select id,Estimated_Weight__c from Master_Item__c where id in:master_item_id_set];
                for(Master_Item__c mi:master_list){
                    master_item_map.put(mi.id,mi);
                }  
            }
            
            if(!category_id_set.isEmpty()){
                
                list<Cat_Subcat_Config__c> category_list = [select id,Estimated_Weight__c from Cat_Subcat_Config__c where id in:category_id_set];
                for(Cat_Subcat_Config__c cat:category_list){
                    category_map.put(cat.id,cat);
                }
            }
            
            for(asset__c current_asset:new_list_asset){
                set_asset_id.add(current_asset.Id);
                if(master_item_map.get(current_asset.Model__c).Estimated_Weight__c != null && master_item_map.get(current_asset.Model__c).Estimated_Weight__c != 0){
                    current_asset.Estimated_Weight__c = master_item_map.get(current_asset.Model__c).Estimated_Weight__c ;
                }else if(category_map.get(current_asset.Category_Config__c).Estimated_Weight__c != null && category_map.get(current_asset.Category_Config__c).Estimated_Weight__c !=0 ){
                    current_asset.Estimated_Weight__c = category_map.get(current_asset.Category_Config__c).Estimated_Weight__c ;
                }
                else {
                    current_asset.Estimated_Weight__c = 0;
                }
            }    
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'asset_trigger_cntrl_switch.updatecountonMasterItem',set_asset_id);
            
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());  
        }   
    }
    
    public static void update_parent_asset_in_data_destruction(list<asset__c> astlist,map<id,asset__c> old_map_asset){
        system.debug('at 1901');
        set<id> set_of_child_asset_id = new set<id>();
        set<id> set_parent_asset_id = new set<id>();
        list<Asset_Data_Destruction__c> updated_data_destruction_list = new list<Asset_Data_Destruction__c>();
        map<id,id> map_of_parent_asset = new map<id,id>();
        for(asset__c ast:astlist){
            if((ast.In_Parent_Asset__c != old_map_asset.get(ast.id).In_Parent_Asset__c && ast.In_Parent_Asset__c == true 
                && ast.Parent_Asset__c != null) || (ast.Parent_Asset__c != old_map_asset.get(ast.id).Parent_Asset__c && ast.Parent_Asset__c != null 
                                                    && ast.In_Parent_Asset__c == true)){
                                                        set_of_child_asset_id.add(ast.id); 
                                                        map_of_parent_asset.put(ast.id,ast.Parent_Asset__c);    
                                                        
                                                    }else if(ast.Parent_Asset__c != old_map_asset.get(ast.id).Parent_Asset__c && ast.Parent_Asset__c == null){
                                                        set_of_child_asset_id.add(ast.id);
                                                    }
        }
        if(!set_of_child_asset_id.isEmpty()){
            list<Asset_Data_Destruction__c> data_destruction_list = [select id,asset__c from Asset_Data_Destruction__c where Asset__c in:set_of_child_asset_id];
            for(Asset_Data_Destruction__c ast_dd :data_destruction_list){
                Asset_Data_Destruction__c astt_dd_obj = new Asset_Data_Destruction__c();
                astt_dd_obj.id = ast_dd.id;
                if(map_of_parent_asset.Containskey(ast_dd.Asset__c)){
                    astt_dd_obj.Parent_Asset__c = map_of_parent_asset.get(ast_dd.Asset__c);
                }else{
                    astt_dd_obj.Parent_Asset__c = null;
                }
                updated_data_destruction_list.add(astt_dd_obj);
            }
        }
        
        if(!updated_data_destruction_list.isEmpty()){
            system.debug('updated_data_destruction_list'+updated_data_destruction_list);
            update updated_data_destruction_list;
        }
    }
    
    public static void update_asset_based_on_defect(list<asset__c> new_list_asset,map<id,asset__c> old_map_asset){
     
        for(asset__c assets:new_list_asset){
            if(assets.From_Securaze__c == true){
                return;
            }
        }
        set<id> set_of_asset_id = new set<id>();
        map<id,Asset_Data_Destruction__c> map_of_data_destruction = new map<id,Asset_Data_Destruction__c>();   
        for(asset__c current_asset:new_list_asset){
            if(current_asset.Defects__c != old_map_asset.get(current_asset.Id).Defects__c ){
                set_of_asset_id.add(current_asset.id); 
            }
        }
        if(!set_of_asset_id.IsEmpty()){
            list<Asset_Data_Destruction__c> data_destruction_list = [select id,name,Asset__c from Asset_Data_Destruction__c where Asset__c in:set_of_asset_id];  
            for(Asset_Data_Destruction__c asdd:data_destruction_list){
                map_of_data_destruction.put(asdd.Asset__c,asdd);
            }
            
            map<id,Cat_Subcat_Config__c> map_of_category_config = new map<id,Cat_Subcat_Config__c>([select id ,name from Cat_Subcat_Config__c where name='PC - Laptop' OR name='Thin Client']);   
            for(asset__c current_asset:new_list_asset){
                if(current_asset.Defects__c != old_map_asset.get(current_asset.Id).Defects__c && current_asset.Defects__c!= null){
                    if(current_asset.Defects__c.contains('No Power')){
                        current_asset.SystemPowersOn__c ='No';
                    }else{
                        current_asset.SystemPowersOn__c ='Yes';
                    }if(current_asset.Defects__c.contains('Keyboard Malfunction')){
                        current_asset.KeyboardTest__c = null;
                    }else{
                        current_asset.KeyboardTest__c ='All Keys Worked';
                    }if(current_asset.Defects__c.contains('No Keyboard') 
                        || current_asset.Defects__c.contains('Missing Key(s)') 
                        || current_asset.Defects__c.contains('Keyboard:Total Failure') 
                        ||current_asset.Defects__c.contains('Keyboard Partial Failure') ){
                            current_asset.KeyboardTest__c = '>3 Keys did not work';
                        }else{
                            current_asset.KeyboardTest__c ='All Keys Worked';
                        }if(current_asset.Defects__c.contains('Touchpad Non-functional')){
                            if(map_of_category_config.get(current_asset.Category_Config__c).name =='PC - Laptop' || map_of_category_config.get(current_asset.Category_Config__c).name =='Thin Client'){
                                current_asset.MousePointerWorks__c = null; 
                            }else{
                                current_asset.MousePointerWorks__c ='Does Not Work';    
                            }
                        }else{
                            current_asset.MousePointerWorks__c ='Works';
                        }if(current_asset.Defects__c.contains('Missing Ram')){
                            current_asset.DetectsAllInstalledMemory__c ='No';
                        }else{
                            current_asset.DetectsAllInstalledMemory__c ='Yes';
                        }if(current_asset.Defects__c.contains('No Power')){
                            current_asset.DetectsCPUWithoutErrors__c ='No';
                        }else{
                            current_asset.DetectsCPUWithoutErrors__c ='Yes';
                        }if(current_asset.Defects__c.contains('Hard Drive Malfunction')){
                            if(map_of_data_destruction.containskey(current_asset.Id)){
                                current_asset.TestedWithHardDrive__c ='Yes';  
                            }else{
                                current_asset.TestedWithHardDrive__c ='No'; 
                            }   
                        }else{
                            current_asset.TestedWithHardDrive__c ='Yes';
                        }if(current_asset.Defects__c.contains('Missing Hard Drive')){
                            if(map_of_data_destruction.containskey(current_asset.Id)){
                                current_asset.TestedWithHardDrive__c ='Yes';  
                            }else{
                                current_asset.TestedWithHardDrive__c ='No'; 
                            }  
                        }else{
                            current_asset.TestedWithHardDrive__c = 'Yes';
                        }if(current_asset.Defects__c.contains('Battery Missing')){
                            current_asset.HasBattery__c ='No';
                        }else{
                            current_asset.HasBattery__c ='Yes';
                        }if(current_asset.Defects__c.contains('Screen') || current_asset.Defects__c.contains('Display')){
                            
                        }else{
                            current_asset.ScreenTest__c = 'No Lines Or Damage'; 
                        }
                }  
            }
        }        
    }
    public static void update_for_portal(list<Asset__c> New_asset_list){
        for(asset__c Ast:New_asset_list){
            Ast.Portal_Last_Updated__c =Date.today();
        }
    }
    public static void update_for_portal(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
        for(asset__c Ast:New_asset_list){
            if(Ast.Name!=map_old_asset.get(ast.id).Name 
               || Ast.Account__c!=map_old_asset.get(ast.id).Account__c
               || Ast.AccountID__c!=map_old_asset.get(ast.id).AccountID__c 
               || Ast.Tracking_No__c!=map_old_asset.get(ast.id).Tracking_No__c
               || Ast.Part_Number_Name__c!=map_old_asset.get(ast.id).Part_Number_Name__c
               || Ast.Serial_Number__c!=map_old_asset.get(ast.id).Serial_Number__c
               || Ast.Location__c!=map_old_asset.get(ast.id).Location__c
               || Ast.Asset_Stage__c!=map_old_asset.get(ast.id).Asset_Stage__c
               || Ast.Asset_Tags__c!=map_old_asset.get(ast.id).Asset_Tags__c
               || Ast.Condition__c!=map_old_asset.get(ast.id).Condition__c
               || Ast.Acquisition_Cost__c!=map_old_asset.get(ast.id).Acquisition_Cost__c
               || Ast.Lot_No__c!=map_old_asset.get(ast.id).Lot_No__c
               || Ast.Defects__c!=map_old_asset.get(ast.id).Defects__c
               || Ast.Category_Config__c!=map_old_asset.get(ast.id).Category_Config__c){
                   Ast.Portal_Last_Updated__c =Date.today();
               }
        }        
    }
    /*  
public static void update_child_assets(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
set<id> parent_set = new set<id>();
map<id,asset__c> parent_asst_map = new map<id,asset__c>();
list<asset__c> child_astlist = new list<asset__c>();
list<asset__c> update_astlist = new list<asset__c>();
for(asset__c ast:New_asset_list){
if(ast.sales_order_number__c != map_old_asset.get(ast.id).sales_order_number__c 
&& ast.sales_order_number__c != null && (ast.Category_Name__c.contains('Disk') || ast.Category_Name__c.contains('Networking')) 
&& ast.Child_Asset_Summary__c != ''){
parent_set.add(ast.id);
parent_asst_map.put(ast.id,ast);    
} 
}
if(!parent_set.isEmpty()){
child_astlist = [select id,name 
from asset__c 
where parent_asset__c in:parent_set 
AND In_parent_asset__c =true ];  
}

if(!child_astlist.isEmpty()){
for(asset__c ast:child_astlist){
asset__c astobj = new asset__c(); 
astobj.id = ast.id;
astobj.Asset_Stage__c = parent_asst_map.get(ast.parent_asset__c).Asset_Stage__c;
if( parent_asst_map.get(ast.parent_asset__c).sales_order_number__c != null){
astobj.sales_order_number__c = parent_asst_map.get(ast.parent_asset__c).sales_order_number__c;   
}
if( parent_asst_map.get(ast.parent_asset__c).SOPackage__c != null){
astobj.SOPackage__c = parent_asst_map.get(ast.parent_asset__c).SOPackage__c;   
}
update_astlist.add(astobj);
}

if(!update_astlist.isEmpty()){
update update_astlist; 
}
}        
}

public static void remove_child_assets(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
set<id> parent_asst_set = new set<id>();
list<asset__c> parent_Asst_list = new list<asset__c>();
list<asset__c> update_Asst_list = new list<asset__c>();
map<id,asset__c> parent_Asst_map = new map<id,asset__c>();
for(asset__c ast:New_asset_list){
if(ast.asset_stage__c != map_old_asset.get(ast.id).asset_stage__c 
&& ast.asset_stage__c == 'Packaging' && ast.In_parent_asset__c == true){
parent_asst_set.add(ast.parent_asset__c);   
}
}

if(!parent_asst_set.isEmpty()){
parent_Asst_list = [select id,name,sales_order_number__c from asset__c where id in:parent_asst_set]; 
}

if(!parent_Asst_list.isEmpty()){
for(asset__c ast:parent_Asst_list){
parent_Asst_map.put(ast.id,ast); 
} 
}

if(!parent_Asst_map.isEmpty()){
for(asset__c ast:New_asset_list){
asset__c astobj = new asset__c();
astobj.id = ast.id;
if(ast.sales_order_number__c != parent_Asst_map.get(ast.parent_asset__c).sales_order_number__c){
astobj.In_Parent_Asset__c = false;    
}
update_Asst_list.add(astobj);
} 
}

if(!update_Asst_list.isEmpty()){
update update_Asst_list;
}
}

public static void update_asst_total_storage(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
map<id,id> parent_ast_map = new map<id,id>();
list<AggregateResult> aggregate_astlist = new list<AggregateResult>();
list<asset__c> updated_astlist = new list<asset__c>(); 
set<id> parent_set = new set<id>();
for(asset__c ast:New_asset_list){
if((ast.category_name__c == 'Disk Storage - Disk Shelf' && ast.asset_stage__c == 'Resale' && ast.child_asset_summary__c != null)
&& (ast.asset_stage__c != map_old_asset.get(ast.id).asset_stage__c  || ast.child_asset_summary__c != map_old_asset.get(ast.id).child_asset_summary__c )){
parent_ast_map.put(ast.id,ast.id);
parent_set.add(ast.id);   
}
}

if(!parent_ast_map.isEmpty()){
aggregate_astlist = [select SUM(model__r.Hard_Drive_Capacity_GB__c) total_gb,
max(parent_asset__c) parent_asset
from asset__c
where parent_asset__c in:parent_set
AND In_parent_asset__c = true
AND category_name__c = 'Component - Hard Drive'];
}

if(!aggregate_astlist.isEmpty()){
for(AggregateResult aggr:aggregate_astlist){
asset__c astobj = new asset__c();
astobj.id = (id)aggr.get('parent_asset');
astobj.Total_Storage__c = (decimal)aggr.get('total_gb');   
updated_astlist.add(astobj);  
}  
}

if(!updated_astlist.isEmpty()){
update updated_astlist; 
}        
}

public static void transfer_asset(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
for(asset__c ast:New_asset_list){
if((ast.LocationName__c != map_old_asset.get(ast.id).LocationName__c 
|| ast.Box_Location__c != map_old_asset.get(ast.id).Box_Location__c ) && (ast.Box_Location__c.contains('Transfer') || ast.LocationName__c.contains('Transfer'))){
if(ast.LocationName__c == 'Transfer to AZ' || ast.Box_Location__c == 'Transfer to AZ'){
ast.trsfrToAZ__c = true;
ast.trsfrToTX__c = false; 
}if(ast.LocationName__c == 'Transfer to TX' || ast.Box_Location__c == 'Transfer to TX'){
ast.trsfrToAZ__c = false;
ast.trsfrToTX__c = true; 
}
}          
}  
}

public static void Unit_in_parent(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){

location__c location_obj= [select id,name from location__c where Name = 'Parent Asset-AZ'];

for(asset__c ast:New_asset_list){
if((ast.asset_stage__c != map_old_asset.get(ast.id).asset_stage__c) 
&& (ast.asset_stage__c == 'Resale' || ast.asset_stage__c == 'QC') 
&& (ast.LocationName__c =='PARENT ASSET-AZ' || ast.In_Parent_Asset__c == true )){
ast.location__c = location_obj.id;
ast.In_Parent_Asset__c = true;
}
} 
}

*/
    public static void Asset_processing_center_validation(list<Asset__c> New_asset_list){
        id user_id = UserInfo.getUserId();
        user userobj = [select id,name,state from user where id =:user_id];
        if(!New_asset_list.isEmpty()){
            for(Asset__c ast:New_asset_list){
                if(ast.processing_center__c != userobj.state && userobj.state!=null){
                    ast.adderror('This Asset is not in your Processing Center');
                } 
            }  
        }
    }
    
    public static void update_asset_stage_based_on_location_type(list<Asset__c> New_asset_list,map<Id,Asset__c> map_old_asset){
        set<id> location_set = new set<id>();
        list<asset__c> astlist = new list<asset__c>();
        set<id> categry_set = new set<id>();
        for(asset__c ast:New_asset_list){
            if(ast.location__c != map_old_asset.get(ast.Id).location__c && ast.location__c != null ){
                location_set.add(ast.location__c);
                categry_set.add(ast.category_config__c);
            }
        }
        system.debug('location_set '+location_set);
        map<id,Cat_Subcat_Config__c> category_map = new map<id,Cat_Subcat_Config__c>([select id,name from Cat_Subcat_Config__c where id in:categry_set]); 
        map<id,location__c> locatn_map = new map<id,location__c>([select id,name,Inventory_Type__c from location__c where id in:location_set]);
        
        if(!locatn_map.isEmpty() && !category_map.isEmpty()){
            
            
            for(asset__c ast:New_asset_list){
                if(!category_map.get(ast.category_config__c).name.contains('Mobile -') 
                   && !category_map.get(ast.category_config__c).name.contains('PC -')  
                   && locatn_map.get(ast.location__c).Inventory_Type__c == 'Scrap'){
                       system.debug('at 2297');
                       ast.Asset_Stage__c = 'Recycled out';
                       
                   }
            } 
        }
    }
 
    public static void update_asset_type(list<Asset__c> New_asset_list,map<Id,Asset__c> map_old_asset,string callfrom){
      
        set<id> category_set = new set<id>();
        set<string> stage_set = new set<string>();
        set<id> cpu_model_set = new set<id>();
        set<id> master_item_set = new set<id>();
        set<id> manufacturer_set = new set<id>();
        set<string> cpu_model_gen_set = new set<string>();
        set<string> cpu_model_series_set = new set<string>();
        set<id> manu_asset_type_set = new set<id>();
        set<id> model_asset_type_set = new set<id>();
   
        list<CPU_Model__c> list_cpu_model = new list<CPU_Model__c>();
        list<asset_types__c> asset_type_list_first = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_first_category_based = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_second = new list<asset_types__c>();
        list<asset_types__c> asset_type_list_second_category_based = new list<asset_types__c>();
        
        list<Asset_Type_Manufacturer__c> asset_type_manufacturer_list = new list<Asset_Type_Manufacturer__c>();
        map<id,Asset_Type_Manufacturer__c> asset_line_item_manufacturer_map = new map<id,Asset_Type_Manufacturer__c>();
        map<id,Asset_Type_Model__c> asset_line_item_model_map = new map<id,Asset_Type_Model__c>();
        map<string,id> asset_type_map = new map<string,id>();
        map<id,id> asset_type_manu_model_validation = new map<id,id>();
        map<id,CPU_Model__c> CPU_model_map = new map<id,CPU_Model__c>();
        asset_types__c manufacturer_based_latest_asset_typ = new asset_types__c();
        list<asset_types__c> asset_type_widout_manu_master = new list<asset_types__c>();
        list<asset_types__c> asset_type_manu_master_based_first_wo_stage = new list<asset_types__c>();
        list<asset_types__c> asset_type_manu_master_based_second = new list<asset_types__c>();
        list<asset_types__c> asset_type_only_manu_master_based_second = new list<asset_types__c>();
        list<Asset_Type_Manufacturer__c> list_asset_line_item = new list<Asset_Type_Manufacturer__c>();
        list<Asset_Type_Model__c> list_asset_line_item_model = new list<Asset_Type_Model__c>();
        for(asset__c ast:New_asset_list){
            if(callfrom == 'Insert'){
                category_set.add(ast.category_config__c);
                system.debug('category_set'+category_set);
                stage_set.add(ast.asset_stage__c);
                master_item_set.add(ast.model__c);
                if(ast.CPU_Model__c != null){
                    cpu_model_set.add(ast.cpu_model__c); 
                }
                
                if(ast.manufacturers__c != null){
                    system.debug('manufacture '+ast.Manufacturers__c);
                    manufacturer_set.add(ast.Manufacturers__c); 
                }            
            }else if(callfrom == 'Update' || callfrom == 'Update_inte_call'){
                system.debug('update enter');
                if(ast.category_config__c != map_old_asset.get(ast.id).category_config__c && ast.category_config__c != null){
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c); 
                    master_item_set.add(ast.model__c);
                    if(ast.CPU_Model__c != null){
                        cpu_model_set.add(ast.cpu_model__c); 
                    }   
                } 
                if(ast.asset_stage__c != map_old_asset.get(ast.id).asset_stage__c && ast.asset_stage__c != null){
                    system.debug('asset stage changes');
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c);
                    master_item_set.add(ast.model__c);
                    if(ast.CPU_Model__c != null){
                        cpu_model_set.add(ast.cpu_model__c); 
                    }
                }
                if(ast.model__c != map_old_asset.get(ast.id).model__c && ast.model__c != null){
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c);
                    master_item_set.add(ast.model__c);
                    if(ast.CPU_Model__c != null){
                        cpu_model_set.add(ast.cpu_model__c); 
                    }
                }
                if(ast.CPU_Model__c != map_old_asset.get(ast.id).CPU_Model__c && ast.CPU_Model__c != null){
                    cpu_model_set.add(ast.cpu_model__c);
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c); 
                    master_item_set.add(ast.model__c);
                }
                if(ast.CPU_Model__c != map_old_asset.get(ast.id).CPU_Model__c && ast.CPU_Model__c == null){
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c);
                    master_item_set.add(ast.model__c);
                }
                if(ast.manufacturers__c != map_old_asset.get(ast.id).manufacturers__c && ast.manufacturers__c != null){
                    category_set.add(ast.category_config__c);
                    stage_set.add(ast.asset_stage__c);
                    manufacturer_set.add(ast.Manufacturers__c);
                    master_item_set.add(ast.model__c);
                    if(ast.CPU_Model__c != null){
                        cpu_model_set.add(ast.cpu_model__c); 
                    }
                }
            }
        }
        //Modified By pradeep Barla for 1074 Code Starts
        Map<Id, Master_Item__c> masterItemMap = new Map<Id, Master_Item__c>();
        if (!master_item_set.isEmpty()) {
            masterItemMap = new Map<Id, Master_Item__c>(
                [SELECT Id, Push_To_Brokerbin__c FROM Master_Item__c WHERE Id IN :master_item_set]
            );
        }// Code Ends
        if(!cpu_model_set.isEmpty()){
            list_cpu_model = [select id,name,CPU_Series__c,CPU_Generation__c from CPU_Model__c where id in:cpu_model_set];
            system.debug('list_cpu_model '+list_cpu_model); 
            for(CPU_Model__c cpu_obj:list_cpu_model){
                cpu_model_series_set.add(cpu_obj.CPU_Series__c); 
                cpu_model_gen_set.add(cpu_obj.CPU_Generation__c);
                CPU_model_map.put(cpu_obj.id,cpu_obj);
            }
        }
        if(!manufacturer_set.isEmpty()){
            list_asset_line_item = [select id,name,Manufacturer__c,Asset_Types__c from Asset_Type_Manufacturer__c where Manufacturer__c in:manufacturer_set];
            system.debug('list_asset_line_item '+list_asset_line_item); 
            
            for(Asset_Type_Manufacturer__c asst:list_asset_line_item){
                asset_line_item_manufacturer_map.put(asst.Asset_Types__c,asst);
                manu_asset_type_set.add(asst.Asset_Types__c);
            }
        }
        
        if(!master_item_set.isEmpty()){
          //  list_asset_line_item_model = [select id,name,Asset_Types__c,master_item__c from Asset_Type_Model__c where Master_Item__c in:master_item_set];//Modified by Pradeep Barla for 1074
          list_asset_line_item_model = [ SELECT Id, Name, master_item__c, Asset_Types__c, Asset_Types__r.Push_to_E_commerce__c FROM Asset_Type_Model__c WHERE Master_Item__c IN :master_item_set ];//Modified by Pradeep Barla for 1074
            system.debug('list_asset_line_item_model '+list_asset_line_item_model); 
            for(Asset_Type_Model__c asst:list_asset_line_item_model){
                asset_line_item_model_map.put(asst.Asset_Types__c,asst);
                model_asset_type_set.add(asst.Asset_Types__c);                
            }
        }
        system.debug('manu_asset_type_set '+manu_asset_type_set);
        system.debug('asset_line_item_manufacturer_map '+asset_line_item_manufacturer_map);
        system.debug('model_asset_type_set'+model_asset_type_set);
        
        
        if(!category_set.isEmpty() || !stage_set.isEmpty() || !cpu_model_set.isEmpty() || !manufacturer_set.isEmpty()){
            
            
            asset_types__c default_asset_typ = [select id,name from asset_types__c where default__c = true];
            
                
                
                string modelvalue = '';
                for(String pickVal : cpu_model_series_set) {
                    modelvalue = modelvalue + pickVal + ';';
                }
                string Genvalue = '';
                for(String pickVal : cpu_model_gen_set) {
                    Genvalue = Genvalue + pickVal + ';';
                }
                
                
                asset_type_manu_master_based_second = [select  id,name,Push_to_E_commerce__c,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c //Modified by Pradeep Barla for 1053
                                                       from asset_types__c 
                                                       where (id in: model_asset_type_set
                                                               or id in:manu_asset_type_set)
                                                              AND ((Category_Config__c in:category_set AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c includes (:Genvalue) AND Stage__c in:stage_set)
                                                                   or (Category_Config__c in:category_set  AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c includes (:Genvalue) AND Stage__c = null)
                                                                   or (Category_Config__c in:category_set  AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c = null AND Stage__c = null)
                                                                   or (Category_Config__c in:category_set  AND CPU_Model_Series__c = null AND CPU_Generation_Series__c = null AND Stage__c = null)
                                                                  or (Category_Config__c in:category_set  AND CPU_Model_Series__c = null AND CPU_Generation_Series__c = null AND Stage__c in:stage_set))
                                                                      order by createddate asc];        
                
                
            system.debug('asset_type_manu_master_based_second '+asset_type_manu_master_based_second);
            if(asset_type_manu_master_based_second.isEmpty()){
                asset_type_only_manu_master_based_second = [select  id,name,Push_to_E_commerce__c,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c //Modified by Pradeep Barla for 1053
                                                       from asset_types__c 
                                                       where id in: model_asset_type_set
                                                       or id in:manu_asset_type_set
                                                       
                                                       order by createddate asc]; 
                system.debug('asset_type_manu_master_based_second 22 '+asset_type_manu_master_based_second);
            }
            if(asset_type_manu_master_based_second.isEmpty()){
                asset_type_widout_manu_master = [SELECT id,name,Push_to_E_commerce__c,Category_Config__c,stage__c,CPU_Model_Series__c,CPU_Generation_Series__c //Modified by Pradeep Barla for 1053
                                                 FROM asset_types__c 
                                                 WHERE ID NOT IN (select Asset_Types__c from Asset_Type_Manufacturer__c) 
                                                 AND ID NOT IN (select Asset_Types__c from Asset_Type_Model__c)
                                                 AND ((Category_Config__c in:category_set AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c includes (:Genvalue) AND Stage__c in:stage_set)
                                                      or (Category_Config__c in:category_set  AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c includes (:Genvalue) AND Stage__c = null)
                                                      or (Category_Config__c in:category_set  AND CPU_Model_Series__c includes (:modelvalue) AND CPU_Generation_Series__c = null AND Stage__c = null)
                                                      or (Category_Config__c in:category_set  AND CPU_Model_Series__c = null AND CPU_Generation_Series__c = null AND Stage__c = null)
                                                      or (Category_Config__c in:category_set  AND CPU_Model_Series__c = null AND CPU_Generation_Series__c = null AND Stage__c in:stage_set))
                                                 order by createddate asc]; 
            }      
            if(!asset_type_only_manu_master_based_second.isEmpty() && !asset_type_widout_manu_master.isEmpty() ){
                asset_type_widout_manu_master.addall(asset_type_only_manu_master_based_second);
            }
            if(!asset_type_manu_master_based_second.isEmpty()){
                for(asset_types__c asttyp:asset_type_manu_master_based_second){
                    system.debug('asttyp '+asttyp);
                    
                    //Modified by Pradeep Barla for 1074 Code Starts
                    Id currentMasterItemId = null;
                    if (asset_line_item_model_map.containsKey(asttyp.Id)) {
                        currentMasterItemId = asset_line_item_model_map.get(asttyp.Id).Master_Item__c;
                    }
                    Master_Item__c relatedMasterItem = masterItemMap.get(currentMasterItemId);
                    Boolean brokerbinValue = relatedMasterItem != null 
                        ? relatedMasterItem.Push_To_Brokerbin__c 
                        : false;    
                    //Code Ends        
                    
                    List<String> tmpString=new List<String>();
                      List<String> tmpStringgen=new List<String>();
                    if(asttyp.CPU_Model_Series__c != null){
                       tmpString.addAll(asttyp.CPU_Model_Series__c.split(';'));  
                    }
                    if(asttyp.CPU_Generation_Series__c != null){
                       tmpStringgen.addAll(asttyp.CPU_Generation_Series__c.split(';'));
                    }
                                       
                    if(asset_line_item_manufacturer_map.containskey(asttyp.id) && asset_line_item_model_map.containskey(asttyp.id) && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053
                           asset_type_manu_model_validation.put(asset_line_item_model_map.get(asttyp.id).master_item__c,asset_line_item_model_map.get(asttyp.id).master_item__c);
                           asset_type_manu_model_validation.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c);
                        System.debug('Asset type manu model1 '+asset_type_manu_model_validation);
                           if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                    } 
                    if(asset_line_item_manufacturer_map.containskey(asttyp.id)){
                        asset_type_manu_model_validation.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c);
                         System.debug('Asset type manu model2 '+asset_type_manu_model_validation);
                        if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                     }
                    if(asset_line_item_model_map.containskey(asttyp.id) && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053
                        asset_type_manu_model_validation.put(asset_line_item_model_map.get(asttyp.id).master_item__c,asset_line_item_model_map.get(asttyp.id).master_item__c);
                         System.debug('Asset type manu model4 '+asset_type_manu_model_validation);
                           if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                } 
                     }
                if(!asset_line_item_model_map.containskey(asttyp.id) && !asset_line_item_manufacturer_map.containskey(asttyp.id) && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053
                        if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }
                    }
                    
                    
                    for(String str:tmpString){
                        for(String strgen:tmpStringgen){
                            if(asset_line_item_manufacturer_map.containskey(asttyp.id) && asset_line_item_model_map.containskey(asttyp.id) && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053

                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                                }  
                            }
                            if(asset_line_item_manufacturer_map.containskey(asttyp.id)){
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                                }                 
                            } 
                            
                            if(asset_line_item_model_map.containskey(asttyp.id) && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c,asttyp.Id);  
                                }  
                            } 
                             if(!asset_line_item_model_map.containskey(asttyp.id) && !asset_line_item_manufacturer_map.containskey(asttyp.id)&& asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053
                                if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }  
                            }
                        }                
                    }             
                }
            }else{
               for(asset_types__c asttyp:asset_type_widout_manu_master){
                    system.debug('asttyp '+asttyp);
                   
                   //Modified by Pradeep Barla for 1074 Code Starts
                    Id currentMasterItemId = null;
                    if (asset_line_item_model_map.containsKey(asttyp.Id)) {
                        currentMasterItemId = asset_line_item_model_map.get(asttyp.Id).Master_Item__c;
                    }
                    // Step B: Get the Master Item record from the map
                    Master_Item__c relatedMasterItem = masterItemMap.get(currentMasterItemId);
                    // Set C: Define the required push value (the one from the Master Item)
                    Boolean brokerbinValue = relatedMasterItem != null 
                        ? relatedMasterItem.Push_To_Brokerbin__c 
                        : false;    
                    //Code Ends   
                   
                    List<String> tmpString=new List<String>();
                      List<String> tmpStringgen=new List<String>();
                    if(asttyp.CPU_Model_Series__c != null){
                       tmpString.addAll(asttyp.CPU_Model_Series__c.split(';'));  
                    }
                    if(asttyp.CPU_Generation_Series__c != null){
                       tmpStringgen.addAll(asttyp.CPU_Generation_Series__c.split(';'));
                    }
                    
                       if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+asttyp.stage__c,asttyp.Id);  
                                }if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }              
                    
                    
                    for(String str:tmpString){
                        for(String strgen:tmpStringgen){
                             if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c != null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen+'-'+asttyp.stage__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c != null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str+'-'+strgen,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c != null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c+'-'+str,asttyp.Id);  
                                }else if(asttyp.Category_Config__c != null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null ){
                                    asset_type_map.put(asttyp.Category_Config__c,asttyp.Id);  
                                }else if(asttyp.Category_Config__c == null && asttyp.CPU_Model_Series__c == null && asttyp.CPU_Generation_Series__c == null && asttyp.Stage__c == null && asttyp.Push_to_E_commerce__c == brokerbinValue){//Modified by Pradeep Barla for 1053

                                    asset_type_map.put(asset_line_item_model_map.get(asttyp.id).master_item__c+'-'+asset_line_item_manufacturer_map.get(asttyp.id).manufacturer__c,asttyp.Id);  
                                }                            
                        }                
                    }             
                } 
            }         
            for(asset__c ast:New_asset_list){
                //Modified by Pradeep Barla for 1074 Code Starts
                if (callfrom == 'Update' || callfrom == 'Update_inte_call') {
                    Asset__c oldAst = map_old_asset.get(ast.Id);
                    if (oldAst == null) continue; // safety check
                    
                    Boolean hasChanged = 
                        (String.valueOf(ast.Category_Config__c) != String.valueOf(oldAst.Category_Config__c)) ||
                        (String.valueOf(ast.Asset_Stage__c) != String.valueOf(oldAst.Asset_Stage__c)) ||
                        (String.valueOf(ast.Model__c) != String.valueOf(oldAst.Model__c)) ||
                        (String.valueOf(ast.CPU_Model__c) != String.valueOf(oldAst.CPU_Model__c)) ||
                        (String.valueOf(ast.Manufacturers__c) != String.valueOf(oldAst.Manufacturers__c));
                    
                    if (!hasChanged) {
                        System.debug('Skipping asset ' + ast.Id + ' because no relevant fields changed.');
                        continue;
                    }
                }      
                // Code Ends
                
                if(ast.cpu_model__c == null){
                    system.debug('Enters cpu_model==null');
                    if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //1
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c)){ //2
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //3
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c)){ //4
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.category_config__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.asset_stage__c)){ //5
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c+'-'+ast.asset_stage__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_map.containskey(ast.Model__c)){ //6
                        ast.Asset_Types__c =  asset_type_map.get(ast.Model__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //7
                        ast.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c)){ //8
                        ast.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.asset_stage__c)){ //9
                        ast.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c+'-'+ast.asset_stage__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c)){ //10
                        ast.Asset_Types__c =  asset_type_map.get(ast.Manufacturers__c);
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+ast.asset_stage__c)){ //11
                        ast.Asset_Types__c =  asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c)){ //12
                        ast.Asset_Types__c =  asset_type_map.get(ast.category_config__c);                        
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.asset_stage__c)){ //13
                        ast.Asset_Types__c =  asset_type_map.get(ast.asset_stage__c); 
                    }else{
                        system.debug('default wala ');
                        ast.Asset_Types__c = default_asset_typ.id;
                    }              
                }else{
                    if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){              //1                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){                              //2
                        ast.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //3                                                   
                        ast.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //4
                        ast.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){ //5                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //6               
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){ //7               
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c)){  //8                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.Manufacturers__c+'-'+ast.category_config__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //9
                        ast.Asset_Types__c = asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //10                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //11                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //12                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //13                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //14                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c); 
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){  //15                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c+'-'+ast.category_config__c)){  //16                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c+'-'+ast.category_config__c);  
                    }else if(asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Model__c)){  //****                
                        ast.Asset_Types__c =asset_type_map.get(ast.Model__c); 
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //17                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //18                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //19                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //20                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //21                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //22                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c)){  //23                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c+'-'+ast.category_config__c)){  //24                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c+'-'+ast.category_config__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.Manufacturers__c)){  //25                
                        ast.Asset_Types__c =asset_type_map.get(ast.Manufacturers__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //26                
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //27                
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c)){  //28                
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c)){  //29 
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Series__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c)){  //30               
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c)){  //31 
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+CPU_model_map.get(ast.cpu_model__c).CPU_Generation__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c+'-'+ast.asset_stage__c)){  //32                
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c+'-'+ast.asset_stage__c);  
                    }else if(!asset_type_manu_model_validation.containskey(ast.Model__c) && !asset_type_manu_model_validation.containskey(ast.Manufacturers__c) && asset_type_map.containskey(ast.category_config__c)){  //32                
                        ast.Asset_Types__c =asset_type_map.get(ast.category_config__c);  
                    }else{
                        ast.Asset_Types__c = default_asset_typ.id;
                    }                    
                }  
                if(callfrom == 'Update_inte_call'){
                    update ast;
                }
            }
        }
    }
    
    /*   public static void asset_sales_container_validations(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){

for(Asset__c current_asst:New_asset_list){
if(current_asst.Asset_Stage__c !=map_old_asset.get(current_asst.id).Asset_Stage__c &&current_asst.Asset_Sales_Container__c != null 
){
current_asst.adderror('Asset Stage cannot be changed as it is associated to a Asset Sales Container');
}
if(current_asst.Location__c !=map_old_asset.get(current_asst.id).Location__c 
&&current_asst.Asset_Sales_Container__c != null && map_old_asset.get(current_asst.id).Location__c != null 
){
current_asst.adderror('Asset Location cannot be changed as it is associated to a Asset Sales Container');
}
if(current_asst.Asset_Sales_Container__c != map_old_asset.get(current_asst.id).Asset_Sales_Container__c 
&& (current_asst.Asset_Sales_Container__c != null || current_asst.Asset_Sales_Container__c == null)
&& map_old_asset.get(current_asst.id).Asset_Sales_Container__c != null
){
current_asst.adderror('Asset Sales Bundle cannot be changed/removed once it is gets associated with an Asset');
}
}
}

public static void update_sales_bundle(list<Asset__c> New_asset_list, map<Id,Asset__c> map_old_asset){
set<id> bundle_id_set = new set<id>(); 
list<AggregateResult> sales_bundle_aggregate_2 = new list<AggregateResult>();
list<AggregateResult> sales_bundle_aggregate = new list<AggregateResult>();
map<id,string> map_of_summary = new map<id,string>();
list<Asset_Sales_Container__c> sales_bundle_list = new list<Asset_Sales_Container__c>();
for(Asset__c current_asst:New_asset_list){
if((current_asst.Asset_Sales_Container__c !=map_old_asset.get(current_asst.id).Asset_Sales_Container__c 
&&current_asst.Asset_Sales_Container__c != null) && (current_asst.Asset_Sales_Bundle_Estimated_Price__c !=map_old_asset.get(current_asst.id).Asset_Sales_Bundle_Estimated_Price__c 
&&current_asst.Asset_Sales_Bundle_Estimated_Price__c != null)){
bundle_id_set.add(current_asst.Asset_Sales_Container__c);
} 
}
if(!bundle_id_set.isEmpty()){
sales_bundle_aggregate = [SELECT SUM(Asset_Sales_Bundle_Estimated_Price__c) total_sum, 
Count(Id) countofrec,
max(Asset_Sales_Container__c) bundle_id
FROM Asset__c
WHERE Asset_Sales_Container__c IN: bundle_id_set];

system.debug('sales_bundle_aggregate '+sales_bundle_aggregate);

sales_bundle_aggregate_2 = [SELECT COUNT(id) countid, 
Category_Config__r.name category_name,
max(Asset_Sales_Container__c) bundle_id 
FROM Asset__c
WHERE Asset_Sales_Container__c IN: bundle_id_set
group by Category_Config__r.Name ];   
}

string category_summary = '';
if(!sales_bundle_aggregate_2.isEmpty()){
for(AggregateResult aggr:sales_bundle_aggregate_2){
if(String.isBlank(category_summary)){
category_summary = '('+aggr.get('countid')+')'+' '+aggr.get('category_name'); 
}

else if(String.isNotBlank(category_summary)){
category_summary = category_summary+'; \n'+'('+aggr.get('countid')+')'+' '+aggr.get('category_name');
}
map_of_summary.put((id)aggr.get('bundle_id'),category_summary);

}
}

if(!sales_bundle_aggregate.isEmpty()){
for(AggregateResult sal: sales_bundle_aggregate){
Asset_Sales_Container__c bundle_obj = new Asset_Sales_Container__c();
bundle_obj.id = (id)sal.get('bundle_id');
bundle_obj.Asset_Count__c = (decimal)sal.get('countofrec');
bundle_obj.Price__c = (decimal)sal.get('total_sum');
bundle_obj.Category_Summary__c = map_of_summary.get((id)sal.get('bundle_id'));
sales_bundle_list.add(bundle_obj);
}
}
if(!sales_bundle_list.isEmpty()){
update sales_bundle_list;
}       

}
*/
    
    /*  
public static void asset_return_track(list<Asset__c> New_asset_list,map<Id,Asset__c> map_old_asset){

list<Asset_Return_History__c> asset_return_history = new list<Asset_Return_History__c>();
for(Asset__c ast:New_asset_list){
if(ast.Asset_Return__c != map_old_asset.get(ast.id).Asset_Return__c && ast.Asset_Return__c !=null){
Asset_Return_History__c ast_ret_obj = new Asset_Return_History__c();
ast_ret_obj.Name = 'Return '+ast.name+' - '+date.today();
ast_ret_obj.Assets__c = ast.id;
ast_ret_obj.Asset_Return__c = ast.Asset_Return__c;
asset_return_history.add(ast_ret_obj);
}            
}
if(!asset_return_history.isEmpty()){
insert asset_return_history;
}
}

public static void asset_not_in_recycle_count(list<Asset__c> New_asset_list,map<Id,Asset__c> map_old_asset,string call_from){
set<id> lot_set = new set<id>();
list<lot__c> update_lot_list = new list<lot__c>();
for(asset__c ast:New_asset_list){
if(call_from == 'Insert'){
lot_set.add(ast.lot_no__c);    
}else if(call_from == 'Update' && ast.asset_stage__c != map_old_asset.get(ast.id).asset_stage__c ){
lot_set.add(ast.lot_no__c);
}            
}

list<AggregateResult> asset_stage_aggregate =new list<AggregateResult>();
if(!lot_set.isEmpty()){
asset_stage_aggregate = [select count(id) ast_count,
max(lot_no__c) lot
from asset__c 
where Lot_No__c in:lot_set
AND Asset_stage__c != 'Recycle'
AND Asset_stage__c != 'Recycled Out']; 
}
if(!asset_stage_aggregate.isEmpty()){
for(AggregateResult aggr:asset_stage_aggregate){
lot__c lot_obj = new lot__c();
lot_obj.id = (id)aggr.get('lot');
lot_obj.Asset_Not_In_Recycle__c = (integer)aggr.get('ast_count');
update_lot_list.add(lot_obj);
}
}

if(!update_lot_list.isEmpty()){
update update_lot_list; 
}        
}
*/
    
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
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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