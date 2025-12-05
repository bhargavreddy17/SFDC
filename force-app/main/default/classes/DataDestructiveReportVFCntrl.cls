public class DataDestructiveReportVFCntrl {
    public Lot__c lot { get; set; }
    public List<Asset_Data_Destruction__c> listdc { get; set; }
    public List<Third_Party_COD__c> listtpc { get; set; }
    public List<Asset__c> lstAsseszzt { get; set; }
    public Decimal hddCount { get; set; }
    public Decimal tapeCount { get; set; }
    public Account AccObj { get; set; }
    public Account_wrapper Account_wrapper_obj { get; set; }
    public Set<Asset_Data_Destruction__c> asset_destruction_set { get; set; }
    
    public List<DataDestructionWrapper> WrapperList { get; set; }
    public List<DataDestructionWrapper> WrapperList1 { get; set; }
    public List<DataDestructionWrapper> WrapperList2 { get; set; }
    public List<DataDestructionWrapper> WrapperList3 { get; set; }
    public List<DataDestructionWrapper> WrapperList4 { get; set; }
    public List<DataDestructionWrapper> WrapperList5 { get; set; }
    
    // Default values constants
    private static final String DEFAULT_ERASURE_METHOD = 'NIST 800-88 Clear';
    private static final String DEFAULT_ERASURE_STATUS = 'Success';
    
    public DataDestructiveReportVFCntrl(ApexPages.StandardController stdController) {
        WrapperList = new List<DataDestructionWrapper>();
        WrapperList1 = new List<DataDestructionWrapper>();
        WrapperList2 = new List<DataDestructionWrapper>();
        WrapperList3 = new List<DataDestructionWrapper>();
        WrapperList4 = new List<DataDestructionWrapper>();
        WrapperList5 = new List<DataDestructionWrapper>();
        asset_destruction_set = new Set<Asset_Data_Destruction__c>();
        listdc = new List<Asset_Data_Destruction__c>();
        listtpc = new List<Third_Party_COD__c>();
        lstAsseszzt = new List<Asset__c>();
        hddCount = 0;
        tapeCount = 0;
        
        Id lotId = stdController.getId();
        
        // Query current lot WITH Parent_Lot__c field
        lot = [Select Id, 
               Name, 
               Charges__c, 
               LotsName__c,//Modified by Pradeep Barla for 1084
               Lot_Status__c, 
               Quantity__c,
               Account__c,
               Pickup_Date__c,
               Pickup_Full_Address__c,
               Sales_Rep__r.Name,
               Tape_Storage_Tape_Media_Count__c,
               Account_Name__c,
               Internal_Brand__c,
               Processing_Center__c,
               Parent_Lot__c,
               (select id , name from Assets__r)
               from lot__c
               WHERE Id = :lotId];
        
        // Determine which lot's data to use for the report
        Id effectiveLotId;
        List<Asset__c> effectiveAssets;
        
        if (lot.Parent_Lot__c != null && !lot.LotsName__c.endsWith('CM')) {//Modified by Pradeep Barla for 1084
            // This is a resettled lot - use parent lot's data
            effectiveLotId = lot.Parent_Lot__c;
            
            // Query parent lot's assets
            Lot__c parentLot = [Select Id, 
                               Name,
                               (select id, name from Assets__r)
                               from Lot__c
                               WHERE Id = :effectiveLotId
                               LIMIT 1];
            effectiveAssets = parentLot.Assets__r;
        } else {
            // This is an original lot - use its own data
            effectiveLotId = lotId;
            effectiveAssets = lot.Assets__r;
        }
        
        AccObj = [SELECT Id, Internal_Brand__c, Hard_Drive_Parent_Asset_Required__c 
                  FROM Account 
                  WHERE Id = :lot.Account__c];
        Account_wrapper_obj = new Account_wrapper();
        Account_wrapper_obj.check_for_parent_asset = AccObj.Hard_Drive_Parent_Asset_Required__c;
        
        String FileName = 'Data Destruction Certificate - ' + lot.Account_Name__c + ' - ' + lot.Name + '.pdf';
        ApexPages.currentPage().getHeaders().put('content-disposition', 'inline; filename=' + FileName);
        
        // Query Asset_Data_Destruction__c using effective lot's assets
        List<String> assetsId = new List<String>();
        for (Asset__c asset : effectiveAssets) {
            assetsId.add(asset.Id);
        }
        lstAsseszzt = effectiveAssets;
        
        if (!assetsId.isEmpty()) {
            listdc = [SELECT Id, Name, HDDSerialNo__c, Destruction__c, Erasure_Method__c, Erasure_Date__c, 
                      Erasure_Status__c, Erasuree_Date__c, Tested_By__r.Name, Asset__r.Serial_Number__c, 
                      Asset__r.Category_Config__r.Category__c, Asset__r.Category_Config__r.Name, 
                      Asset__r.Parent_Asset__r.Serial_Number__c, CreatedDate
                      FROM Asset_Data_Destruction__c 
                      WHERE Asset__c IN :assetsId 
                      ORDER BY CreatedDate ASC];
        }
        
        // Query Third_Party_COD__c using effective lot ID
        listtpc = [select id ,Lot_No__c, Name,Erasure_Method__c,Erasure_Status__c,
                   Destruction_Date__c,HDD_Count__c,Tape_Media_Count__c, CreatedDate
                   from Third_Party_COD__c
                   WHERE Lot_No__c = :effectiveLotId 
                   ORDER BY Name ASC];
        
        // Process Asset_Data_Destruction__c
        Map<String, Asset_Data_Destruction__c> data_destruction_map = new Map<String, Asset_Data_Destruction__c>();
        Map<Id, Asset__c> mapofasset = new Map<Id, Asset__c>();
        if (!assetsId.isEmpty()) {
            mapofasset = new Map<Id, Asset__c>([
                SELECT Id, Parent_Asset__r.Serial_Number__c, Serial_Number__c 
                FROM Asset__c 
                WHERE Id IN :assetsId
            ]);
        }
        
        for (Asset_Data_Destruction__c ad : listdc) {
            data_destruction_map.put(ad.HDDSerialNo__c, ad);
        }
        
        for (Asset_Data_Destruction__c ad : data_destruction_map.values()) {
            if (ad.Asset__r.Category_Config__r.Name == 'Component - Hard Drive' && ad.Asset__r.Parent_Asset__c != null) {
                asset_destruction_set.add(ad);
            } else if (ad.Asset__r.Category_Config__r.Name == 'PC - Laptop' || ad.Asset__r.Category_Config__r.Name == 'PC - Desktop') {
                ad.Asset__r.Serial_Number__c = mapofasset.get(ad.Asset__c).Serial_Number__c;
                asset_destruction_set.add(ad);
            } else {
                asset_destruction_set.add(ad);
            }
        }
        
        // Combine records into wrappers
        List<DataDestructionWrapper> allWrappers = new List<DataDestructionWrapper>();
        for (Asset_Data_Destruction__c ad : asset_destruction_set) {
            allWrappers.add(new DataDestructionWrapper(ad));
        }
        for (Third_Party_COD__c cod : listtpc) {
            allWrappers.add(new DataDestructionWrapper(cod));
        }
        
        // Sort by HDD SerialNo
        allWrappers.sort();
        
        // Paginate
        Integer row_counter = 0;
        for (DataDestructionWrapper wrap : allWrappers) {
            row_counter++;
            if (row_counter <= 1000) {
                WrapperList.add(wrap);
            } else if (row_counter <= 2000) {
                WrapperList1.add(wrap);
            } else if (row_counter <= 3000) {
                WrapperList2.add(wrap);
            } else if (row_counter <= 4000) {
                WrapperList3.add(wrap);
            } else if (row_counter <= 5000) {
                WrapperList4.add(wrap);
            } else if (row_counter <= 6000) {
                WrapperList5.add(wrap);
            }
        }
        
        // Calculate counts using effective lot ID
        hddCount = data_destruction_map.size() + listtpc.size();
        List<AggregateResult> DataDestrctionMemory = [SELECT COUNT(Id) countasset 
                                                      FROM Asset__c 
                                                      WHERE Lot_No__c = :effectiveLotId 
                                                      AND Category_Name__c = 'Tape Storage - Tape Media' 
                                                      GROUP BY Lot_No__c];
        tapeCount = DataDestrctionMemory.size() > 0 ? (Decimal)DataDestrctionMemory[0].get('countasset') : 0;
        /* if (listtpc.size() > 0 && listtpc[0].Tape_Media_Count__c != null) {
				tapeCount += listtpc[0].Tape_Media_Count__c;
		} */
    }
    
    // Unified wrapper class
    public class DataDestructionWrapper implements Comparable {
        public String hddSerialNo { get; set; }
        public Date destructionDate { get; set; }
        public String technicalUsername { get; set; }
        public String erasureMethod { get; set; }
        public String erasureStatus { get; set; }
        public String parentAssetSerial { get; set; }
        public Boolean checked { get; set; }
        
        // Constructor for Asset_Data_Destruction__c
        public DataDestructionWrapper(Asset_Data_Destruction__c ad) {
            this.hddSerialNo = ad.HDDSerialNo__c;
            
            // Apply default for Date - use Erasuree_Date__c if available, otherwise CreatedDate
            if (ad.Erasuree_Date__c != null) {
                this.destructionDate = ad.Erasuree_Date__c.date();
            } else if(ad.CreatedDate != null) {
                this.destructionDate = ad.CreatedDate.date();
            }
            
            this.technicalUsername = ad.Tested_By__r.Name;
            
            // Apply default for Erasure Method
            this.erasureMethod = String.isNotBlank(ad.Erasure_Method__c) ? ad.Erasure_Method__c : DEFAULT_ERASURE_METHOD;
            
            // Apply default for Erasure Status
            this.erasureStatus = String.isNotBlank(ad.Erasure_Status__c) ? ad.Erasure_Status__c : DEFAULT_ERASURE_STATUS;
            
            this.parentAssetSerial = ad.Asset__r.Parent_Asset__r.Serial_Number__c;
            this.checked = false;
        }
        
        // Constructor for Third_Party_COD__c
        public DataDestructionWrapper(Third_Party_COD__c cod) {
            this.hddSerialNo = cod.Name;
            
            // Apply default for Date - use Destruction_Date__c if available, otherwise CreatedDate
            if (cod.Destruction_Date__c != null) {
                this.destructionDate = cod.Destruction_Date__c;
            } else if (cod.CreatedDate != null) {
                this.destructionDate = cod.CreatedDate.date();
            }
            
            this.technicalUsername = Label.ThirdPartyCODTechnician;
            
            // Apply default for Erasure Method
            this.erasureMethod = String.isNotBlank(cod.Erasure_Method__c) ? cod.Erasure_Method__c : DEFAULT_ERASURE_METHOD;
            
            // Apply default for Erasure Status
            this.erasureStatus = String.isNotBlank(cod.Erasure_Status__c) ? cod.Erasure_Status__c : DEFAULT_ERASURE_STATUS;
            
            this.parentAssetSerial = null;
            this.checked = false;
        }
        
        // Sort by HDD SerialNo
        public Integer compareTo(Object compareTo) {
            DataDestructionWrapper other = (DataDestructionWrapper)compareTo;
            if (this.hddSerialNo == null && other.hddSerialNo == null) return 0;
            if (this.hddSerialNo == null) return 1;
            if (other.hddSerialNo == null) return -1;
            return this.hddSerialNo.compareTo(other.hddSerialNo);
        }
    }
    
    // Account wrapper
    public class Account_wrapper {
        public Boolean check_for_parent_asset { get; set; }
    }
}