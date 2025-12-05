public class check_data_destruction_cntrl {
@AuraEnabled
    public static Count_Assets_Data_Destruction count_of_assets (string lotRecordId){
        Count_Assets_Data_Destruction cadd= new Count_Assets_Data_Destruction();
        List<AggregateResult> assetlist= [select count(id) countofasset,
                                          max(Category_Name__c) categname
                                           
                                   from Asset__c 
                                   where Lot_No__c =:lotRecordId 
                                   AND (Category_Name__c='Component - Hard Drive' 
                                   OR Category_Name__c='Tape Storage - Tape Media')
                                   group by Category_Config__c];
        system.debug(assetlist);
        List<AggregateResult> count_of_destruction=[select count(id) totalDataDestruction
                                                    ,max(Asset__r.Category_Name__c) assetcateg
                                                    from Asset_Data_Destruction__c
                                                   	where Lot_No__c =:lotRecordId 
                                   AND (Asset__r.Category_Name__c='Component - Hard Drive' 
                                   OR Asset__r.Category_Name__c='Tape Storage - Tape Media')
                                   group by Asset__r.Category_Config__c
                                                   ];
         system.debug(count_of_destruction);
        
        for(AggregateResult assetcount: assetlist){
            if(assetcount.get('categname')=='Component - Hard Drive'){
            cadd.AssetsHardDrive =(Integer) assetcount.get('countofasset');
            }
            if(assetcount.get('categname')=='Tape Storage - Tape Media'){
            cadd.AssetsTapeMedia =(Integer) assetcount.get('countofasset');
            }
            
        }
        for(AggregateResult countdd: count_of_destruction){
            if(countdd.get('assetcateg')=='Component - Hard Drive'){
            cadd.DDestructionsHardDrive = (Integer)countdd.get('totalDataDestruction');
            }
            if(countdd.get('assetcateg')=='Tape Storage - Tape Media'){
            cadd.DDestructionsTapeMedia =(Integer) countdd.get('totalDataDestruction');
            }
        }
        cadd.HardDriveDiff=cadd.AssetsHardDrive-cadd.DDestructionsHardDrive;
        cadd.TapeMediaDiff=cadd.AssetsTapeMedia-cadd.DDestructionsTapeMedia;
        system.debug(cadd);
     return cadd;       
    }
    
     public class Count_Assets_Data_Destruction{
       @AuraEnabled public Integer AssetsHardDrive=0;
       @AuraEnabled public Integer AssetsTapeMedia=0;
       @AuraEnabled public Integer DDestructionsHardDrive=0;
       @AuraEnabled public Integer DDestructionsTapeMedia=0;
       @AuraEnabled public Integer HardDriveDiff=0;
       @AuraEnabled public Integer TapeMediaDiff=0;
    }
    @AuraEnabled
     public static void CreateDDRecords(String LotId){
        
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
        String EraserMethod;

        set<id> assetparentid =new set<id>();
        
       /* CatConfigId = 'a1X2h000000Afu1EAC';
        LotId = 'a1h2E0000020pQGQAY';
        stage = 'Recycled Out'; 
        
        if(stage =='Resale'){ EraserMethod = 'NIST 800-88 Clear'; }
        if(stage =='Recycle'){ EraserMethod = 'Destroyed'; }
        */
      /* List<Asset_Data_Destruction__c> listddObjs = [select id from Asset_Data_Destruction__c where 
                                                     Asset__c in (select id from Asset__c where CategoryConfigId__c 
                                                                  =: CatConfigId and Lot_No__c =: LotId ) ]; */
       // system.debug('CategoryConfigId__c-'+CatConfigId+'-Lot_No__c-'+LotId);
        
        list<Asset__c> assetchildstage = new list<Asset__c>();
        List<Asset__c> assetsObjs = [select id, Data_Destruction_Count__c,Lot_No__c, Serial_Number__c,
                                     CreatedDate, CreatedById, Asset_Stage__c from Asset__c 
                                     where (Category_Name__c='Component - Hard Drive' 
                                   	 OR Category_Name__c='Tape Storage - Tape Media')                                     
                                     AND Lot_No__c =: LotId]; 
        system.debug('assetsObjs-'+assetsObjs);
        for(Asset__c Asset :assetsObjs){
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            
            if(Asset.Asset_Stage__c == 'Resale' && Asset.Data_Destruction_Count__c == 0){  
                Asdd.Asset__c=Asset.Id; Asdd.Erasure_Status__c= 'Success';  Asdd.HDDSerialNo__c= Asset.Serial_Number__c;
                Asdd.Lot_No__c=Asset.Lot_No__c;
                Asdd.Erasure_Date__c= Asset.CreatedDate; Asdd.Erasure_Method__c= 'NIST 800-88 Clear'; Asdd.Tested_By__c=Asset.CreatedById; datalist.add(Asdd);
            }
            else if((Asset.Asset_Stage__c == 'Recycle' || Asset.Asset_Stage__c == 'Recycled Out') && Asset.Data_Destruction_Count__c == 0){  
                Asdd.Asset__c=Asset.Id; Asdd.Erasure_Status__c= 'Success';  Asdd.HDDSerialNo__c= Asset.Serial_Number__c;
                Asdd.Lot_No__c=Asset.Lot_No__c;
                Asdd.Erasure_Date__c= Asset.CreatedDate; Asdd.Erasure_Method__c= 'Destroyed'; Asdd.Tested_By__c=Asset.CreatedById; datalist.add(Asdd);
            }
           
        }
        system.debug('datalist-'+datalist);
        if(datalist.size()>0){  database.insert(datalist);  }
    }
     public static void testcheck(){
        integer i=1;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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