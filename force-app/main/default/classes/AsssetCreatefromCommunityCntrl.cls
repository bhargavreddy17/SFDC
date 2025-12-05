public class AsssetCreatefromCommunityCntrl {
    
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    

    
    @AuraEnabled
    public static CatalogAndPicklistWrapper findsubCatconfig(string MIRecordId){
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
                                                           IsCPU_Model__c, Bulk_Add__c ,
                                                           Subcategory__c, IsHard_Drive_Speed__c, IsHard_Drive_Type__c, 
                                                           IsHard_Drive_Capacity__c, IsHard_Drive_Size__c, IsMemory_Speed__c,
                                                           IsMemory_Type__c,IsMemory_Capacity__c, IsSODIMM__c,IsScreen_Size__c,
                                                           Installed_Memory_GB__c, Installed_CPU_Model__c,
                                                           Installed_Storage_Capacity_GB__c, Service_Applied__c,
                                                           Service_Assigned__c, Caddy__c, IsLicenses__c, 
                                                           Handset__c, Stand__c, IsAddOns__c,Installed_CPU_Quantity__c
                                                           FROM Cat_Subcat_Config__c 
                                                           WHERE Id =: masterRecord.Category_Config__c                                                            
                                                           LIMIT 1];
            
            if(! CatSubConfigList.isEmpty()){
                wrapperObj.categoryObj = CatSubConfigList[0];
                wrapperObj.categoryDefectOptions = getCategoryDefectOptions(CatSubConfigList[0].Id);
            }
            wrapperObj.installedCpuOptions = getPicklistValues('Asset__c', 'Installed_CPU_Model__c');
            wrapperObj.serviceAssignedOptions = getPicklistValues('Asset__c', 'Service_Assigned__c');
            
            
           
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage());
        }
        
        return wrapperObj;
        
    }
    
    @AuraEnabled
    public static Lot__c findLotfromLotPackage(string LPackagerecordID){
        string lotname;
        Lot_Package__c  Lp =[Select Id ,Name , 
                             Lot__c    
                             
                             from Lot_Package__c 
                             where Id =:LPackagerecordID]; 
        //system.debug('Lp.'+Lp.Lot__c);
        Lot__c  lot= [select Id , Name ,Recycling__c,Work_Instruction__c ,
                      Account_Work_Instruction__c, isWFHLot__c 
                      from Lot__c where Id =:Lp.Lot__c ];
        
        //system.debug('lot');   
        return lot;
        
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
    public static void selectedRecordIdofLot(string selectedRecordIdofLot){
        string lotname;
        list<Lot_Package__c>  Lp = New list<Lot_Package__c>();
        list<Lot_Package__c>  LpNew = New list<Lot_Package__c>();
        Lp =[Select Id ,Name , Lot__c ,Status__c  from Lot_Package__c
             where Id =:selectedRecordIdofLot];
        for(Lot_Package__c LPP :Lp ){
            LPP.Status__c ='Completed';
            LpNew.add(LPP);
        }
        update LpNew;
        
        
        
    }
    
    @AuraEnabled
    public static void UpdWFHAsset(string AssetId, string wfhassetsId){
        string lotname;
        system.debug('AssetId--'+AssetId);
        system.debug('wfhassetsId--'+wfhassetsId);
        list<WFHRequestAsset__c>  LpNew = New list<WFHRequestAsset__c>();
        List<WFHRequestAsset__c> Lp =[Select Id ,Name , Lot_Asset__c  from WFHRequestAsset__c
             where Id =:wfhassetsId];
        for(WFHRequestAsset__c LPP :Lp ){
            LPP.Lot_Asset__c = AssetId;
            LPP.Id = wfhassetsId;
           LpNew.add(LPP);
        }
        update LpNew;    
        
        system.debug('LpNew-'+LpNew);
        
        
    }
    
    @AuraEnabled
    public static List<string> createRecord (Asset__c Assets , 
                                             string HDcapacityUOM,
                                             string getManufacturePicklist ,
                                             string DefaultDispositionName, 
                                             string selectedRecordId,
                                            // string getcategoryPicklist,
                                            // string getSubcategoryPicklist ,
                                             string selectedRecordIdofLot, 
                                             list<String> AssetIDSet,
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
                                            // string SODIMM,
                                             string Reasonforchange2 , 
                                             string MemoryCapacity  ,
                                             string LotReturnfromLPackage,
                                             string selectedRecordIdofParentAst,
                                             Id CpuModelId,
                                             Boolean singleasset
                                            )
    {
        
        
        
        Savepoint sp = Database.setSavepoint();
        try{
            List<Asset__c> lstAssets = new List<Asset__c>();
            //String LastNumberType = 'Bulk Asset';
            LastNumber__c LastNumber;
            if(singleasset== false){
                LastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Bulk Asset' Limit 1];
            }else{
                LastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Auto Asset Serial Number' Limit 1];
            }
            
            system.debug('Last Number'+LastNumber);
            Integer CurrentSerialNumber = (Integer)LastNumber.LastNumber__c;
                
            for(Integer i = 0; i < quantity; i++){
                Asset__c asset = new Asset__c();
                asset = Assets.clone();
                asset.Disposition__c =DefaultDispositionName;
                asset.Model__c =selectedRecordId;
                asset.Location__c =selectedRecordIdofLocation;
                //  asset.Condition__c =ddcondition;
                asset.Manufacturers__c =getManufacturePicklist;
               // asset.Category__c =getcategoryPicklist ;
               // asset.Sub_Category__c =getSubcategoryPicklist;
                asset.Lot_No__c = LotReturnfromLPackage; 
                asset.Asset_Stage__c =picklistNextstage;
                asset.Generate_SKU__c=true;
                //asset.Memory_Capacity__c =MemoryCapacity;
                //asset.Memory_Speed__c=MemorySpeed;
                //asset.Screen_Size__c =ScreenSize;
                //asset.SODIMM__c =SODIMM;
                //asset.Hard_Drive_Capacity__c=HardDriveCapacity;
                //asset.Hard_Drive_Speed__c=HardDriveSpeed;
                //asset.Hard_Drive_Type__c =HardDriveType;
                //asset.CPU_Model__c =CPUModel;
                
                //asset.Hard_Drive_Capacity_UOM__c =HDcapacityUOM;
                asset.Lot_Package__c =selectedRecordIdofLot;
                asset.Parent_Asset__c =selectedRecordIdofParentAst;
                asset.CPU_Model__c=CpuModelId;
                //asset.Id = null;
               /* if(String.isBlank(asset.Reason_for_change__c )){
                    //asset.Reason_for_change__c =Reasonforchange2;
                } */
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
			//	system.debug('getSubcategoryPicklist-->'+getSubcategoryPicklist);
            insert lstAssets;
            

        
            
            
            LastNumber__c lstLastNumber;
            if(singleasset== false){
                lstLastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Bulk Asset' Limit 1];
            }else{
                lstLastNumber = [Select LastNumber__c from LastNumber__c where Type__c ='Auto Asset Serial Number' Limit 1];
            }
            Integer UpdateLastNumber = CurrentSerialNumber;
            lstLastNumber.LastNumber__c =  UpdateLastNumber;
            Update lstLastNumber;
                
            
            if(String.isNotEmpty(selectedRecordIdofLot)){   AsssetCreatefromCommunityCntrl.updateLotPackageStatus(selectedRecordIdofLot);             }
            
            for(Asset__c asset : lstAssets){   AssetIDSet.add(asset.Id);
                //Integer SerialNoLen = asset.Serial_Number__c.length() ;
                //if(quantity>1 && SerialNoLen > 16){
                //  asset.Serial_Number__c = asset.Id;  
                //}
                
              
            }
            
            //Update lstAssets;
            
            //system.debug('AssetIDSet : '+lstAssets);
            return AssetIDSet;
        } catch(DmlException e) {
            //System.debug('exception : '+ e.getMessage());
            //get DML exception message
            throw new AuraHandledException(e.getMessage());
        }catch(Exception e){
            System.debug('exception : '+ e.getMessage());
            //get exception message
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
    }
    
    
    public static void updateLotPackageStatus(String lotPackageId){
        List<Lot_Package__c> lotPackageList = [SELECT Id, Status__c
                                              FROM Lot_Package__c
                                              WHERE Id =: lotPackageId
                                              AND Status__c = 'Pending'
                                              LIMIT 1];
        if(! lotPackageList.isEmpty()){   lotPackageList[0].Status__c = 'Audit';             update lotPackageList;
        }
    }
    
    public static String getRandomNumber(){
        
        
        //Integer randomNumber = Integer.valueof((Math.random() * 10000));
        //Integer randomNumber = Integer.valueof(Math.round((Math.random() * (900000) + 100000)));
        //System.debug('randomNumber is'+randomNumber);
        //
        String hashString = '1000' + String.valueOf(Datetime.now().formatGMT('yyyy-MM-dd HH:mm:ss.SSS'));
		Blob hash = Crypto.generateDigest('MD5', Blob.valueOf(hashString));
		String hexDigest = EncodingUtil.convertToHex(hash);
		//system.debug('##########' + hexDigest );
		//Integer randomNumber = Integer.valueof((DateTime.now() - DATETIMEVALUE( '1970-01-01 00:00:00' ))  * 86400) + Integer.valueof(Math.random() * 1000);
        //return String.valueOf(randomNumber);
        return String.valueOf(hexDigest);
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
    
    @AuraEnabled
    public static Boolean updtSerialNumber(String serialId, String serialno){
       
        try {
            //system.debug('serialId-'+serialId);
            //system.debug('serialno-'+serialno);
            List<Asset__c>  lstAssest = [Select Id, Serial_Number__c From Asset__c Where id =: serialId ];
            for(Asset__c lstAss : lstAssest ){
            	lstAss.Serial_Number__c =  serialno;  
            }
            update lstAssest;
            return true;
        } catch(Exception e) {
           	System.debug('An unexpected error has occurred: ' + e.getMessage());
            return false;
        }
    }
    
    
    
    @AuraEnabled 
    public static PicklistWrapper getDependentPicklist(String ObjectName, string parentField, string childField) {
        Map<String,List<String>> pickListMap = new Map<String,List<String>>();
        PicklistWrapper pw = new PicklistWrapper();
        pw.pickListMap = pickListMap;
        
        if (Schema.getGlobalDescribe().get(ObjectName) ==null || String.isBlank(parentField) || String.isBlank(ChildField)){
            return pw;
        }
        
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(ObjectName).newSObject().getSObjectType();
        Map<String, Schema.SObjectField> objFieldMap = objType.getDescribe().fields.getMap();
        
        if (!objFieldMap.containsKey(parentField) || !objFieldMap.containsKey(childField)){             return pw;             }
        
        List<PicklistEntryWrapper> depEntries = (List<PicklistEntryWrapper>)JSON.deserialize(JSON.serialize(objFieldMap.get(ChildField).getDescribe().getPicklistValues()), List<PicklistEntryWrapper>.class);
        List<String> controllingValues = new List<String>();
        
        for (Schema.PicklistEntry ple : objFieldMap.get(parentField).getDescribe().getPicklistValues()) {
            pickListMap.put(ple.getLabel(), new List<String>());
            controllingValues.add(ple.getLabel());
        }
        
        for (PicklistEntryWrapper plew : depEntries) {
            String validForBits = base64ToBits(plew.validFor);
            for (Integer i = 0; i < validForBits.length(); i++) {
                String bit = validForBits.mid(i, 1);
                if (bit == '1') {
                    pickListMap.get(controllingValues.get(i)).add(plew.label);
                }
            }
        }
        
        pw.pickListMap = pickListMap;
        pw.parentFieldLabel = objFieldMap.get(parentField).getDescribe().getLabel();
        pw.childFieldLabel = objFieldMap.get(childField).getDescribe().getLabel();
        return pw;
    }
    
    //Refer from here https://salesforce.stackexchange.com/questions/4462/get-lists-of-dependent-picklist-options-in-apex
    public static String decimalToBinary(Integer val) {
        String bits = '';
        while (val > 0) {
            Integer remainder = Math.mod(val, 2);
            val = Integer.valueOf(Math.floor(val / 2));
            bits = String.valueOf(remainder) + bits;
        }
        return bits;
    }
    
    public static String base64ToBits(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits1(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits2(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits3(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits4(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits5(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits6(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    public static String base64ToBits7(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    
    @AuraEnabled
    public static Master_Item__c findMasterItemAttribute(String MIRecordId){
        Master_Item__c MSrec;
        /* Removed CPU_Model__c */
     /*    MSrec=[Select Id , Name , Category__c , Sub_Category__c , Hard_Drive_Speed__c,Default_Disposition__c,
               Hard_Drive_Typee__c,CPU_Model__c,Screen_Size__c,Manufacturers__c,
               Memory_Capacity__c ,Hard_Drive_Capacity__c ,Hard_Drive_Size__c, 
               IsPermanent_MasterItemAttri__c, IsPermanent_Hard_Drive_Capacity_UOM__c ,
               IsPermanent_Hard_Drive_Speed__c , IsPermanent_Hard_Drive_type__c,IsPermanent_CPU_Model__c,
               IsPermanent_Screen_Size__c,IsPermanent_Memory_Speed__c,IsPermanent_SODIMM__c,
               IsPermanent_Memory_Capacity__c, Memory_Speed__c, Memory_Type__c, SODIMM__c,
               Data_Destruction__c
               from Master_Item__c where Id =:MIRecordId]; */
        MSrec=[Select Id , Name , Category_Config__r.Category__c , Category_Config__r.Subcategory__c , Hard_Drive_Speed__c,Default_Disposition__c,
               Hard_Drive_Typee__c,Screen_Size__c,Manufacturers__c,
               Memory_Capacity__c ,Hard_Drive_Capacity__c ,Hard_Drive_Size__c, 
               IsPermanent_MasterItemAttri__c, IsPermanent_Hard_Drive_Capacity_UOM__c ,
               IsPermanent_Hard_Drive_Speed__c , IsPermanent_Hard_Drive_type__c,IsPermanent_CPU_Model__c,
               IsPermanent_Screen_Size__c,IsPermanent_Memory_Speed__c,IsPermanent_SODIMM__c,
               IsPermanent_Memory_Capacity__c, Memory_Speed__c, Memory_Type__c, SODIMM__c,
               Data_Destruction__c
               from Master_Item__c where Id =:MIRecordId]; 
        return MSrec;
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
    
    @AuraEnabled //get Account Industry Picklist Values
    public static Map<String, String> getIndustry(){
        Map<String, String> options = new Map<String, String>();
        //get Account Industry Field Describe
        Schema.DescribeFieldResult fieldResult = Asset__c.Hard_Drive_Capacity_UOM__c.getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            //Put Picklist Value & Label in Map
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    
    @AuraEnabled
    public static List<wrapAsset> findAll(List<String> AssetIDSet) {
        //system.debug('######' +AssetIDSet);
        //system.debug('%%%'+AssetIDSet.size());
        list<wrapAsset> wrapAssetList= new list<wrapAsset>();
        for(Asset__c ac :[SELECT Id, AutoGenSerialNo__c, name,Category_Config__r.Subcategory__c,Category_Config__r.Category__c,Manufacturers__c,Serial_Number__c  FROM Asset__c 
                          where Id IN : AssetIDSet AND createddate = today order by Createddate DESC]){
                              wrapAssetList.add(new wrapAsset(ac));
                          }
        system.debug('wrapAssetList' + wrapAssetList);
        return wrapAssetList;
    }
    
    public class wrapAsset{
        @AuraEnabled
        public Asset__c asset {get; set;}
        @AuraEnabled
        public String edit {get; set;}
        @AuraEnabled
        public String deleteval {get; set;}
        
        public wrapAsset(){}
        public wrapAsset(Asset__c asset){
            this.asset=asset;
            this.edit=label.Asset_routing + asset.Id;
            this.deleteval=asset.Id;
            
        }
    }
	
    @AuraEnabled
    public static list<wrapAsset> deleteassetapex(Id assetId,List<String> AssetIDSet){
        Asset__c delAsset=[Select Id from Asset__c where id =: assetId];
        delete delAsset;
        return findAll(AssetIDSet);
        
        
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
    
    public class PicklistEntryWrapper{
        public String active;
        public String defaultValue;
        public String label;
        public String value;
        public String validFor;
    }
    
    public class CatalogAndPicklistWrapper{
        @AuraEnabled public Cat_Subcat_Config__c categoryObj{get; set;}
        @AuraEnabled public List<PickListWrapper> installedCpuOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> serviceAssignedOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> r2StatusOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> conditionOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> assetStageOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> categoryDefectOptions{get; set;}
        @AuraEnabled public List<PickListWrapper> destructionOptions{get; set;}
        
    }
}