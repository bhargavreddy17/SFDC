global class Delete_process_for_asset implements Schedulable, Database.Batchable<sObject> {
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        if(test.isRunningTest()){
            return Database.getQueryLocator(
                'Select id,createddate,SO_Stage__c from Sales_order__c limit 1'
            );
        }else{
            return Database.getQueryLocator(
                'Select id,createddate,SO_Stage__c from Sales_order__c where createddate < LAST_N_Days:'+label.delete_asset_last_days+ ' and (SO_Stage__c =\'Shipped\' or SO_Stage__c =\'Invoiced\')'
            );  
        }
    }
    
    global void execute(Database.BatchableContext bc, List<Sales_order__c> scope){
        
        system.debug('scope list '+scope); 
        Id lot_id;
        String csvColumnHeader_defect;
        String csvColumnHeader_dd; 
        String csvColumnHeader_return;
        String csvColumnHeader_wfh;
        string csvColumnHeader_all_assets;
        List<String> csvRowValues_wfh = new List<String>();
        List<String> csvRowValues_defect = new List<String>();
        List<String> csvRowValues_for_dd = new List<String>();
        List<String> csvRowValues_for_asst_return = new List<String>();
        List<String> csvRowValues_for_all_assets = new List<String>();
        set<id>Set_so_id =new set<Id>();
        list<Asset__c> List_of_Asset = new list<asset__c>();
        map<string,Decimal> Lot_asset_map =new map<string,Decimal>();
        
        for(Sales_order__c so:scope){
            Set_so_id.add(so.id);
        }
        
        List<Asset__c> ast_list =[select id,Sales_Order_Number__c 
                                  FROM Asset__c where Sales_Order_Number__c in :Set_so_id 
                                  And lot_no__r.Lot_Status__c='Settled' 
                                  and lot_no__r.Settled_Datee__c < LAST_N_Days:30];
        
        if(!ast_list.Isempty() || Test.isRunningTest()){
            if(Test.isRunningTest()){
                List_of_Asset =[SELECT AccountID__c,Account_Work_Instructions__c,Account__c,Acquisition_Cost__c,AddOns__c
                                ,Allocated__c,AppNameUsedTestSystem__c,AssetIDTextLength__c,AssetID_18__c,AssetId_Text__c
                                ,Asset_Return_Date__c,Asset_Return_Reason__c,Asset_Return_Stage__c,Asset_Return__c
                                ,Asset_Sales_Bundle_Estimated_Price__c,Asset_Sales_Container__c,Asset_Stage_RO__c
                                ,Asset_Stage__c,Asset_Tags__c,Asset_Tag_Lot_No__c,AutoGenSerialNo__c,Avg_Quoted_Price__c
                                ,Avg_Sold_Price__c,Backing_Bidder__c,Backing_Bid_Provided_By__c,Backing_Bid_Provided__c
                                ,BarcodeScannerFunctional__c,Box_Location__c,Bulk__c,Caddy__c,Calculated_Resale_Value__c
                                ,Calculate_FMV_For_Settlement_trigger__c,Calculate_FMV_For_Settlement__c,CategoryConfigId__c
                                ,Category_Config__c,Category_Name__c,Category__c,Child_Asset_Summary__c,Commission_Paid__c
                                ,Commission_Sales_Rep__c,Condition__c,Cosmetic_Notes__c,CPU_Model__c,CreatedById,CreatedDate
                                ,Data_Archive__c,Data_Destruction_Count__c,Date_Soldd__c,Defects__c,Defects_RO__c,Defect_Checkbox__c
                                ,Defect__c,Destruction_Override__c,DetectsAllInstalledMemory__c,DetectsCPUWithoutErrors__c
                                ,DispositionMasterItem__c,Disposition__c,DummyDate__c,Estimated_Weight__c,Exclude_from_Disposition_Review__c,
                                Expected_Price__c,E_Commerce__c,FactoryResetPossible__c,FMV_for_Settlement__c,FMV_Offer_Price__c
                                ,FMV_Offer_Roll_Up__c,FMV_Price_Requested__c,Form_Factor__c,Generate_SKU__c,Grade__c
                                ,Handset__c,Hard_Drive_Capacity_GB__c,Hard_Drive_Capacity_UOM__c,Hard_Drive_Size__c
                                ,Hard_Drive_Speed_RPM__c,Hard_Drive_Type__c,HasBattery__c,Id,IMEI__c
                                ,Installed_CPU_Model_OLD__c,Installed_CPU_Model__c,Installed_CPU_Quantity__c
                                ,Installed_Memory_GB__c,Installed_Operating_System__c,Installed_Storage_Capacity_GB__c
                                ,InterfaceMethod__c,Internal_Brand__c,Internal_Notes__c,In_Parent_Asset__c,IsDeleted
                                ,isPackaged__c,KeyboardTest__c,LastModifiedById,LastModifiedDate,LastReferencedDate
                                ,LastViewedDate,Licenses__c,Listed_on_Ebay__c,LocationName__c,Location__c
                                ,Lot_Acquisition_Cost__c,Lot_No_Text__c,Lot_No__c,Lot_Package_formula__c,Lot_Package__c
                                ,Lot_Priority_Score__c,Lot_Settled__c,Lot_Status__c,M1__c,Manufacturers__c,Manufacturer__c
                                ,Master_Item_SKU__c,Memory_Capacity_GB__c,Memory_Speed__c,Memory_Type__c,MI_CPU_Models__c
                                ,MI_CPU_Model_IDs__c,MI_CPU_Model_ID__c,MI_CPU_Model__c,Modell__c,Model_From_Securaze_frm__c
                                ,Model_From_Securaze__c,Model_Number__c,Model__c,MonthSold__c
                                ,Month_for_Commission_Calculation__c,Month_Shipped_for_Commission_Calculation__c
                                ,MousePointerWorks__c,Name,NetworkingPortsFunctional__c,Net_Profit_Estimate__c,Next_Step__c,Notes__c,Not_Sold__c
                                ,Offset_Price_AR__c,Offset_Price__c,OnboardSystemTest__c,OSIntact__c,OtherTestsPerformed__c
                                ,Outlets__c,OwnerId,Pallet_Reference__c,Parent_Asset__c,Parent_Asset_Stage__c,Part_Number_Name__c
                                ,PointerKeyboardFunctional__c,Portal_Last_Updated__c,Processing_Center__c,Quantity__c
                                ,Quote_Calculation__c,R2_Status__c,Razor_Id__c,Reason_for_change__c,Resale_Cost_from_Config__c
                                ,Resale_Difficulty__c,Revenue_Share__c,Sales_Order_Number__c,Sales_Order_Type__c,Sales_Rep__c
                                ,Scrap_Value_Config__c,ScreenTest__c,Screen_Size_Inches__c,Securaze_Label__c,Serial_Number__c
                                ,Service_Applied__c,Service_Assigned__c,Settlement_Date__c,Shipped_Date__c,SKU__c,SODIMM__c,Sold_Price__c
                                ,SOPackage__c,SO_Stage__c,Spec_Summary_Text__c,Spec_Summary__c,Stand__c,Sub_Category__c,Supervisor__c,SystemModstamp
                                ,SystemPowersOn__c,TestedWithHardDrive__c,Test_CPU_Model__c,Tiered_FMV_Formula__c,Total_Discount__c
                                ,TouchScreenFunctional__c,Tracking_No__c,trsfrToAZ__c,trsfrToTX__c,Type__c,UID__c,Update__c,Value_Estimate_for_Inventory__c
                                ,Warehouse__c,Weight_lbs__c,WFHRequestAsset__c,Work_Instructions__c,Year_for_Commision_Calc_Text__c
                                ,Year_for_Commision_Calc__c,Year_Shipped_for_Commission_Calculation__c 
                                FROM Asset__c Limit 10];   
            }else{        
                List_of_Asset =[SELECT AccountID__c,Account_Work_Instructions__c,Account__c,Acquisition_Cost__c,AddOns__c
                                ,Allocated__c,AppNameUsedTestSystem__c,AssetIDTextLength__c,AssetID_18__c,AssetId_Text__c
                                ,Asset_Return_Date__c,Asset_Return_Reason__c,Asset_Return_Stage__c,Asset_Return__c
                                ,Asset_Sales_Bundle_Estimated_Price__c,Asset_Sales_Container__c,Asset_Stage_RO__c
                                ,Asset_Stage__c,Asset_Tags__c,Asset_Tag_Lot_No__c,AutoGenSerialNo__c,Avg_Quoted_Price__c
                                ,Avg_Sold_Price__c,Backing_Bidder__c,Backing_Bid_Provided_By__c,Backing_Bid_Provided__c
                                ,BarcodeScannerFunctional__c,Box_Location__c,Bulk__c,Caddy__c,Calculated_Resale_Value__c
                                ,Calculate_FMV_For_Settlement_trigger__c,Calculate_FMV_For_Settlement__c,CategoryConfigId__c
                                ,Category_Config__c,Category_Name__c,Category__c,Child_Asset_Summary__c,Commission_Paid__c
                                ,Commission_Sales_Rep__c,Condition__c,Cosmetic_Notes__c,CPU_Model__c,CreatedById,CreatedDate
                                ,Data_Archive__c,Data_Destruction_Count__c,Date_Soldd__c,Defects__c,Defects_RO__c,Defect_Checkbox__c
                                ,Defect__c,Destruction_Override__c,DetectsAllInstalledMemory__c,DetectsCPUWithoutErrors__c
                                ,DispositionMasterItem__c,Disposition__c,DummyDate__c,Estimated_Weight__c,Exclude_from_Disposition_Review__c,
                                Expected_Price__c,E_Commerce__c,FactoryResetPossible__c,FMV_for_Settlement__c,FMV_Offer_Price__c
                                ,FMV_Offer_Roll_Up__c,FMV_Price_Requested__c,Form_Factor__c,Generate_SKU__c,Grade__c
                                ,Handset__c,Hard_Drive_Capacity_GB__c,Hard_Drive_Capacity_UOM__c,Hard_Drive_Size__c
                                ,Hard_Drive_Speed_RPM__c,Hard_Drive_Type__c,HasBattery__c,Id,IMEI__c
                                ,Installed_CPU_Model_OLD__c,Installed_CPU_Model__c,Installed_CPU_Quantity__c
                                ,Installed_Memory_GB__c,Installed_Operating_System__c,Installed_Storage_Capacity_GB__c
                                ,InterfaceMethod__c,Internal_Brand__c,Internal_Notes__c,In_Parent_Asset__c,IsDeleted
                                ,isPackaged__c,KeyboardTest__c,LastModifiedById,LastModifiedDate,LastReferencedDate
                                ,LastViewedDate,Licenses__c,Listed_on_Ebay__c,LocationName__c,Location__c
                                ,Lot_Acquisition_Cost__c,Lot_No_Text__c,Lot_No__c,Lot_Package_formula__c,Lot_Package__c
                                ,Lot_Priority_Score__c,Lot_Settled__c,Lot_Status__c,M1__c,Manufacturers__c,Manufacturer__c
                                ,Master_Item_SKU__c,Memory_Capacity_GB__c,Memory_Speed__c,Memory_Type__c,MI_CPU_Models__c
                                ,MI_CPU_Model_IDs__c,MI_CPU_Model_ID__c,MI_CPU_Model__c,Modell__c,Model_From_Securaze_frm__c
                                ,Model_From_Securaze__c,Model_Number__c,Model__c,MonthSold__c
                                ,Month_for_Commission_Calculation__c,Month_Shipped_for_Commission_Calculation__c
                                ,MousePointerWorks__c,Name,NetworkingPortsFunctional__c,Net_Profit_Estimate__c,Next_Step__c,Notes__c,Not_Sold__c
                                ,Offset_Price_AR__c,Offset_Price__c,OnboardSystemTest__c,OSIntact__c,OtherTestsPerformed__c
                                ,Outlets__c,OwnerId,Pallet_Reference__c,Parent_Asset__c,Parent_Asset_Stage__c,Part_Number_Name__c
                                ,PointerKeyboardFunctional__c,Portal_Last_Updated__c,Processing_Center__c,Quantity__c
                                ,Quote_Calculation__c,R2_Status__c,Razor_Id__c,Reason_for_change__c,Resale_Cost_from_Config__c
                                ,Resale_Difficulty__c,Revenue_Share__c,Sales_Order_Number__c,Sales_Order_Type__c,Sales_Rep__c
                                ,Scrap_Value_Config__c,ScreenTest__c,Screen_Size_Inches__c,Securaze_Label__c,Serial_Number__c
                                ,Service_Applied__c,Service_Assigned__c,Settlement_Date__c,Shipped_Date__c,SKU__c,SODIMM__c,Sold_Price__c
                                ,SOPackage__c,SO_Stage__c,Spec_Summary_Text__c,Spec_Summary__c,Stand__c,Sub_Category__c,Supervisor__c,SystemModstamp
                                ,SystemPowersOn__c,TestedWithHardDrive__c,Test_CPU_Model__c,Tiered_FMV_Formula__c,Total_Discount__c
                                ,TouchScreenFunctional__c,Tracking_No__c,trsfrToAZ__c,trsfrToTX__c,Type__c,UID__c,Update__c,Value_Estimate_for_Inventory__c
                                ,Warehouse__c,Weight_lbs__c,WFHRequestAsset__c,Work_Instructions__c,Year_for_Commision_Calc_Text__c
                                ,Year_for_Commision_Calc__c,Year_Shipped_for_Commission_Calculation__c 
                                FROM Asset__c where Sales_Order_Number__c in:Set_so_id and lot_no__r.Settled_Datee__c < LAST_N_Days:30 
                                And lot_no__r.Lot_Status__c='Settled'];
            }
            system.debug('list_asst size '+List_of_Asset);
            
            List<AggregateResult> asset_count_on_model = [SELECT Model__c, Count(Id) countofrec
                                                          ,Asset_Stage__c
                                                          FROM Asset__c
                                                          WHERE Id IN: List_of_Asset
                                                          Group By Model__c,Asset_Stage__c];
            
            List<AggregateResult> asset_count_on_Lot = [SELECT Max(Lot_no__r.name) lotname,Count(Id) countofrec
                                                        ,Asset_Stage__c
                                                        FROM Asset__c
                                                        WHERE Id IN: List_of_Asset
                                                        Group By Lot_no__c,Asset_Stage__c];
            
            for(AggregateResult agr:asset_count_on_Lot ){
                Lot_asset_map.put((String)agr.get('lotname')+'-'+agr.get('Asset_Stage__c'),(Decimal)agr.get('countofrec'));
            }
            system.debug('asset_count_on_Lot test'+asset_count_on_Lot);
            
            map<string,decimal> asset_historical_map = new map<string,decimal>();
            list<lot__c> lot_list_updated = new list<lot__c>();
            list<Asset_Historical_Count__b> Asset_Historical_Count_list = new list<Asset_Historical_Count__b>();
            
            // **FIX: Build set of Master Item IDs we need to query**
            Set<String> requiredMasterItemIds = new Set<String>();
            if(!asset_count_on_model.isEmpty()){
                for(AggregateResult ast : asset_count_on_model){
                    String ID_status = (Id)ast.get('Model__c') + '-' + (String)ast.get('Asset_Stage__c');
                    requiredMasterItemIds.add(ID_status);
                }
            }
            
            // **FIX: Query only the records we need instead of all records**
            if(!requiredMasterItemIds.isEmpty()){
                list<Asset_Historical_Count__b> total_asset_count = [
                    SELECT Asset_Count__c, Master_Item_ID__c, Asset_Status__c 
                    FROM Asset_Historical_Count__b 
                    WHERE Master_Item_ID__c IN :requiredMasterItemIds
                ];
                
                for(Asset_Historical_Count__b asst : total_asset_count){
                    asset_historical_map.put(asst.Master_Item_ID__c, asst.Asset_Count__c);            
                }
            }
            
            system.debug('asset_historical_map '+asset_historical_map);
            
            if(!asset_count_on_model.isEmpty()){
                for(AggregateResult ast : asset_count_on_model){
                    Asset_Historical_Count__b asst_his_obj = new Asset_Historical_Count__b();
                    system.debug('ast '+ast);
                    
                    string ID_status = (Id)ast.get('Model__c') + '-' + (string)ast.get('Asset_Stage__c');
                    system.debug('ast map '+asset_historical_map.get(ID_status));
                    system.debug('ID_status '+ID_status);
                    asst_his_obj.Master_Item_ID__c = ID_status;
                    asst_his_obj.Record_Updated_Date__c = system.now();
                    asst_his_obj.Object_Name__c = 'Master_Item__c';
                    if(asset_historical_map.get(ID_status) != null){
                        asst_his_obj.Asset_Count__c = (Integer)ast.get('countofrec') + asset_historical_map.get(ID_status);   
                    }else{
                        asst_his_obj.Asset_Count__c = (Integer)ast.get('countofrec');   
                    }
                    
                    asst_his_obj.Asset_Status__c = (string)ast.get('Asset_Stage__c');
                    Asset_Historical_Count_list.add(asst_his_obj);
                }
                if(!test.isRunningTest()){
                    database.insertImmediate(Asset_Historical_Count_list);   
                }         
            }
            
            List<AggregateResult> asset_count_grouped_on_Lot = [SELECT Max(Lot_no__r.name) lotname,Count(Id) countofrec
                                                                ,Lot_no__c
                                                                FROM Asset__c
                                                                WHERE Id IN: List_of_Asset
                                                                Group By Lot_no__c];
            set<id> lot_id_set = new set<id>();
            if(!asset_count_grouped_on_Lot.isEmpty()){            
                for(AggregateResult ast : asset_count_grouped_on_Lot){
                    lot_id_set.add((ID)ast.get('Lot_no__c'));
                }
            }
            
            map<Id,Lot__c> map_lot_count = new map<Id,Lot__c>([SELECT Count_Of_Sold_Assets__c,Count_Of_Recycled_Out_Assets__c FROM lot__c where id in :lot_id_set]);
            
            if(!asset_count_grouped_on_Lot.isEmpty()){
                for(AggregateResult ast : asset_count_grouped_on_Lot){
                    Lot__c lot_obj = new Lot__c();
                    lot_obj.id = (ID)ast.get('Lot_no__c');
                    Decimal soldasset = 0;
                    Decimal recycleasset = 0;
                    if(map_lot_count.get((ID)ast.get('Lot_no__c')).Count_Of_Sold_Assets__c != null){
                        soldasset = map_lot_count.get((ID)ast.get('Lot_no__c')).Count_Of_Sold_Assets__c;
                    }
                    if(map_lot_count.get((ID)ast.get('Lot_no__c')).Count_Of_Recycled_Out_Assets__c != null){
                        recycleasset = map_lot_count.get((ID)ast.get('Lot_no__c')).Count_Of_Recycled_Out_Assets__c;
                    }
                    system.debug('Lot id '+(ID)ast.get('Lot_no__c'));
                    if(Lot_asset_map.Containskey((string)ast.get('lotname')+'-'+'Sold')){ 
                        lot_obj.Count_Of_Sold_Assets__c = Lot_asset_map.get(ast.get('lotname')+'-'+'Sold') + soldasset;   
                    }
                    if(Lot_asset_map.Containskey((string)ast.get('lotname')+'-'+'Recycled Out')){ 
                        lot_obj.Count_Of_Recycled_Out_Assets__c = Lot_asset_map.get(ast.get('lotname')+'-'+'Recycled Out') + recycleasset;   
                    }
                    lot_list_updated.add(lot_obj);
                }   
                if(!lot_list_updated.isEmpty()){
                    RecursiveTriggerHandler.skip_all_lot_trigger = true;
                    update lot_list_updated;
                }
            }
            
            list<Assets_Defects__c> list_asset_def = [SELECT Id,Asset__c,Category_Defects__c,CreatedById
                                                     ,CreatedDate,Data_Archive__c,Discount_Offered__c,discount__c
                                                     ,IsDeleted,LastModifiedById,LastModifiedDate,Name,OwnerId
                                                     FROM Assets_Defects__c 
                                                     where Asset__c in:List_of_Asset];
            
            list<Asset_Data_Destruction__c> list_asset_data = [SELECT Asset_Category__c,Asset__c,CreatedById,CreatedDate,Data_Archive__c
                                                              ,Destruction__c,Erasuree_Date__c,Erasure_Date__c,Erasure_Method__c
                                                              ,Erasure_Source__c,Erasure_Status__c,HDDSerialNo__c,Id,IsDeleted
                                                              ,LastModifiedById,LastModifiedDate,LastReferencedDate,LastViewedDate
                                                              ,Lot_Id__c,Lot_No_F__c,Lot_No__c,Lot__c,Model__c,Name,Parent_Asset_SrNo__c
                                                              ,Parent_Asset__c,SystemModstamp,Tested_By__c 
                                                              FROM Asset_Data_Destruction__c 
                                                              where Asset__c in:List_of_Asset];
            
            list<Asset_return__c> list_asset_return = [SELECT Account__c,Asset__c,Category__c,Comments__c,CreatedById,CreatedDate
                                                       ,Credit_Amount__c,Data_Archive__c,Id,IsDeleted,LastActivityDate
                                                       ,LastModifiedById,LastModifiedDate,LastReferencedDate,LastViewedDate
                                                       ,Manufacturer__c,Model__c,Name,OwnerId,Reason__c,Received_Date_Returns__c
                                                       ,RMA_Credit__c,Sales_Order__c,Serial_No__c,Set_Asset_Stage__c,SKU__c,Status__c
                                                       ,Subcategory__c,SystemModstamp,Verified__c 
                                                       FROM Asset_Return__c where Asset__c in:List_of_Asset];
            
            list<WFHRequestAsset__c> list_wfh_asset = [SELECT AssetTag__c,CreatedById,CreatedDate,CustomerPortalID__c,Data_Archive__c
                                                        ,Id,IsDeleted,LastModifiedById,LastModifiedDate,Lot_Asset__c,Model__c
                                                        ,Name,Package__c,Product_Type__c,SerialNumber__c,SystemModstamp,WFH_Request__c 
                                                        FROM WFHRequestAsset__c 
                                                        where Lot_Asset__c in:List_of_Asset];
            
            RecursiveTriggerHandler.skip_all_masteritem_trigger = true;
            
            Data_Backup__c backup_obj = new Data_Backup__c();
            backup_obj.name = 'Assets backup as on '+system.today();
            insert backup_obj;
            
            // CSV generation for Asset Defects
            for(Assets_Defects__c ast_def : list_asset_def){
                string defect_name = ast_def.name != null? ast_def.name : '';
                string defect_id = ast_def.id != null? ast_def.id : '';
                string Asset = ast_def.Asset__c != null? ast_def.Asset__c : '';
                string category_defect = ast_def.Category_Defects__c != null? ast_def.Category_Defects__c : '';
                string created_by_id = ast_def.CreatedById != null? ast_def.CreatedById : '';
                string created_date = ast_def.CreatedDate != null? String.valueOf(ast_def.CreatedDate) : '';
                string Data_Archive = ast_def.Data_Archive__c != null? String.valueOf(ast_def.Data_Archive__c) : '';
                string Discount_Offered = ast_def.Discount_Offered__c != null? String.valueOf(ast_def.Discount_Offered__c) : '';
                string discount = ast_def.discount__c != null? String.valueOf(ast_def.discount__c) : '';
                string Deleted = ast_def.IsDeleted != null? String.valueOf(ast_def.IsDeleted) : '';
                string LastModifiedBy = ast_def.LastModifiedById != null? String.valueOf(ast_def.LastModifiedById) : '';
                string Owner = ast_def.OwnerId != null? String.valueOf(ast_def.OwnerId) : ''; 
                
                String csvRowVal = defect_id + ',' + defect_name + ',' + Asset + ',' + category_defect + ',' + created_by_id + ',' + created_date+ ',' + Data_Archive + ',' + Discount_Offered + ',' + discount + ',' + Deleted + ',' + LastModifiedBy + ',' + Owner;
                csvRowValues_defect.add(csvRowVal);
            }
            
            csvColumnHeader_defect = 'Id,Defect Name,Asset, Category Defect, Created By, Created Date,Data Archive,Discount Offered,Discount, Deleted By, Last Modified By, Owner \n';
            String csvFile1 = csvColumnHeader_defect + String.join(csvRowValues_defect,'\n');
            Attachment attach = new Attachment();
            Blob b;
            if(Test.isRunningTest()) { 
                b = blob.valueOf('Unit.Test');
            } else {
                b = Blob.valueOf(csvFile1);
            }        
            attach.Body = b;
            attach.Name = 'Asset Defect backup on '+system.now() +'.csv';
            attach.IsPrivate = false;
            attach.ParentId = backup_obj.id;
            if(!csvRowValues_defect.Isempty()){
                insert attach;
            }
            
            system.debug('list_asset_data size '+list_asset_data.size());
            
            // CSV generation for Asset Data Destruction
            for(Asset_Data_Destruction__c ast_dd : list_asset_data){
                string data_destruction_name = ast_dd.name != null? ast_dd.name : '';
                string data_destruction_id = ast_dd.id != null? ast_dd.id : '';
                string Asset_Category = ast_dd.Asset_Category__c != null? ast_dd.Asset_Category__c : '';
                string Asset = ast_dd.Asset__c != null? ast_dd.Asset__c : '';
                string created_by_id = ast_dd.CreatedById != null? ast_dd.CreatedById : '';
                string created_date = ast_dd.CreatedDate != null? String.valueOf(ast_dd.CreatedDate) : '';
                string Data_Archive = ast_dd.Data_Archive__c != null? String.valueOf(ast_dd.Data_Archive__c) : '';
                string Destruction = ast_dd.Destruction__c != null? String.valueOf(ast_dd.Destruction__c) : '';
                string Erasuree_Date = ast_dd.Erasuree_Date__c != null? String.valueOf(ast_dd.Erasuree_Date__c) : '';
                string Erasure_Method = ast_dd.Erasure_Method__c != null? String.valueOf(ast_dd.Erasure_Method__c) : '';
                string Deleted = ast_dd.IsDeleted != null? String.valueOf(ast_dd.IsDeleted) : '';
                string LastModifiedBy = ast_dd.LastModifiedById != null? String.valueOf(ast_dd.LastModifiedById) : '';
                string Erasure_Status = ast_dd.Erasure_Status__c != null? ast_dd.Erasure_Status__c : '';
                string Erasure_Source = ast_dd.Erasure_Source__c != null? ast_dd.Erasure_Source__c : '';
                string HDDSerialNo = ast_dd.HDDSerialNo__c != null? String.valueOf(ast_dd.HDDSerialNo__c) : '';
                string LastViewedDate = ast_dd.LastViewedDate != null? String.valueOf(ast_dd.LastViewedDate) : '';
                string LotId = ast_dd.Lot_Id__c != null? String.valueOf(ast_dd.Lot_Id__c) : '';
                string Lot_No = ast_dd.Lot_No_F__c != null? String.valueOf(ast_dd.Lot_No_F__c) : '';
                string Lot_Number = ast_dd.Lot_No__c != null? String.valueOf(ast_dd.Lot_No__c) : '';
                string Lot = ast_dd.Lot__c != null? String.valueOf(ast_dd.Lot__c) : '';
                string Model = ast_dd.Model__c != null? String.valueOf(ast_dd.Model__c) : '';
                string Parent_Asset_SN = ast_dd.Parent_Asset_SrNo__c != null? String.valueOf(ast_dd.Parent_Asset_SrNo__c) : '';
                string Parent_Asset = ast_dd.Parent_Asset__c != null? String.valueOf(ast_dd.Parent_Asset__c) : '';
                string System_stamp = ast_dd.SystemModstamp != null? String.valueOf(ast_dd.SystemModstamp) : '';
               string Tested_By = ast_dd.Tested_By__c != null? String.valueOf(ast_dd.Tested_By__c) : ''; //Modified by pradeep barla for 1065
               // string Tested_By = ast_dd.Tested_By__c != null? ast_dd.Tested_By__c : '';//Modified by pradeep barla for 1065
                string LastReferencedDate = ast_dd.LastReferencedDate != null? String.valueOf(ast_dd.LastReferencedDate) : '';
                string LastModified = ast_dd.LastModifiedDate != null? String.valueOf(ast_dd.LastModifiedDate) : ''; 
                
                String csvRowVal = data_destruction_id + ',' + data_destruction_name+','+Asset_Category+','+ Asset + ',' +created_by_id+','+created_date +','+Data_Archive + ',' + Destruction+','+Erasuree_Date +',' +Erasure_Method + ',' + Erasure_Status+','+Erasure_Source+ ',' +HDDSerialNo + ',' + LastViewedDate+','+LotId +','+Lot_No + ','+ Lot_Number+','+Lot+ ','+Model + ',' + Parent_Asset_SN+','+Parent_Asset+','+Deleted +','+LastModifiedBy + ','+ System_stamp+','+Tested_By+ ','+LastReferencedDate + ',' + LastModified;
                csvRowValues_for_dd.add(csvRowVal);
            }
            
            csvColumnHeader_dd = 'Id,Name,Asset Category,Asset,Created By,Created Date,Data Archive,Destruction,Erasuree Date,Erasure Method,Erasure Status,Erasure Source,HDDSerialNo,LastViewedDate,LotId,Lot No,Lot Number,Lot,Model,Parent Asset SN,Parent Asset, Deleted,Last Modified By,System Time Mode Stamp,Tested_By,LastReferencedDate,Last Modified Date \n';
            String csvFile2 = csvColumnHeader_dd + String.join(csvRowValues_for_dd,'\n');
            Attachment attach1 = new Attachment();
            Blob b1;
            if(Test.isRunningTest()) { 
                b1 = blob.valueOf('Unit.Test');
            } else {
                b1 = Blob.valueOf(csvFile2);
            }        
            attach1.Body = b1;
            attach1.Name = 'Data Destruction backup on '+system.now() +'.csv';
            attach1.IsPrivate = false;
            attach1.ParentId = backup_obj.id;
            if(!csvRowValues_for_dd.Isempty()){
                insert attach1;
            }
            
            // CSV generation for Asset Returns
            for(Asset_return__c asst : list_asset_return){
                String Account_var = asst.Account__c != null ? String.valueOf(asst.Account__c).escapeCsv() : '';
                String Asset_var = asst.Asset__c != null ? String.valueOf(asst.Asset__c).escapeCsv() : '';
                String Category_var = asst.Category__c != null ? String.valueOf(asst.Category__c).escapeCsv() : '';
                String Comments_var = asst.Comments__c != null ? String.valueOf(asst.Comments__c).escapeCsv() : '';
                String CreatedById_var = asst.CreatedById != null ? String.valueOf(asst.CreatedById).escapeCsv() : '';
                String CreatedDate_var = asst.CreatedDate != null ? String.valueOf(asst.CreatedDate).escapeCsv() : '';
                String Credit_Amount_var = asst.Credit_Amount__c != null ? String.valueOf(asst.Credit_Amount__c).escapeCsv() : '';
                String Data_Archive_var = asst.Data_Archive__c != null ? String.valueOf(asst.Data_Archive__c).escapeCsv() : '';
                String Id_var = asst.Id != null ? String.valueOf(asst.Id).escapeCsv() : '';
                String IsDeleted_var = asst.IsDeleted != null ? String.valueOf(asst.IsDeleted).escapeCsv() : '';
                String LastActivityDate_var = asst.LastActivityDate != null ? String.valueOf(asst.LastActivityDate).escapeCsv() : '';
                String LastModifiedById_var = asst.LastModifiedById != null ? String.valueOf(asst.LastModifiedById).escapeCsv() : '';
                String LastModifiedDate_var = asst.LastModifiedDate != null ? String.valueOf(asst.LastModifiedDate).escapeCsv() : '';
                String LastReferencedDate_var = asst.LastReferencedDate != null ? String.valueOf(asst.LastReferencedDate).escapeCsv() : '';
                String LastViewedDate_var = asst.LastViewedDate != null ? String.valueOf(asst.LastViewedDate).escapeCsv() : '';
                String Manufacturer_var = asst.Manufacturer__c != null ? String.valueOf(asst.Manufacturer__c).escapeCsv() : '';
                String Model_var = asst.Model__c != null ? String.valueOf(asst.Model__c).escapeCsv() : '';
                String Name_var = asst.Name != null ? String.valueOf(asst.Name).escapeCsv() : '';
                String OwnerId_var = asst.OwnerId != null ? String.valueOf(asst.OwnerId).escapeCsv() : '';
                String Reason_var = asst.Reason__c != null ? String.valueOf(asst.Reason__c).escapeCsv() : '';
                String Received_Date_Returns_var = asst.Received_Date_Returns__c != null ? String.valueOf(asst.Received_Date_Returns__c).escapeCsv() : '';
                String RMA_Credit_var = asst.RMA_Credit__c != null ? String.valueOf(asst.RMA_Credit__c).escapeCsv() : '';
                String Sales_Order_var = asst.Sales_Order__c != null ? String.valueOf(asst.Sales_Order__c).escapeCsv() : '';
                String Serial_No_var = asst.Serial_No__c != null ? String.valueOf(asst.Serial_No__c).escapeCsv() : '';
                String Set_Asset_Stage_var = asst.Set_Asset_Stage__c != null ? String.valueOf(asst.Set_Asset_Stage__c).escapeCsv() : '';
                String SKU_var = asst.SKU__c != null ? String.valueOf(asst.SKU__c).escapeCsv() : '';
                String Status_var = asst.Status__c != null ? String.valueOf(asst.Status__c).escapeCsv() : '';
                String Subcategory_var = asst.Subcategory__c != null ? String.valueOf(asst.Subcategory__c).escapeCsv() : '';
                String SystemModstamp_var = asst.SystemModstamp != null ? String.valueOf(asst.SystemModstamp).escapeCsv() : '';
                String Verified_var = asst.Verified__c != null ? String.valueOf(asst.Verified__c).escapeCsv() : '';
                
                String csvRowVal = Account_var+','+Asset_var+','+Category_var+','+Comments_var+','+CreatedById_var+','+CreatedDate_var+','+Credit_Amount_var+','+Data_Archive_var+','+Id_var+','+IsDeleted_var+','+LastActivityDate_var+','+LastModifiedById_var+','+LastModifiedDate_var+','+LastReferencedDate_var+','+LastViewedDate_var+','+Manufacturer_var+','+Model_var+','+Name_var+','+OwnerId_var+','+Reason_var+','+Received_Date_Returns_var+','+RMA_Credit_var+','+Sales_Order_var+','+Serial_No_var+','+Set_Asset_Stage_var+','+SKU_var+','+Status_var+','+Subcategory_var+','+SystemModstamp_var+','+Verified_var;
                csvRowValues_for_asst_return.add(csvRowVal);
            }
            
            csvColumnHeader_return = 'Account,Asset,Category,Comments,CreatedBy Id,Created Date,Credit Amount,Data Archive,Id,Deleted,Last Activity Date,Last Modified By,Last Modified Date,Last Referenced Date,Last Viewed Date,Manufacturer,Model,Name,Owner ,Reason,Received Date Returns,RMA Credit ,Sales_Order,Serial No,Set Asset Stage,SKU,Status,Subcategory,System Mod stamp,Verified \n';
            String csvFile3 = csvColumnHeader_return + String.join(csvRowValues_for_asst_return,'\n');
            Attachment attach2 = new Attachment();
            Blob b2;
            if(Test.isRunningTest()) { 
                b2 = blob.valueOf('Unit.Test');
            } else {
                b2 = Blob.valueOf(csvFile3);
            }        
            attach2.Body = b2;
            attach2.Name = 'Asset Return backup on '+system.now() +'.csv';
            attach2.IsPrivate = false;
            attach2.ParentId = backup_obj.id;
            if(!csvRowValues_for_asst_return.Isempty()){
                insert attach2;
            }
            
            // CSV generation for WFH Assets
            for(WFHRequestAsset__c asst : list_wfh_asset){
                String ID_var = asst.ID != null ? String.valueOf(asst.ID).escapeCsv() : '';
                String Deleted_var = asst.IsDeleted != null ? String.valueOf(asst.IsDeleted).escapeCsv() : '';
                String AssetName_var = asst.Name != null ? String.valueOf(asst.Name).escapeCsv() : '';
                String CreatedDate_var = asst.CreatedDate != null ? String.valueOf(asst.CreatedDate).escapeCsv() : '';
                String CreatedByID_var = asst.CreatedByID != null ? String.valueOf(asst.CreatedByID).escapeCsv() : '';
                String LastModifiedDate_var = asst.LastModifiedDate != null ? String.valueOf(asst.LastModifiedDate).escapeCsv() : '';
                String LastModifiedByID_var = asst.LastModifiedByID != null ? String.valueOf(asst.LastModifiedByID).escapeCsv() : '';
                String SystemModstamp_var = asst.SystemModstamp != null ? String.valueOf(asst.SystemModstamp).escapeCsv() : '';
                String WFHRequest_var = asst.WFH_Request__c != null ? String.valueOf(asst.WFH_Request__c).escapeCsv() : '';
                String AssetTag_var = asst.AssetTag__c != null ? String.valueOf(asst.AssetTag__c).escapeCsv() : '';
                String CustomerPortalID_var = asst.CustomerPortalID__c != null ? String.valueOf(asst.CustomerPortalID__c).escapeCsv() : '';
                String LotAsset_var = asst.Lot_Asset__c != null ? String.valueOf(asst.Lot_Asset__c).escapeCsv() : '';
                String Model_var = asst.Model__c != null ? String.valueOf(asst.Model__c).escapeCsv() : '';
                String Package_var = asst.Package__c != null ? String.valueOf(asst.Package__c).escapeCsv() : '';
                String ProductType_var = asst.Product_Type__c != null ? String.valueOf(asst.Product_Type__c).escapeCsv() : '';
                String SerialNumber_var = asst.SerialNumber__c != null ? String.valueOf(asst.SerialNumber__c).escapeCsv() : '';       
                
                String csvRowVal = AssetName_var + ',' + ID_var+','+ Deleted_var +','+CreatedDate_var+','+CreatedByID_var+','+ LastModifiedDate_var+','+LastModifiedByID_var +','+SystemModstamp_var +','+WFHRequest_var+','+','+AssetTag_var+','+ CustomerPortalID_var+','+LotAsset_var +','+Model_var +','+Package_var+','+ProductType_var+','+SerialNumber_var;
                csvRowValues_wfh.add(csvRowVal);
            }
            
            csvColumnHeader_wfh = 'Name,ID,Deleted,Created Date,Created By ID,Last Modified Date,Last Modified By ID,System Mod stamp,WFHRequest,Asset Tag,Customer Portal ID,Lot Asset,Model,Package,Product Type,Serial Number \n';
            String csvFile4 = csvColumnHeader_wfh + String.join(csvRowValues_wfh,'\n');
            Attachment attach3 = new Attachment();
            Blob b3;
            if(Test.isRunningTest()) { 
                b3 = blob.valueOf('Unit.Test');
            } else {
                b3 = Blob.valueOf(csvFile4);
            }        
            attach3.Body = b3;
            attach3.Name = 'WFH backup on '+system.now() +'.csv';
            attach3.IsPrivate = false;
            attach3.ParentId = backup_obj.id;
            if(!csvRowValues_wfh.Isempty()){
                insert attach3;
            }
            
            // CSV generation for All Assets - continuing in next part due to length
            for(Asset__c asst : List_of_Asset){
                String Id_var = asst.Id != null ? String.valueOf(asst.Id).escapeCsv() : '';
                String OwnerId_var = asst.OwnerId != null ? String.valueOf(asst.OwnerId).escapeCsv() : '';
                String IsDeleted_var = asst.IsDeleted != null ? String.valueOf(asst.IsDeleted).escapeCsv() : '';
                String Name_var = asst.Name != null ? String.valueOf(asst.Name).escapeCsv() : '';
                String Createddate_var = asst.Createddate != null ? String.valueOf(asst.Createddate).escapeCsv() : '';
                String CreatedById_var = asst.CreatedById != null ? String.valueOf(asst.CreatedById).escapeCsv() : '';
                String LastModifieddate_var = asst.LastModifieddate != null ? String.valueOf(asst.LastModifieddate).escapeCsv() : '';
                String LastModifiedById_var = asst.LastModifiedById != null ? String.valueOf(asst.LastModifiedById).escapeCsv() : '';
                String SystemModstamp_var = asst.SystemModstamp != null ? String.valueOf(asst.SystemModstamp).escapeCsv() : '';
                String LastVieweddate_var = asst.LastVieweddate != null ? String.valueOf(asst.LastVieweddate).escapeCsv() : '';
                String LastReferenceddate_var = asst.LastReferenceddate != null ? String.valueOf(asst.LastReferenceddate).escapeCsv() : '';
                String Account_Work_Instructions_var = asst.Account_Work_Instructions__c != null ? String.valueOf(asst.Account_Work_Instructions__c).escapeCsv() : '';
                String Account_var = asst.Account__c != null ? String.valueOf(asst.Account__c).escapeCsv() : '';
                String Acquisition_Cost_var = asst.Acquisition_Cost__c != null ? String.valueOf(asst.Acquisition_Cost__c).escapeCsv() : '';
                String AddOns_var = asst.AddOns__c != null ? String.valueOf(asst.AddOns__c).escapeCsv() : '';
                String Allocated_var = asst.Allocated__c != null ? String.valueOf(asst.Allocated__c).escapeCsv() : '';
                String AssetId_text_var = asst.AssetId_text__c != null ? String.valueOf(asst.AssetId_text__c).escapeCsv() : '';
                String Asset_Stage_var = asst.Asset_Stage__c != null ? String.valueOf(asst.Asset_Stage__c).escapeCsv() : '';
                String Asset_Tags_var = asst.Asset_Tags__c != null ? String.valueOf(asst.Asset_Tags__c).escapeCsv() : '';
                String Caddy_var = asst.Caddy__c != null ? String.valueOf(asst.Caddy__c).escapeCsv() : '';
                String Category_var = asst.Category__c != null ? String.valueOf(asst.Category__c).escapeCsv() : '';
                String Condition_var = asst.Condition__c != null ? String.valueOf(asst.Condition__c).escapeCsv() : '';
                String Cosmetic_Notes_var = asst.Cosmetic_Notes__c != null ? String.valueOf(asst.Cosmetic_Notes__c).escapeCsv() : '';
                String date_Soldd_var = asst.date_Soldd__c != null ? String.valueOf(asst.date_Soldd__c).escapeCsv() : '';
                String Asset_Tag_Lot_No_var = asst.Asset_Tag_Lot_No__c != null ? String.valueOf(asst.Asset_Tag_Lot_No__c).escapeCsv() : '';
                String Defects_var = asst.Defects__c != null ? String.valueOf(asst.Defects__c).escapeCsv() : '';
                String Destruction_Override_var = asst.Destruction_Override__c != null ? String.valueOf(asst.Destruction_Override__c).escapeCsv() : '';
                String Disposition_var = asst.Disposition__c != null ? String.valueOf(asst.Disposition__c).escapeCsv() : '';
                String Expected_Price_var = asst.Expected_Price__c != null ? String.valueOf(asst.Expected_Price__c).escapeCsv() : '';
                String Generate_SKU_var = asst.Generate_SKU__c != null ? String.valueOf(asst.Generate_SKU__c).escapeCsv() : '';
                String Handset_var = asst.Handset__c != null ? String.valueOf(asst.Handset__c).escapeCsv() : '';
                String Hard_Drive_Capacity_GB_var = asst.Hard_Drive_Capacity_GB__c != null ? String.valueOf(asst.Hard_Drive_Capacity_GB__c).escapeCsv() : '';
                String Hard_Drive_Capacity_UOM_var = asst.Hard_Drive_Capacity_UOM__c != null ? String.valueOf(asst.Hard_Drive_Capacity_UOM__c).escapeCsv() : '';
                String Hard_Drive_Size_var = asst.Hard_Drive_Size__c != null ? String.valueOf(asst.Hard_Drive_Size__c).escapeCsv() : '';
                String Hard_Drive_Speed_RPM_var = asst.Hard_Drive_Speed_RPM__c != null ? String.valueOf(asst.Hard_Drive_Speed_RPM__c).escapeCsv() : '';
                String Hard_Drive_Type_var = asst.Hard_Drive_Type__c != null ? String.valueOf(asst.Hard_Drive_Type__c).escapeCsv() : '';
                String Installed_CPU_Model_var = asst.Installed_CPU_Model__c != null ? String.valueOf(asst.Installed_CPU_Model__c).escapeCsv() : '';
                String Installed_Memory_GB_var = asst.Installed_Memory_GB__c != null ? String.valueOf(asst.Installed_Memory_GB__c).escapeCsv() : '';
                String Installed_Storage_Capacity_GB_var = asst.Installed_Storage_Capacity_GB__c != null ? String.valueOf(asst.Installed_Storage_Capacity_GB__c).escapeCsv() : '';
                String Licenses_var = asst.Licenses__c != null ? String.valueOf(asst.Licenses__c).escapeCsv() : '';
                String Location_var = asst.Location__c != null ? String.valueOf(asst.Location__c).escapeCsv() : '';
                String Lot_No_text_var = asst.Lot_No_text__c != null ? String.valueOf(asst.Lot_No_text__c).escapeCsv() : '';
                String Lot_No_var = asst.Lot_No__c != null ? String.valueOf(asst.Lot_No__c).escapeCsv() : '';
                String Lot_Package_var = asst.Lot_Package__c != null ? String.valueOf(asst.Lot_Package__c).escapeCsv() : '';
                String Manufacturer_var = asst.Manufacturer__c != null ? String.valueOf(asst.Manufacturer__c).escapeCsv() : '';
                String Master_Item_SKU_var = asst.Master_Item_SKU__c != null ? String.valueOf(asst.Master_Item_SKU__c).escapeCsv() : '';
                String Memory_Capacity_GB_var = asst.Memory_Capacity_GB__c != null ? String.valueOf(asst.Memory_Capacity_GB__c).escapeCsv() : '';
                String Memory_Speed_var = asst.Memory_Speed__c != null ? String.valueOf(asst.Memory_Speed__c).escapeCsv() : '';
                String Memory_Type_var = asst.Memory_Type__c != null ? String.valueOf(asst.Memory_Type__c).escapeCsv() : '';
                String Model_var = asst.Model__c != null ? String.valueOf(asst.Model__c).escapeCsv() : '';
                String Modell_var = asst.Modell__c != null ? String.valueOf(asst.Modell__c).escapeCsv() : '';
                String Next_Step_var = asst.Next_Step__c != null ? String.valueOf(asst.Next_Step__c).escapeCsv() : '';
                String Notes_var = asst.Notes__c != null ? String.valueOf(asst.Notes__c).escapeCsv() : '';
                String Outlets_var = asst.Outlets__c != null ? String.valueOf(asst.Outlets__c).escapeCsv() : '';
                String Pallet_Reference_var = asst.Pallet_Reference__c != null ? String.valueOf(asst.Pallet_Reference__c).escapeCsv() : '';
                String Parent_Asset_var = asst.Parent_Asset__c != null ? String.valueOf(asst.Parent_Asset__c).escapeCsv() : '';
                String Quantity_var = asst.Quantity__c != null ? String.valueOf(asst.Quantity__c).escapeCsv() : '';
                String R2_Status_var = asst.R2_Status__c != null ? String.valueOf(asst.R2_Status__c).escapeCsv() : '';
                String Reason_for_change_var = asst.Reason_for_change__c != null ? String.valueOf(asst.Reason_for_change__c).escapeCsv() : '';
                String SKU_var = asst.SKU__c != null ? String.valueOf(asst.SKU__c).escapeCsv() : '';
                String SODIMM_var = asst.SODIMM__c != null ? String.valueOf(asst.SODIMM__c).escapeCsv() : '';
                String Sales_Order_Number_var = asst.Sales_Order_Number__c != null ? String.valueOf(asst.Sales_Order_Number__c).escapeCsv() : '';
                String Sales_Rep_var = asst.Sales_Rep__c != null ? String.valueOf(asst.Sales_Rep__c).escapeCsv() : '';
                String Screen_Size_Inches_var = asst.Screen_Size_Inches__c != null ? String.valueOf(asst.Screen_Size_Inches__c).escapeCsv() : '';
                String Serial_Number_var = asst.Serial_Number__c != null ? String.valueOf(asst.Serial_Number__c).escapeCsv() : '';
                String Service_Applied_var = asst.Service_Applied__c != null ? String.valueOf(asst.Service_Applied__c).escapeCsv() : '';
                String Service_Assigned_var = asst.Service_Assigned__c != null ? String.valueOf(asst.Service_Assigned__c).escapeCsv() : '';
                String Stand_var = asst.Stand__c != null ? String.valueOf(asst.Stand__c).escapeCsv() : '';
                String Sub_Category_var = asst.Sub_Category__c != null ? String.valueOf(asst.Sub_Category__c).escapeCsv() : '';
                String Type_var = asst.Type__c != null ? String.valueOf(asst.Type__c).escapeCsv() : '';
                String UID_var = asst.UID__c != null ? String.valueOf(asst.UID__c).escapeCsv() : '';
                String Work_Instructions_var = asst.Work_Instructions__c != null ? String.valueOf(asst.Work_Instructions__c).escapeCsv() : '';
                String Grade_var = asst.Grade__c != null ? String.valueOf(asst.Grade__c).escapeCsv() : '';
                String Model_Number_var = asst.Model_Number__c != null ? String.valueOf(asst.Model_Number__c).escapeCsv() : '';
                String FMV_Offer_Price_var = asst.FMV_Offer_Price__c != null ? String.valueOf(asst.FMV_Offer_Price__c).escapeCsv() : '';
                String Sold_Price_var = asst.Sold_Price__c != null ? String.valueOf(asst.Sold_Price__c).escapeCsv() : '';
                String AccountID_var = asst.AccountID__c != null ? String.valueOf(asst.AccountID__c).escapeCsv() : '';
                String Part_Number_Name_var = asst.Part_Number_Name__c != null ? String.valueOf(asst.Part_Number_Name__c).escapeCsv() : '';
                String AppNameUsedTestSystem_var = asst.AppNameUsedTestSystem__c != null ? String.valueOf(asst.AppNameUsedTestSystem__c).escapeCsv() : '';
                String BarcodeScannerFunctional_var = asst.BarcodeScannerFunctional__c != null ? String.valueOf(asst.BarcodeScannerFunctional__c).escapeCsv() : '';
                String DetectsAllInstalledMemory_var = asst.DetectsAllInstalledMemory__c != null ? String.valueOf(asst.DetectsAllInstalledMemory__c).escapeCsv() : '';
                String DetectsCPUWithoutErrors_var = asst.DetectsCPUWithoutErrors__c != null ? String.valueOf(asst.DetectsCPUWithoutErrors__c).escapeCsv() : '';
                String FactoryResetPossible_var = asst.FactoryResetPossible__c != null ? String.valueOf(asst.FactoryResetPossible__c).escapeCsv() : '';
                String HasBattery_var = asst.HasBattery__c != null ? String.valueOf(asst.HasBattery__c).escapeCsv() : '';
                String InterfaceMethod_var = asst.InterfaceMethod__c != null ? String.valueOf(asst.InterfaceMethod__c).escapeCsv() : '';
                String KeyboardTest_var = asst.KeyboardTest__c != null ? String.valueOf(asst.KeyboardTest__c).escapeCsv() : '';
                String MousePointerWorks_var = asst.MousePointerWorks__c != null ? String.valueOf(asst.MousePointerWorks__c).escapeCsv() : '';
                String NetworkingPortsFunctional_var = asst.NetworkingPortsFunctional__c != null ? String.valueOf(asst.NetworkingPortsFunctional__c).escapeCsv() : '';
                String OSIntact_var = asst.OSIntact__c != null ? String.valueOf(asst.OSIntact__c).escapeCsv() : '';
                String OnboardSystemTest_var = asst.OnboardSystemTest__c != null ? String.valueOf(asst.OnboardSystemTest__c).escapeCsv() : '';
                String OtherTestsPerformed_var = asst.OtherTestsPerformed__c != null ? String.valueOf(asst.OtherTestsPerformed__c).escapeCsv() : '';
                String PointerKeyboardFunctional_var = asst.PointerKeyboardFunctional__c != null ? String.valueOf(asst.PointerKeyboardFunctional__c).escapeCsv() : '';
                String ScreenTest_var = asst.ScreenTest__c != null ? String.valueOf(asst.ScreenTest__c).escapeCsv() : '';
                String SystemPowersOn_var = asst.SystemPowersOn__c != null ? String.valueOf(asst.SystemPowersOn__c).escapeCsv() : '';
                String TestedWithHardDrive_var = asst.TestedWithHardDrive__c != null ? String.valueOf(asst.TestedWithHardDrive__c).escapeCsv() : '';
                String TouchScreenFunctional_var = asst.TouchScreenFunctional__c != null ? String.valueOf(asst.TouchScreenFunctional__c).escapeCsv() : '';
                String Listed_on_Ebay_var = asst.Listed_on_Ebay__c != null ? String.valueOf(asst.Listed_on_Ebay__c).escapeCsv() : '';
                String Internal_Notes_var = asst.Internal_Notes__c != null ? String.valueOf(asst.Internal_Notes__c).escapeCsv() : '';
                String WFHRequestAsset_var = asst.WFHRequestAsset__c != null ? String.valueOf(asst.WFHRequestAsset__c).escapeCsv() : '';
                String SOPackage_var = asst.SOPackage__c != null ? String.valueOf(asst.SOPackage__c).escapeCsv() : '';
                String FMV_for_Settlement_var = asst.FMV_for_Settlement__c != null ? String.valueOf(asst.FMV_for_Settlement__c).escapeCsv() : '';
                String Avg_Sold_Price_var = asst.Avg_Sold_Price__c != null ? String.valueOf(asst.Avg_Sold_Price__c).escapeCsv() : '';
                String Avg_Quoted_Price_var = asst.Avg_Quoted_Price__c != null ? String.valueOf(asst.Avg_Quoted_Price__c).escapeCsv() : '';
                String Revenue_Share_var = asst.Revenue_Share__c != null ? String.valueOf(asst.Revenue_Share__c).escapeCsv() : '';
                String Lot_Settled_var = asst.Lot_Settled__c != null ? String.valueOf(asst.Lot_Settled__c).escapeCsv() : '';
                String CategoryConfigId_var = asst.CategoryConfigId__c != null ? String.valueOf(asst.CategoryConfigId__c).escapeCsv() : '';
                String isPackaged_var = asst.isPackaged__c != null ? String.valueOf(asst.isPackaged__c).escapeCsv() : '';
                String DispositionMasterItem_var = asst.DispositionMasterItem__c != null ? String.valueOf(asst.DispositionMasterItem__c).escapeCsv() : '';
                String Data_Destruction_Count_var = asst.Data_Destruction_Count__c != null ? String.valueOf(asst.Data_Destruction_Count__c).escapeCsv() : '';
                String FMV_Price_Requested_var = asst.FMV_Price_Requested__c != null ? String.valueOf(asst.FMV_Price_Requested__c).escapeCsv() : '';
                String LocationName_var = asst.LocationName__c != null ? String.valueOf(asst.LocationName__c).escapeCsv() : '';
                String Installed_CPU_Model_OLD_var = asst.Installed_CPU_Model_OLD__c != null ? String.valueOf(asst.Installed_CPU_Model_OLD__c).escapeCsv() : '';
                String CPU_Model_var = asst.CPU_Model__c != null ? String.valueOf(asst.CPU_Model__c).escapeCsv() : '';
                String Installed_CPU_Quantity_var = asst.Installed_CPU_Quantity__c != null ? String.valueOf(asst.Installed_CPU_Quantity__c).escapeCsv() : '';
                String MonthSold_var = asst.MonthSold__c != null ? String.valueOf(asst.MonthSold__c).escapeCsv() : '';
                String FMV_Offer_Roll_Up_var = asst.FMV_Offer_Roll_Up__c != null ? String.valueOf(asst.FMV_Offer_Roll_Up__c).escapeCsv() : '';
                String Update_var = asst.Update__c != null ? String.valueOf(asst.Update__c).escapeCsv() : '';
                String Category_Name_var = asst.Category_Name__c != null ? String.valueOf(asst.Category_Name__c).escapeCsv() : '';
                String Resale_Cost_from_Config_var = asst.Resale_Cost_from_Config__c != null ? String.valueOf(asst.Resale_Cost_from_Config__c).escapeCsv() : '';
                String Resale_Difficulty_var = asst.Resale_Difficulty__c != null ? String.valueOf(asst.Resale_Difficulty__c).escapeCsv() : '';
                String Scrap_Value_Config_var = asst.Scrap_Value_Config__c != null ? String.valueOf(asst.Scrap_Value_Config__c).escapeCsv() : '';
                String Calculate_FMV_For_Settlement_var = asst.Calculate_FMV_For_Settlement__c != null ? String.valueOf(asst.Calculate_FMV_For_Settlement__c).escapeCsv() : '';
                String Commission_Paid_var = asst.Commission_Paid__c != null ? String.valueOf(asst.Commission_Paid__c).escapeCsv() : '';
                String Commission_Sales_Rep_var = asst.Commission_Sales_Rep__c != null ? String.valueOf(asst.Commission_Sales_Rep__c).escapeCsv() : '';
                String Tiered_FMV_Formula_var = asst.Tiered_FMV_Formula__c != null ? String.valueOf(asst.Tiered_FMV_Formula__c).escapeCsv() : '';
                String Category_Config_var = asst.Category_Config__c != null ? String.valueOf(asst.Category_Config__c).escapeCsv() : '';
                String Month_for_Commission_Calculation_var = asst.Month_for_Commission_Calculation__c != null ? String.valueOf(asst.Month_for_Commission_Calculation__c).escapeCsv() : '';
                String Year_for_Commision_Calc_var = asst.Year_for_Commision_Calc__c != null ? String.valueOf(asst.Year_for_Commision_Calc__c).escapeCsv() : '';
                String AutoGenSerialNo_var = asst.AutoGenSerialNo__c != null ? String.valueOf(asst.AutoGenSerialNo__c).escapeCsv() : '';
                String Bulk_var = asst.Bulk__c != null ? String.valueOf(asst.Bulk__c).escapeCsv() : '';
                String Manufacturers_var = asst.Manufacturers__c != null ? String.valueOf(asst.Manufacturers__c).escapeCsv() : '';
                String In_Parent_Asset_var = asst.In_Parent_Asset__c != null ? String.valueOf(asst.In_Parent_Asset__c).escapeCsv() : '';
                String Tracking_No_var = asst.Tracking_No__c != null ? String.valueOf(asst.Tracking_No__c).escapeCsv() : '';
                String Child_Asset_Summary_var = asst.Child_Asset_Summary__c != null ? String.valueOf(asst.Child_Asset_Summary__c).escapeCsv() : '';
                String MI_CPU_Model_IDs_var = asst.MI_CPU_Model_IDs__c != null ? String.valueOf(asst.MI_CPU_Model_IDs__c).escapeCsv() : '';
                String MI_CPU_Models_var = asst.MI_CPU_Models__c != null ? String.valueOf(asst.MI_CPU_Models__c).escapeCsv() : '';
                String Dummydate_var = asst.Dummydate__c != null ? String.valueOf(asst.Dummydate__c).escapeCsv() : '';
                String Lot_Status_var = asst.Lot_Status__c != null ? String.valueOf(asst.Lot_Status__c).escapeCsv() : '';
                String Securaze_Label_var = asst.Securaze_Label__c != null ? String.valueOf(asst.Securaze_Label__c).escapeCsv() : '';
                String Calculate_FMV_For_Settlement_trigger_var = asst.Calculate_FMV_For_Settlement_trigger__c != null ? String.valueOf(asst.Calculate_FMV_For_Settlement_trigger__c).escapeCsv() : '';
                String AssetID_18_var = asst.AssetID_18__c != null ? String.valueOf(asst.AssetID_18__c).escapeCsv() : '';
                String Lot_Priority_Score_var = asst.Lot_Priority_Score__c != null ? String.valueOf(asst.Lot_Priority_Score__c).escapeCsv() : '';
                String Backing_Bid_Provided_var = asst.Backing_Bid_Provided__c != null ? String.valueOf(asst.Backing_Bid_Provided__c).escapeCsv() : '';
                String Total_Discount_var = asst.Total_Discount__c != null ? String.valueOf(asst.Total_Discount__c).escapeCsv() : '';
                String Lot_Package_formula_var = asst.Lot_Package_formula__c != null ? String.valueOf(asst.Lot_Package_formula__c).escapeCsv() : '';
                String Backing_Bidder_var = asst.Backing_Bidder__c != null ? String.valueOf(asst.Backing_Bidder__c).escapeCsv() : '';
                String Weight_lbs_var = asst.Weight_lbs__c != null ? String.valueOf(asst.Weight_lbs__c).escapeCsv() : '';
                String Defect_Checkbox_var = asst.Defect_Checkbox__c != null ? String.valueOf(asst.Defect_Checkbox__c).escapeCsv() : '';
                String Box_Location_var = asst.Box_Location__c != null ? String.valueOf(asst.Box_Location__c).escapeCsv() : '';
                String Year_for_Commision_Calc_text_var = asst.Year_for_Commision_Calc_text__c != null ? String.valueOf(asst.Year_for_Commision_Calc_text__c).escapeCsv() : '';
                String Not_Sold_var = asst.Not_Sold__c != null ? String.valueOf(asst.Not_Sold__c).escapeCsv() : '';
                String AssetIDtextLength_var = asst.AssetIDtextLength__c != null ? String.valueOf(asst.AssetIDtextLength__c).escapeCsv() : '';
                String Warehouse_var = asst.Warehouse__c != null ? String.valueOf(asst.Warehouse__c).escapeCsv() : '';
                String Asset_Return_var = asst.Asset_Return__c != null ? String.valueOf(asst.Asset_Return__c).escapeCsv() : '';
                String Estimated_Weight_var = asst.Estimated_Weight__c != null ? String.valueOf(asst.Estimated_Weight__c).escapeCsv() : '';
                String Offset_Price_AR_var = asst.Offset_Price_AR__c != null ? String.valueOf(asst.Offset_Price_AR__c).escapeCsv() : '';
                String Installed_Operating_System_var = asst.Installed_Operating_System__c != null ? String.valueOf(asst.Installed_Operating_System__c).escapeCsv() : '';
                String Calculated_Resale_Value_var = asst.Calculated_Resale_Value__c != null ? String.valueOf(asst.Calculated_Resale_Value__c).escapeCsv() : '';
                String Asset_Stage_RO_var = asst.Asset_Stage_RO__c != null ? String.valueOf(asst.Asset_Stage_RO__c).escapeCsv() : '';
                String Value_Estimate_for_Inventory_var = asst.Value_Estimate_for_Inventory__c != null ? String.valueOf(asst.Value_Estimate_for_Inventory__c).escapeCsv() : '';
                String Asset_Return_date_var = asst.Asset_Return_date__c != null ? String.valueOf(asst.Asset_Return_date__c).escapeCsv() : '';
                String Asset_Return_Reason_var = asst.Asset_Return_Reason__c != null ? String.valueOf(asst.Asset_Return_Reason__c).escapeCsv() : '';
                String Asset_Return_Stage_var = asst.Asset_Return_Stage__c != null ? String.valueOf(asst.Asset_Return_Stage__c).escapeCsv() : '';
                String Model_From_Securaze_var = asst.Model_From_Securaze__c != null ? String.valueOf(asst.Model_From_Securaze__c).escapeCsv() : '';
                String Model_From_Securaze_frm_var = asst.Model_From_Securaze_frm__c != null ? String.valueOf(asst.Model_From_Securaze_frm__c).escapeCsv() : '';
                String Processing_Center_var = asst.Processing_Center__c != null ? String.valueOf(asst.Processing_Center__c).escapeCsv() : '';
                String Shipped_date_var = asst.Shipped_date__c != null ? String.valueOf(asst.Shipped_date__c).escapeCsv() : '';
                String Settlement_date_var = asst.Settlement_date__c != null ? String.valueOf(asst.Settlement_date__c).escapeCsv() : '';
                String Spec_Summary_var = asst.Spec_Summary__c != null ? String.valueOf(asst.Spec_Summary__c).escapeCsv() : '';
                String Internal_Brand_var = asst.Internal_Brand__c != null ? String.valueOf(asst.Internal_Brand__c).escapeCsv() : '';
                String Razor_ID_var = asst.Razor_ID__c != null ? String.valueOf(asst.Razor_ID__c).escapeCsv() : '';
                String Lot_Acquisition_Cost_var = asst.Lot_Acquisition_Cost__c != null ? String.valueOf(asst.Lot_Acquisition_Cost__c).escapeCsv() : '';
                String Backing_Bid_Provided_By_var = asst.Backing_Bid_Provided_By__c != null ? String.valueOf(asst.Backing_Bid_Provided_By__c).escapeCsv() : '';
                String Defects_RO_var = asst.Defects_RO__c != null ? String.valueOf(asst.Defects_RO__c).escapeCsv() : '';
                String Exclude_from_Disposition_Review_var = asst.Exclude_from_Disposition_Review__c != null ? String.valueOf(asst.Exclude_from_Disposition_Review__c).escapeCsv() : '';
                String Form_Factor_var = asst.Form_Factor__c != null ? String.valueOf(asst.Form_Factor__c).escapeCsv() : '';
                String Net_Profit_Estimate_var = asst.Net_Profit_Estimate__c != null ? String.valueOf(asst.Net_Profit_Estimate__c).escapeCsv() : '';
                String Parent_Asset_Stage_var = asst.Parent_Asset_Stage__c != null ? String.valueOf(asst.Parent_Asset_Stage__c).escapeCsv() : '';
                String Portal_Last_Updated_var = asst.Portal_Last_Updated__c != null ? String.valueOf(asst.Portal_Last_Updated__c).escapeCsv() : '';
                String Quote_Calculation_var = asst.Quote_Calculation__c != null ? String.valueOf(asst.Quote_Calculation__c).escapeCsv() : '';
                String Sales_Order_Type_var = asst.Sales_Order_Type__c != null ? String.valueOf(asst.Sales_Order_Type__c).escapeCsv() : '';
                String SO_Stage_var = asst.SO_Stage__c != null ? String.valueOf(asst.SO_Stage__c).escapeCsv() : '';
                String Spec_Summary_Text_var = asst.Spec_Summary_Text__c != null ? String.valueOf(asst.Spec_Summary_Text__c).escapeCsv() : '';
                String Supervisor_var = asst.Supervisor__c != null ? String.valueOf(asst.Supervisor__c).escapeCsv() : '';
                String trsfrToAZ_var = asst.trsfrToAZ__c != null ? String.valueOf(asst.trsfrToAZ__c).escapeCsv() : '';
                String trsfrToTX_var = asst.trsfrToTX__c != null ? String.valueOf(asst.trsfrToTX__c).escapeCsv() : '';
                
                String csvRowVal = Id_var+','+OwnerId_var+','+IsDeleted_var+','+Name_var+','+Createddate_var+','+CreatedById_var+','+LastModifieddate_var+','+LastModifiedById_var+','+SystemModstamp_var+','+LastVieweddate_var+','+LastReferenceddate_var+','+Account_Work_Instructions_var+','+Account_var+','+Acquisition_Cost_var+','+AddOns_var+','+Allocated_var+','+AssetId_text_var+','+Asset_Stage_var+','+Asset_Tags_var+','+Caddy_var+','+Category_var+','+Condition_var+','+Cosmetic_Notes_var+','+date_Soldd_var+','+Asset_Tag_Lot_No_var+','+Defects_var+','+Destruction_Override_var+','+Disposition_var+','+Expected_Price_var+','+Generate_SKU_var+','+Handset_var+','+Hard_Drive_Capacity_GB_var+','+Hard_Drive_Capacity_UOM_var+','+Hard_Drive_Size_var+','+Hard_Drive_Speed_RPM_var+','+Hard_Drive_Type_var+','+Installed_CPU_Model_var+','+Installed_Memory_GB_var+','+Installed_Storage_Capacity_GB_var+','+Licenses_var+','+Location_var+','+Lot_No_text_var+','+Lot_No_var+','+Lot_Package_var+','+Manufacturer_var+','+Master_Item_SKU_var+','+Memory_Capacity_GB_var+','+Memory_Speed_var+','+Memory_Type_var+','+Model_var+','+Modell_var+','+Next_Step_var+','+Notes_var+','+Outlets_var+','+Pallet_Reference_var+','+Parent_Asset_var+','+Quantity_var+','+R2_Status_var+','+Reason_for_change_var+','+SKU_var+','+SODIMM_var+','+Sales_Order_Number_var+','+Sales_Rep_var+','+Screen_Size_Inches_var+','+Serial_Number_var+','+Service_Applied_var+','+Service_Assigned_var+','+Stand_var+','+Sub_Category_var+','+Type_var+','+UID_var+','+Work_Instructions_var+','+Grade_var+','+Model_Number_var+','+FMV_Offer_Price_var+','+Sold_Price_var+','+AccountID_var+','+Part_Number_Name_var+','+AppNameUsedTestSystem_var+','+BarcodeScannerFunctional_var+','+DetectsAllInstalledMemory_var+','+DetectsCPUWithoutErrors_var+','+FactoryResetPossible_var+','+HasBattery_var+','+InterfaceMethod_var+','+KeyboardTest_var+','+MousePointerWorks_var+','+NetworkingPortsFunctional_var+','+OSIntact_var+','+OnboardSystemTest_var+','+OtherTestsPerformed_var+','+PointerKeyboardFunctional_var+','+ScreenTest_var+','+SystemPowersOn_var+','+TestedWithHardDrive_var+','+TouchScreenFunctional_var+','+Listed_on_Ebay_var+','+Internal_Notes_var+','+WFHRequestAsset_var+','+SOPackage_var+','+FMV_for_Settlement_var+','+Avg_Sold_Price_var+','+Avg_Quoted_Price_var+','+Revenue_Share_var+','+Lot_Settled_var+','+CategoryConfigId_var+','+isPackaged_var+','+DispositionMasterItem_var+','+Data_Destruction_Count_var+','+FMV_Price_Requested_var+','+LocationName_var+','+Installed_CPU_Model_OLD_var+','+CPU_Model_var+','+Installed_CPU_Quantity_var+','+MonthSold_var+','+FMV_Offer_Roll_Up_var+','+Update_var+','+Category_Name_var+','+Resale_Cost_from_Config_var+','+Resale_Difficulty_var+','+Scrap_Value_Config_var+','+Calculate_FMV_For_Settlement_var+','+Commission_Paid_var+','+Commission_Sales_Rep_var+','+Tiered_FMV_Formula_var+','+Category_Config_var+','+Month_for_Commission_Calculation_var+','+Year_for_Commision_Calc_var+','+AutoGenSerialNo_var+','+Bulk_var+','+Manufacturers_var+','+In_Parent_Asset_var+','+Tracking_No_var+','+Child_Asset_Summary_var+','+MI_CPU_Model_IDs_var+','+MI_CPU_Models_var+','+Dummydate_var+','+Lot_Status_var+','+Securaze_Label_var+','+Calculate_FMV_For_Settlement_trigger_var+','+AssetID_18_var+','+Lot_Priority_Score_var+','+Backing_Bid_Provided_var+','+Total_Discount_var+','+Lot_Package_formula_var+','+Backing_Bidder_var+','+Weight_lbs_var+','+Defect_Checkbox_var+','+Box_Location_var+','+Year_for_Commision_Calc_text_var+','+Not_Sold_var+','+AssetIDtextLength_var+','+Warehouse_var+','+Asset_Return_var+','+Estimated_Weight_var+','+Offset_Price_AR_var+','+Installed_Operating_System_var+','+Calculated_Resale_Value_var+','+Asset_Stage_RO_var+','+Value_Estimate_for_Inventory_var+','+Asset_Return_date_var+','+Asset_Return_Reason_var+','+Asset_Return_Stage_var+','+Model_From_Securaze_var+','+Model_From_Securaze_frm_var+','+Processing_Center_var+','+Shipped_date_var+','+Settlement_date_var+','+Spec_Summary_var+','+Internal_Brand_var+','+Razor_ID_var+','+Lot_Acquisition_Cost_var+','+Backing_Bid_Provided_By_var+','+Defects_RO_var+','+Exclude_from_Disposition_Review_var+','+Form_Factor_var+','+Net_Profit_Estimate_var+','+Parent_Asset_Stage_var+','+Portal_Last_Updated_var+','+Quote_Calculation_var+','+Sales_Order_Type_var+','+SO_Stage_var+','+Spec_Summary_Text_var+','+Supervisor_var+','+trsfrToAZ_var+','+trsfrToTX_var;
                csvRowValues_for_all_assets.add(csvRowVal);
            }
            
            csvColumnHeader_all_assets = 'ID,OwnerID,Deleted,AssetName,Createddate,CreatedByID,LastModifieddate,LastModifiedByID,SystemModstamp,LastVieweddate,LastReferenceddate,AccountWorkInstructions,Account,AcquisitionCost,Add-Ons,Allocated,AssetIdtext,AssetStage,AssetTag,Caddy,Category,Condition,CosmeticNotes,dateSold,AssetTagLotNo,Defects,DestructionOverride,Disposition,ExpectedPrice,GenerateSKU,Handset,HardDriveCapacity(GB),HardDriveCapacityUOM,HardDriveSize,HardDriveSpeed(RPM),HardDriveType,InstalledCPUModel,InstalledMemory(GB),InstalledStorageCapacity(GB),Licenses,Location,LotNotext,LotNumber,LotPackage,Manufacturer-OLD,MasterItemSKU,MemoryCapacity(GB),MemorySpeed,MemoryType,PartNumber,Model,NextStep,BuyerNotes,Outlets,PalletReference,ParentAsset,Quantity,R2Status,Reasonforchange,SKU,SODIMM,SalesOrderNumber,SalesRep,ScreenSize(Inches),SerialNumber,ServiceApplied,ServiceAssigned,Stand,Sub-Category,Type,UID,WorkInstruction,Grade,ModelNumber,FMVOfferPrice,SoldPrice,AccountID,PartNumberName,Nameofapplicationusedtotestsystem,BarcodeScannerFunctions,Detectsallinstalledmemory,DetectsCPUwithouterrors,FactoryResetPossible,HasBattery(LaptopsOnly),InterfaceMethod,KeyboardTest,Mouse/PointerWorks,NetworkingPortsFunctional,OSIntactandFunctional,OnboardSystemtestsandresult,Othertestsperformedandresult,PointerandKeyboardFunctional,ScreenTest,SystemPowersOn,SystemTestedwithHardDrive,TouchscreenFunctional,ListedonEbay,InternalNotes,WFHAsset,SOPackage,FMVforSettlement,AvgSoldPrice,AvgQuotedPrice,RevenueShare,LotSettled,CategoryConfigId,isPackaged,DispositionMasterItem,DataDestructionCount,FMVPriceRequested,LocationName,InstalledCPUModelOLD,CPUModel,InstalledCPUQuantity,MonthSold,FMVOfferRollUp,Update,CategoryName,ResaleCostfromConfig,ResaleDifficulty,ScrapValueConfig,CalculateFMVForSettlementRO,CommissionPaid,CommissionSalesRep,TieredFMVFormula,CategoryConfig,MonthforCommissionCalculation,YearforCommisionCalc,AutoGenSerialNo,Bulk,Manufacturer,InParentAsset,TrackingNo,ChildAssetSummary,MICPUModelID,MICPUModel,Dummydate,LotStatus,SecurazeLabel,CalculateFMVForSettlement,AssetID(18),LotPriorityScore,BackingBidProvided,TotalDiscount,LotPackageformula,BackingBidder,Weight(lbs),Defect,BoxLocation,YearforCommisionCalctext,NotSold,AssetIDtextLength,Warehouse,AssetReturn,EstimatedWeight,OffsetPriceAR,InstalledOperatingSystem,CalculatedResaleValue,AssetStage,ValueEstimateforInventory,AssetReturndate,AssetReturnReason,AssetReturnStage,ModelFromSecuraze,ModelFromSecuraze,ProcessingCenter,Shippeddate,Settlementdate,SpecSummary,InternalBrand,RazorID,LotAcquisitionCost,BackingBidProvidedBy,Defects,ExcludefromDispositionReview,FormFactor,NetProfitEstimate,ParentAssetStage,PortalLastUpdated,QuoteCalculation,SalesOrderType,SOStage,SpecSummaryText,Supervisor,trsfrToAZ,trsfrToTX \n';
            String csvFile5 = csvColumnHeader_all_assets + String.join(csvRowValues_for_all_assets,'\n');
            Attachment attach5 = new Attachment();
            Blob b5;
            if(Test.isRunningTest()) { 
                b5 = blob.valueOf('Unit.Test');
            } else {
                b5 = Blob.valueOf(csvFile5);
            }        
            attach5.Body = b5;
            attach5.Name = 'All Asset backup on '+system.now() +'.csv';
            attach5.IsPrivate = false;
            attach5.ParentId = backup_obj.id;
            if(!csvRowValues_for_all_assets.Isempty()){
                insert attach5; 
            }
            
            RecursiveTriggerHandler.skip_all_asset_trigger = true;
            delete list_asset_data;
            delete list_asset_def;
            delete list_asset_return;
            delete list_wfh_asset;
            RecursiveTriggerHandler.skip_all_asset_trigger = true;
            delete List_of_Asset;
            system.debug('completed');
            system.debug('listofAssetsafter delete'+List_of_Asset);
        }
    }    
    
    global void finish(Database.BatchableContext bc){
        // Add any post-processing logic here if needed
    }
    
    global void execute(SchedulableContext scon) {
        Database.executeBatch(new Delete_process_for_asset(), 5);
    }
}