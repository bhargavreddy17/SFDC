public class CreateDataDestruction {
    
    public static void CreateDDRecords(String LotId, String CatConfigId, String stage){
        
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
        String EraserMethod;

        set<id> assetparentid =new set<id>();
        
       /* CatConfigId = 'a1X2h000000Afu1EAC';
        LotId = 'a1h2E0000020pQGQAY';
        stage = 'Recycled Out'; */
        
        if(stage =='Resale'){ EraserMethod = 'NIST 800-88 Clear'; }
        if(stage =='Recycle'){ EraserMethod = 'Destroyed'; }
        
      /* List<Asset_Data_Destruction__c> listddObjs = [select id from Asset_Data_Destruction__c where 
                                                     Asset__c in (select id from Asset__c where CategoryConfigId__c 
                                                                  =: CatConfigId and Lot_No__c =: LotId ) ]; */
        system.debug('CategoryConfigId__c-'+CatConfigId+'-Lot_No__c-'+LotId);
        
        list<Asset__c> assetchildstage = new list<Asset__c>();
        List<Asset__c> assetsObjs = [select id, Data_Destruction_Count__c, Serial_Number__c,Lot_No__c,
                                     CreatedDate, CreatedById, Asset_Stage__c from Asset__c 
                                     where CategoryConfigId__c =: CatConfigId                                      
                                     AND Lot_No__c =: LotId]; 
        system.debug('assetsObjs-'+assetsObjs);
        for(Asset__c Asset :assetsObjs){
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            
            if(Asset.Asset_Stage__c == stage && Asset.Data_Destruction_Count__c == 0){  
                Asdd.Asset__c=Asset.Id; Asdd.Erasure_Status__c= 'Success';  Asdd.HDDSerialNo__c= Asset.Serial_Number__c;Asdd.Lot_No__c =Asset.Lot_No__c;
                Asdd.Erasure_Date__c= Asset.CreatedDate; Asdd.Erasure_Method__c= EraserMethod; Asdd.Tested_By__c=Asset.CreatedById; datalist.add(Asdd);
            }
           
        }
        system.debug('datalist-'+datalist);
        if(datalist.size()>0){  database.insert(datalist);  }
    }

}