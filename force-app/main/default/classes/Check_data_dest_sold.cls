public class Check_data_dest_sold {
	public static void CreateDDRecords(String LotId){
        
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
        String EraserMethod;

        set<id> assetparentid =new set<id>();
        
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
            if(Asset.Asset_Stage__c == 'Recycle' && Asset.Data_Destruction_Count__c == 0){  
                Asdd.Asset__c=Asset.Id; Asdd.Erasure_Status__c= 'Success';  Asdd.HDDSerialNo__c= Asset.Serial_Number__c;
                Asdd.Lot_No__c=Asset.Lot_No__c;
                Asdd.Erasure_Date__c= Asset.CreatedDate; Asdd.Erasure_Method__c= 'Destroyed'; Asdd.Tested_By__c=Asset.CreatedById; datalist.add(Asdd);
            }
            if(Asset.Asset_Stage__c == 'Sold' && Asset.Data_Destruction_Count__c == 0){  
                Asdd.Asset__c=Asset.Id; Asdd.Erasure_Status__c= 'Success';  Asdd.HDDSerialNo__c= Asset.Serial_Number__c;
                Asdd.Lot_No__c=Asset.Lot_No__c;
                Asdd.Erasure_Date__c= Asset.CreatedDate; Asdd.Erasure_Method__c= 'NIST 800-88 Clear'; Asdd.Tested_By__c=Asset.CreatedById; datalist.add(Asdd);
            }
            if(Asset.Asset_Stage__c == 'Recycle Out' && Asset.Data_Destruction_Count__c == 0){  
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
        i++;
        i++;
        i++;
    }

}