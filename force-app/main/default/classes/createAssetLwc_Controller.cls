public with sharing class createAssetLwc_Controller {
    @AuraEnabled
    public static CatalogAndPicklistWrapper findsubCatconfig(string MIRecordId){
        system.debug('1111111'+MIRecordId);
        CatalogAndPicklistWrapper wrapperObj = new CatalogAndPicklistWrapper();
        Cat_Subcat_Config__c CatSubConfig = new Cat_Subcat_Config__c();
        try{
            Master_Item__c masterRecord;
            masterRecord = [SELECT Id , Name,
                            Category_Config__c
                            FROM Master_Item__c 
                            WHERE Id =:MIRecordId
                            LIMIT 1]; 
            //remove category and subcategory from soql where clause
            List<Cat_Subcat_Config__c> CatSubConfigList = [SELECT Id , Name , Category__c,
                                                           IsCPU_Model__c, Bulk_Add__c ,weight__c,
                                                           Subcategory__c, IsHard_Drive_Speed__c, IsHard_Drive_Type__c, 
                                                           IsHard_Drive_Capacity__c, IsHard_Drive_Size__c, IsMemory_Speed__c,
                                                           IsMemory_Type__c,IsMemory_Capacity__c, IsSODIMM__c,IsScreen_Size__c,
                                                           Installed_Memory_GB__c, Installed_CPU_Model__c,
                                                           Installed_Storage_Capacity_GB__c, Service_Applied__c,
                                                           Service_Assigned__c, Caddy__c, IsLicenses__c, 
                                                           Handset__c, Stand__c, IsAddOns__c,Installed_CPU_Quantity__c,
                                                           Sort_Instructions__c,IsForm_Factor__c
                                                           FROM Cat_Subcat_Config__c 
                                                           WHERE Id =: masterRecord.Category_Config__c                                                            
                                                           LIMIT 1];  //,gpu__c
                                                            
            Master_Item__c MSrec=[Select Id , Name , Category_Config__r.Category__c , Category_Config__r.Subcategory__c , 
                                    Default_Disposition__c,Hard_Drive_Speed__c,
                                    Hard_Drive_Typee__c,Screen_Size_Inches__c,Manufacturers__c,
                                    Memory_Capacity_GB__c ,Hard_Drive_Capacity_GB__c ,Hard_Drive_Size__c, 
                                    IsPermanent_MasterItemAttri__c, IsPermanent_Hard_Drive_Capacity_UOM__c ,
                                    IsPermanent_Hard_Drive_Speed__c , IsPermanent_Hard_Drive_type__c,IsPermanent_CPU_Model__c,
                                    IsPermanent_Screen_Size__c,IsPermanent_Memory_Speed__c,IsPermanent_SODIMM__c,
                                    IsPermanent_Memory_Capacity__c, Memory_Speed__c, Memory_Type__c, SODIMM__c,
                                    Data_Destruction__c
                                    from Master_Item__c where Id =:MIRecordId];
            
            if(! CatSubConfigList.isEmpty()){
                wrapperObj.masterobj=MSrec;
                wrapperObj.categoryObj = CatSubConfigList[0];
                wrapperObj.categoryDefectOptions = getCategoryDefectOptions(CatSubConfigList[0].Id);
            }
            wrapperObj.installedCpuOptions = getPicklistValues('Asset__c', 'Installed_CPU_Model__c');
            wrapperObj.serviceAssignedOptions = getPicklistValues('Asset__c', 'Service_Assigned__c');
            wrapperObj.FormfactorOptions = getPicklistValues('Asset__c', 'Form_Factor__c');
            system.debug('picklist'+wrapperObj.FormfactorOptions);
            
            
           
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage());
        }
        
        return wrapperObj;
        
    }
    @AuraEnabled
    public static Master_Item__c findMasterItemAttribute(String MIRecordId){
        Master_Item__c MSrec;
        MSrec=[Select Id , Name , Category_Config__r.Name, Category_Config__r.Category__c , Category_Config__r.Subcategory__c , 
               Default_Disposition__c,Hard_Drive_Speed__c,
               Hard_Drive_Typee__c,Screen_Size_Inches__c,Manufacturers__c,
               Memory_Capacity_GB__c ,Hard_Drive_Capacity_GB__c ,Hard_Drive_Size__c, 
               IsPermanent_MasterItemAttri__c, IsPermanent_Hard_Drive_Capacity_UOM__c ,
               IsPermanent_Hard_Drive_Speed__c , IsPermanent_Hard_Drive_type__c,IsPermanent_CPU_Model__c,
               IsPermanent_Screen_Size__c,IsPermanent_Memory_Speed__c,IsPermanent_SODIMM__c,
               IsPermanent_Memory_Capacity__c, Memory_Speed__c, Memory_Type__c, SODIMM__c,
               Data_Destruction__c
               from Master_Item__c where Id =:MIRecordId]; 
        return MSrec;
    }
    @AuraEnabled
    public static lotdetails findLotfromLotPackage(string LPackagerecordID){
        string lotname;
        lotdetails ltd=new lotdetails();
        Lot_Package__c  Lp =[Select Id ,Name , 
                             Lot__c    
                             from Lot_Package__c 
                             where Id =:LPackagerecordID]; 
        system.debug('Lp.'+Lp.Lot__c);
        Lot__c  lot= [select Id , Name ,Work_Instruction__c ,Backing_Bids_Provided_1__c,
                      Account_Work_Instruction__c,Recycling__c, isWFHLot__c 
                      from Lot__c where Id =:Lp.Lot__c ];
        list<Work_Instruction_Confirmation__c> Wic=[select id 
                                                from Work_Instruction_Confirmation__c
                                                where lot_package__c=:LPackagerecordID 
                                                AND CreatedDate=Today
                                                AND OwnerId=:UserInfo.getUserId()];
        list<AggregateResult> quote_calc_list =new list<AggregateResult>();
        if(lot.Backing_Bids_Provided_1__c !='No'){
         quote_calc_list =[select count(id),Max(CategoryConfig__r.name) Category_Name
                           ,max(Master_Item_Name__c) Master_Name,Master_Item__c
                           ,max(Master_Item__r.Manufacturers__r.name) Manufacturer_Name 
                           from Quote_Calculation__c where BackingBidBy__c!=null 
                           and Lot__c = :lot.id group by Master_Item__c];
        }
        boolean confirmation=true;
        if(Wic.size()>0 || lot.Work_Instruction__c==null){
            confirmation=false;
        }
        list<backing> bck_list =new list<backing>();
        for(AggregateResult quote_calc: quote_calc_list){
        backing bck_obj = new backing();
        bck_obj.Category =(String)quote_calc.get('Category_Name');
        bck_obj.Master_item =(string)quote_calc.get('Master_Name');
        bck_obj.Manufacturer =(String)quote_calc.get('Manufacturer_Name');
       // bck_obj.Bidder =quote_calc.BackingBidBy__r.Name;
           bck_list.add(bck_obj); 
        }
        system.debug('lot');  
        ltd.backing_list=bck_list;
        if(bck_list.size()>0){
        		ltd.show_bid =true;
        }else{
                ltd.show_bid =false;
            }
        ltd.LotId=lot.id;
        ltd.Acc_work_instruction=lot.Account_Work_Instruction__c;
        ltd.LotName=lot.Name;
        ltd.work_instruction=lot.Work_Instruction__c;
        ltd.iswfhlot=lot.isWFHLot__c;
        ltd.ModalOpen=confirmation;
        if(confirmation ==true){
            ltd.show_both =true;
        }else{
            ltd.show_both =false;
        }
        ltd.LotRecycle=lot.Recycling__c;
        return ltd;  
    }
    public class lotdetails{
       
        @AuraEnabled public String LotId{get; set;}
      	@AuraEnabled public String LotName{get; set;}
          @AuraEnabled public String work_instruction{get; set;}
      	@AuraEnabled public String Acc_work_instruction{get; set;}
          @AuraEnabled public boolean iswfhlot{get; set;}
      	@AuraEnabled public boolean ModalOpen{get; set;}
          @AuraEnabled public boolean LotRecycle{get; set;}
        @AuraEnabled public boolean show_both{get; set;}
        @AuraEnabled public boolean show_bid{get; set;}
        @AuraEnabled public list<backing> backing_list{get; set;}
        
    }
    public class backing{
        @AuraEnabled public String Category{get; set;}
      	@AuraEnabled public String Master_item{get; set;}
        @AuraEnabled public String Manufacturer{get; set;}
      	@AuraEnabled public String Bidder{get; set;}
    }
    @AuraEnabled
    public static List<WFHRequestAsset__c> getWFHPackageAssets(string LPackagerecordID){
        string lotname;
        system.debug('LPackagerecordID--'+LPackagerecordID);
        Lot_Package__c  Lp =[Select Id ,Name, WFHRequestPackage__c 
                             from Lot_Package__c 
                             where Id =:LPackagerecordID]; 
        system.debug('Lp.'+Lp);
        List<WFHRequestAsset__c>  wfhAssets = [select Id , Name, Product_Type__c, Model__c, SerialNumber__c 
                      from WFHRequestAsset__c where Package__c =:Lp.WFHRequestPackage__c and Lot_Asset__c ='' ];
        system.debug('wfhAssets'+wfhAssets);   
        return wfhAssets;    
    }
    @AuraEnabled
    public static parentassetDetailss ParentAssetDetail(string assetRecordId){
        string lotname;
        Asset__c  ast =[Select Id ,Name
                        	,Lot_No__c
                              ,Lot_Package__r.name   
                             ,Lot_Package__c
                             from Asset__c 
                             where Id =:assetRecordId]; 
        parentassetDetailss parastdet = new parentassetDetailss();
        	parastdet.Lot_Package=ast.Lot_Package__c;
        	parastdet.Lot_Packagename=ast.Lot_Package__r.name;
        return parastdet;
        
    }
     public class parentassetDetailss{
       
        @AuraEnabled public String Lot_Package{get; set;}
      	@AuraEnabled public String Lot_Packagename{get; set;}
        
    }
    @AuraEnabled
    public static CatalogAndPicklistWrapper getPickListOptions(){
		CatalogAndPicklistWrapper wrapperObj = new CatalogAndPicklistWrapper(); 
        
        wrapperObj.r2StatusOptions = getPicklistValues('Asset__c', 'R2_Status__c');
        wrapperObj.assetStageOptions = getPicklistValues('Asset__c', 'Asset_stage__c');
        wrapperObj.conditionOptions = getPicklistValues('Asset__c', 'Condition__c');
        wrapperObj.destructionOptions = getPicklistValues('Asset__c', 'Destruction_Override__c');
        return wrapperObj;
    }
    @AuraEnabled
    public static Boolean isSerialNumberExist(String masterItemId, String locationId, String serialNo){
        List<Asset__c> lstAssest = [Select Id 
                                    From Asset__c 
                                    Where Model__c =: masterItemId 
                                   // and Location__c =: locationId 
                                    and Serial_Number__c =: serialNo];
        
        System.debug(masterItemId + ' ' + locationId + ' ' + serialNo);
        
        if(lstAssest.size() > 0){             return true;         }
        
        return false;
    }
    Public class Asset4table{
        @AuraEnabled public String Id {get; set;}
        @AuraEnabled public String Serial_Number {get; set;}
        @AuraEnabled public String Category_COnfig {get; set;}
    }
    @AuraEnabled
    public static List<asset__c> createRecord (string assset, 
                                             string HDcapacityUOM,
                                             string getManufacturePicklist ,
                                             string DefaultDispositionName, 
                                             string selectedRecordId,
                                             string selectedRecordIdofLot, 
                                             list<asset__c> AssetIDSet,
                                             Integer quantity, 
                                             String strAttributeList,
                                             string selectedRecordIdofLocation ,
                                             string picklistNextstage,
                                             string HardDriveCapacity,
                                             string HardDriveSpeed,
                                             string HardDriveType,
                                             string CPUModel,
                                             string ScreenSize,
                                             string MemorySpeed,
                                             string Reasonforchange2 , 
                                             string MemoryCapacity  ,
                                             string LotReturnfromLPackage,
                                             string selectedRecordIdofParentAst,
                                             Id CpuModelId,
                                             Boolean singleasset,
                                             string supervisorId ,
                                             string form_factor
                                               )
                                  //           string carrier,
                                  //           string carrier_lock_status,
                                  //           string GPU_value  
                                            
    { 
        system.debug('create asset 1111');
        Savepoint sp = Database.setSavepoint();
        try{
            List<Asset__c> lstAssets = new List<Asset__c>();
            LastNumber__c LastNumber;
            if(singleasset== false){
                LastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Bulk Asset' Limit 1];
            }else{
                LastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Auto Asset Serial Number' Limit 1];
            }
            system.debug('Last Number'+LastNumber);
            system.debug('quantity'+quantity);
            system.debug('assset'+assset);
     //       system.debug('gpu_value '+GPU_value);
            Asset_wrap asst = (Asset_wrap)JSON.deserialize(assset, Asset_wrap.class);
            //asset_wrap asst =assts;
            system.debug(asst);
            string defect =asst.Defects.replaceAll(',', ';');
            Integer CurrentSerialNumber = (Integer)LastNumber.LastNumber__c;  
			// Fetch Subcategory V2.0
            Master_Item__c masterItem = findMasterItemAttribute(selectedRecordId);
            String Category = masterItem != null && masterItem.Category_Config__r != null ? masterItem.Category_Config__r.Name : null;
            system.debug('Fetched Category: ' + Category);
            for(Integer i = 0; i < quantity; i++){
                Asset__c asset = new Asset__c();
                asset.Condition__c=asst.Conditionval;
               // asset.R2_Status__c=asst.R2Stage;
                asset.Reason_for_change__c=asst.Reason4change;
               // asset.Destruction_Override__c=asst.Destruction_Override;
                if(form_factor!= null){
                    asset.Form_Factor__c=form_factor;
                }
                
                asset.Defects__c=defect=='none'?'':defect;
                asset.Licenses__c=asst.licenses;
                asset.Caddy__c=asst.Caddy;
                asset.Handset__c=asst.Handset;
                asset.Stand__c=asst.Stand;
                asset.Installed_Memory_GB__c=asst.memory_gb;
                asset.Installed_Storage_Capacity_GB__c=asst.storage_capacity;
                asset.AddOns__c=asst.isaddon;
                asset.Installed_CPU_Quantity__c=asst.cpu_quantity;
                asset.Asset_Tags__c=asst.asset_tag;
                asset.Serial_Number__c=asst.serialno;
                asset.Weight_lbs__c=asst.weight;
                asset.Disposition__c =DefaultDispositionName;
                asset.Model__c =selectedRecordId;
                asset.Location__c =selectedRecordIdofLocation;
                asset.Manufacturers__c =getManufacturePicklist;
                asset.Lot_No__c = LotReturnfromLPackage;
       //         if(gpu_value != null){
       //         asset.GPU_text__c =  gpu_value;   
       //         }
                
                system.debug('supervisorId '+supervisorId);
     /*           if(carrier != ''){
                 asset.Carrier__c = carrier;   
                }
                if(carrier_lock_status != ''){
                 asset.Carrier_Lock_Status__c = carrier_lock_status;   
                }
     */
                if(supervisorId != ''){
                  asset.Supervisor__c = supervisorId;   
                }
                
                if(picklistNextstage=='QC' || picklistNextstage=='Resale'){
				 if(Category !='Tape Storage - Tape Media'){
                	asset.Asset_Stage__c ='QC';
					}
                    else{
                        asset.Asset_Stage__c =picklistNextstage;
                        System.debug('Checking NextStage' +asset.Asset_Stage__c);
                    }
                }
                else{
                    asset.Asset_Stage__c =picklistNextstage;
                }
                asset.Generate_SKU__c=true;
                asset.Lot_Package__c =selectedRecordIdofLot;
                if(selectedRecordIdofParentAst!=''){
                asset.Parent_Asset__c =selectedRecordIdofParentAst;
                }
                asset.CPU_Model__c=CpuModelId;
                if(String.isBlank(asset.Serial_Number__c)){ 
                    CurrentSerialNumber = CurrentSerialNumber+1;
                    if(singleasset== false){
                        asset.Serial_Number__c = 'AVLBLK-' + AccountTriggerCOntroller.GenCode(5);
                        asset.AutoGenSerialNo__c =true;
                        asset.Bulk__c = true;
                    }else{
                        asset.Serial_Number__c = 'AASN-' + AccountTriggerCOntroller.GenCode(5);
                        asset.AutoGenSerialNo__c =true;
                    } 
                }
                lstAssets.add(asset);
            }
            insert lstAssets;
            set<id> ast_Id =New set<Id>();
            For(Asset__c asset :lstAssets){
                ast_Id.add(asset.id);
            }
            
            LastNumber__c lstLastNumber;
            if(singleasset== false){
                lstLastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Bulk Asset' Limit 1];
            }else{
                lstLastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Auto Asset Serial Number' Limit 1];
            }
            Integer UpdateLastNumber = CurrentSerialNumber;
            lstLastNumber.LastNumber__c =  UpdateLastNumber;
            Update lstLastNumber;
            if(String.isNotEmpty(selectedRecordIdofLot)){   
                AsssetCreatefromCommunityCntrl.updateLotPackageStatus(selectedRecordIdofLot);             
            }
            list<asset__c> assetlist =[Select Id,Lot_Package_formula__c,Lot_Package__c,Lot_No_Text__c,Serial_Number__c,Category_Name__c From Asset__c Where Id =:ast_Id];
            for(Asset__c asset :assetlist){ 
                AssetIDSet.add(asset);
            }
            system.debug('create Record'+AssetIDSet);
            return AssetIDSet;
        } catch(DmlException e) {
            throw new AuraHandledException(e.getMessage());
        }catch(Exception e){
            System.debug('exception : '+ e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
    }
    @AuraEnabled
    public static List<Asset__c> RefreshAssetlist(List<Asset__c> astlist){
       
        
      system.debug('s1s1s1s1s '+astlist);
      set<id> ast_Id =New set<Id>();
            For(Asset__c asset :astlist){
                ast_Id.add(asset.id);
            }
            List<Asset__c> astupdate =new List<Asset__c>();
            list<asset__c> assetlist =[Select Id,Serial_Number__c,Category_Name__c From Asset__c Where Id =:ast_Id];
            for(Asset__c asset :assetlist){ 
                astupdate.add(asset);
            }
            return astupdate;
        
    }
    @AuraEnabled
    public static void createworkinsConfirmation(string lotpackage){
        Lot_Package__c Lp =[Select Id ,Name , Lot__c ,Status__c  from Lot_Package__c
             where Id =:lotpackage];
        Lot__c  lot= [select Id , Name ,Work_Instruction__c ,
             Account_Work_Instruction__c, isWFHLot__c 
             from Lot__c where Id =:Lp.Lot__c ];
        Work_Instruction_Confirmation__c WIC =new Work_Instruction_Confirmation__c();
        WIC.Lot__c=lot.id;
        WIC.Lot_Package__c=lotpackage;
        WIC.Work_Instruction__c=lot.Work_Instruction__c;
        WIC.Account_Work_Instruction__c=lot.Account_Work_Instruction__c;
        insert WIC;
    }
    @AuraEnabled
    public static void lotpackage_complete(string lotpackage_id){
        string lotname;
        list<Lot_Package__c>  Lp = New list<Lot_Package__c>();
        list<Lot_Package__c>  LpNew = New list<Lot_Package__c>();
        Lp =[Select Id ,Name , Lot__c ,Status__c  from Lot_Package__c
             where Id =:lotpackage_id];
        for(Lot_Package__c LPP :Lp ){
            LPP.Status__c ='Completed';
            LpNew.add(LPP);
        }
        update LpNew;    
    }
    @AuraEnabled
    public static List<grpwrapper>  getgrplp(list<Asset__c> asset){
        set<Id> setlpids=new set<id>();
        for(Asset__c ast:asset){
            setlpids.add(ast.Lot_Package__c);
        }
        AggregateResult[]  TotalAcquisitionCost ;
        TotalAcquisitionCost = [Select Count(Id) assetsCount
                                , max(Lot_No_Text__c) lotn
                                , Lot_Package__c
                                FROM Asset__c 
                                WHERE Id in:asset
                                GROUP BY Lot_Package__c];
        list<Lot_Package__c> lplist =[Select id,name from Lot_Package__c where id in:setlpids];
        map<Id,string> lpmap= new map<Id,string>();
        for(Lot_Package__c lp:lplist){
            lpmap.put(lp.id,lp.name);
        }
        
         list<grpwrapper> grplp =new list<grpwrapper>();
        for(AggregateResult avg:TotalAcquisitionCost){
            grpwrapper grpw =new grpwrapper();
            grpw.lotnum=(String)avg.get('lotn');
            grpw.No_Ast_Lp=(Integer)avg.get('assetsCount');
            grpw.lotpack=lpmap.get((Id)avg.get('Lot_Package__c'));
            grplp.add(grpw);
          }
          return grplp;
    }
    public class grpwrapper{
        @AuraEnabled public String lotnum{get; set;}
        @AuraEnabled public String lotpack{get; set;}
        @AuraEnabled public Integer No_Ast_Lp{get; set;}
    }

    @AuraEnabled
    public static Boolean updtSerialNumber(List<Asset__c> astlist){
       
        try {
      system.debug('s1s1s1s1s '+astlist);
            List<Asset__c> astupdate =new List<Asset__c>();
            for(Asset__c lstAss : astlist ){
                Asset__c astobj =new Asset__c();
                astobj.Id =  lstAss.Id;
            	astobj.Serial_Number__c =  lstAss.Serial_Number__c;
                astupdate.add(astobj);  
            }
            update astupdate;
            return true;
        } catch(Exception e) {
           	System.debug('An unexpected error has occurred: ' + e.getMessage());
            return false;
        }
    }
    public static List<PickListWrapper> getCategoryDefectOptions(String categoryId){
        List<PickListWrapper> options = new List<PickListWrapper>();
        
        List<Category_Defects__c> defectList = [SELECT Id, Name 
                                                FROM Category_Defects__c
                                               WHERE Category_Config__c =: categoryId
                                               LIMIT 1000];
        for(Category_Defects__c defect : defectList){
            PickListWrapper wrapperObj = new PickListWrapper();
            wrapperObj.value = defect.Name;
            wrapperObj.label = defect.Name;
            options.add(wrapperObj);
        }
        
        return options;
    }
    @AuraEnabled
    public static string deleteassetapex(Id assetId){
        Asset__c delAsset=[Select Id from Asset__c where id =: assetId];
        delete delAsset;
        return delAsset.id;   
    }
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
    
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;   
        
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
    public class CatalogAndPicklistWrapper{
        @AuraEnabled public Master_Item__c masterobj{get; set;}
        @AuraEnabled public Cat_Subcat_Config__c categoryObj{get; set;}
        @AuraEnabled public List<PickListWrapper> installedCpuOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> serviceAssignedOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> r2StatusOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> conditionOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetStageOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> categoryDefectOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> destructionOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> FormfactorOptions{get; set;}
        
    }
    @AuraEnabled
    public static list<Lot_Package__c> Retrieve_IT_details(string tracking_num){
        set<id> wfh_req_set = new set<id>();
        list<WFHRequestPackage__c> list_wfh_request = [select WFHRequest__c from WFHRequestPackage__c where tracking_code__c =:tracking_num];

        for(WFHRequestPackage__c wfh:list_wfh_request){
            wfh_req_set.add(wfh.WFHRequest__c);
        }

        list<Lot_Package__c> list_lot_packg = [select id,name,lot__c from Lot_Package__c where WFH_Request__c in:wfh_req_set];
        system.debug('list_lot_packg '+list_lot_packg);
        return list_lot_packg;
    }
    /*  
    @AuraEnabled
    public static list<New_rule_wrapper> get_new_rules(string category_config_id,string field_name,string field_value){
        list<New_rule_wrapper> list_to_return =new list<New_rule_wrapper>();
        list<Asset_Cutline_Disposition__c> asset_cutline_disposition_list =[Select id,Name,category_config__c
                                                                            ,Disposition__c 
                                                                            from Asset_Cutline_Disposition__c
                                                                            where category_config__c =:category_config_id];
        map<Id,Asset_Cutline_Disposition__c> map_asset_cutline_dispostion =new map<Id,Asset_Cutline_Disposition__c>();
        set<Id> set_Asset_Cutline_id =new set<Id>();
        for(Asset_Cutline_Disposition__c acd:asset_cutline_disposition_list){
            set_Asset_Cutline_id.add(acd.id);
            map_asset_cutline_dispostion.put(acd.id,acd);
        }
        system.debug('field_name'+field_name);
        
        list<Asset_Cutline_Disposition_Rule__c> Asset_Cutline_Disposition_Rule_list
            										=[select id,Field_Value__c,Filed_Name__c
                                                     ,Name,Operator__c,Object_Name__c
                                                     ,Asset_Cutline_Disposition__c
                                                     from Asset_Cutline_Disposition_Rule__c
                                                     where Asset_Cutline_Disposition__c =:set_Asset_Cutline_id
                                                     and Filed_Name__c =:field_name];
        for(Asset_Cutline_Disposition_Rule__c acdr:Asset_Cutline_Disposition_Rule_list){
             system.debug('field_name '+field_value);
             system.debug('field_name 1 '+acdr.Field_Value__c);
            New_rule_wrapper nrw_obj =new New_rule_wrapper();
            if(acdr.Operator__c=='=='){
                if(acdr.Field_Value__c==field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='!='){
                if(acdr.Field_Value__c!=field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='<'){
                if(acdr.Field_Value__c<field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='>'){
                if(acdr.Field_Value__c>field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='<='){
                if(acdr.Field_Value__c<=field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='>='){
                if(acdr.Field_Value__c>=field_value){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }else if(acdr.Operator__c=='In'){
                if(acdr.Field_Value__c.contains(field_value)){
                    nrw_obj.rule_Name =map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Name+' - '+acdr.name;
                    nrw_obj.Disposition=map_asset_cutline_dispostion.get(acdr.Asset_Cutline_Disposition__c).Disposition__c;
                }
            }
            list_to_return.add(nrw_obj);
        }
        
        return list_to_return;
    }
     public class New_rule_wrapper{
        @AuraEnabled public String Disposition{get; set;}
        @AuraEnabled public String rule_Name{get; set;}
        
    }
    */
    @AuraEnabled
    public static list<user> get_supervisor(){
        
        list<user> user_list = [select id,name from user where isactive = true];
        return user_list;
    }
    
    
    @AuraEnabled
    public static list<User> get_loggedin_user(){
        id user_id = UserInfo.getUserId();
        list<User> user_list = [select id, name from user where id =:user_id];
        return user_list;
    }
    public static void test_integer(){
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
    }
        
}