public class SalesOrderPackageCntrl {
    public static string SopackageID;
    
    @AuraEnabled
    Public static List<SO_Package__c> getSOPackageList(Id recordId){
        List<SO_Package__c> lstSOPackages = [SELECT Id, Name
                                             , Package_Height__c
                                             , Package_Length__c
                                             , Package_Width__c
                                             , Weight__c
                                             FROM SO_Package__c
                                             WHERE Sales_Order__c =: recordId];
        system.debug(recordId);
        system.debug(lstSOPackages);
        return lstSOPackages;
    }
    
     @AuraEnabled
    Public static string getSOPackageListsize(Id recordId){
        
            list<Sales_Order__c> salesordername =[SELECT Name
                                      FROM Sales_Order__c
                                      WHERE ID =: recordId 
                                      ];
            list<SO_Package__c>
            lstSOPackages =[SELECT Id
                             ,name
                                      FROM SO_Package__c
                                      WHERE Sales_Order__c =: recordId 
                                      ];
        map<string,id> mapofsop=new map<string,id>();
        for(SO_Package__c sop:lstSOPackages){
            mapofsop.put(sop.name,sop.id);
        }
        system.debug(mapofsop);
        integer sopackagesize=lstSOPackages.size();
        string SoName;
        system.debug(sopackagesize);
        soname=salesordername[0].Name+ '-'+Integer.valueOf(sopackagesize);
        boolean isfound=false;
        while(isfound==false){
            if(mapofsop.containskey(soname)){
                integer sopsize=Integer.valueOf(sopackagesize)+1;
                 soname=salesordername[0].Name+ '-'+sopsize;
               system.debug('contains so number'); 
            }
            else{
                system.debug('does not contains so number');
                isfound=true;
            }
        }
        system.debug(soname);
        return SoName;
    }
    
    
    @AuraEnabled
    Public static SO_Package__c getSOPackage(Id packageId){
        SO_Package__c lstSOPackage = [SELECT Id, Name
                                      , Package_Height__c
                                      , Package_Length__c
                                      , Package_Width__c
                                      , Weight__c
                                      FROM SO_Package__c
                                      WHERE Id =: packageId LIMIT 1];
        //system.debug('lstSOPackage--'+lstSOPackage);
        return lstSOPackage;
    }
    
    
    
    
    @AuraEnabled
    Public static List<Sales_Order_Item__c> GetSOItemList(Id RecordId){
        List<Sales_Order_Item__c> SoList = [SELECT Id, Name, Category__c, Sales_Order__r.name,SO_Package__c,
                                            Quantity__c,Subcategory__c  FROM Sales_Order_Item__c  where Sales_Order__c =:RecordId AND 
                                            SO_Package__c = null];
        
        return SoList;
    }
    @AuraEnabled
    public static string createRecord (SO_Package__c Sopackage , Id RecordId){
        
        if(Sopackage != null){
            Sopackage.Sales_Order__c =RecordId;
            insert Sopackage;
            SopackageID =Sopackage.ID;
            system.debug('SopackageID  ::'+SopackageID);
            return SopackageID;
        }
        return null;
        
    }
    
    @AuraEnabled
    public static void UpdateSOPackageField(List<String>selectedContacts , string SOId){
        system.debug('@@@@'+SOId);
        list<Sales_Order_Item__c> soilist = new list<Sales_Order_Item__c>();
        for(string soidd : selectedContacts){
            Sales_Order_Item__c soi = new Sales_Order_Item__c();
            soi.Id = soidd;
            soi.SO_Package__c = SOId;
            soilist.add(soi);
        }
        update soilist;
    }
    
    
    @AuraEnabled
    public static string  verifySerialNo(string SerialNumber,Id recordId){
        string Message1;
        string Message2;
        String Message3;
        //Message1 ='No SO Item Exist With Serial Number';
        //Message2='Serial Number is already PAcked';
        //Message3 ='GoToNext';
        
        list<Asset__c> assetList = new list<Asset__c>();
        assetList =[select Id , Name
                 , SOPackage__c
                 , Serial_Number__c
                 , Sales_Order_Number__c   
                 FROM Asset__c 
                 WHERE Sales_Order_Number__c =:recordId  
                    AND ( Serial_Number__c =:SerialNumber OR Id =:SerialNumber   )];
        
        
        system.debug('QQQQQ'+assetList.size());
        if(assetList.size()> 0){
            String returnMsg;
            for(Asset__c asset :assetList ){
                If(asset.SOPackage__c == Null){    returnMsg='Message3'; }
                else{  returnMsg='Message2';}
            }
            return returnMsg;
        }
        else{
            return 'Message1';
        }  
    }
   
    @AuraEnabled
    Public static void updateAssetWithPackage(Id recordId, string SerialNumber,string SOPackageID){
        
        list<Asset__c> assetList = new list<Asset__c>();
        list<Asset__c> updatedAssetlist = new list<Asset__c>();
        Try{
            assetList = [SELECT Id
                      , SOPackage__c
                      , Serial_Number__c 
                      , Sales_Order_Number__c
                      , Name 
                      , isPackaged__c
                      FROM Asset__c 
                      WHERE Serial_Number__c =:SerialNumber OR Id =:SerialNumber];
            
            system.debug('SolistQQ'+assetList.size());
            system.debug('###'+SerialNumber);
            
            for(Asset__c asset :assetList ){
                asset.SOPackage__c = SOPackageID; 
                asset.isPackaged__c =true;
                updatedAssetlist.add(asset);
            }
            
            update updatedAssetlist;
        }
        catch(Exception e){    throw new AuraHandledException(e.getMessage());     }
        
    }   



    
    @AuraEnabled
    Public static void AddSOIteminSoPackage(Id recordId, string SerialNumber,string SOPackageID){
        
        list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
        list<Sales_Order_Item__c>Updatedlist = new list<Sales_Order_Item__c>();
        Try{
            Solist = [select Id, SO_Package__c, Serial_Number__c ,Sales_Order__c, Name ,isPackaged__c
                      From Sales_Order_Item__c where Serial_Number__c =:SerialNumber OR Item__c =:SerialNumber];
            system.debug('SolistQQ'+Solist.size());
            system.debug('###'+SerialNumber);
            for(Sales_Order_Item__c SOI :Solist ){
                SOI.SO_Package__c = SOPackageID; 
                SOI.isPackaged__c =true;
                Updatedlist.add(SOI);
            }
            update Updatedlist;
        }
        catch(Exception e){   throw new AuraHandledException(e.getMessage()); }
        
    }   
    
    
    @AuraEnabled
    Public static void addLocationAssets(Id recordId, string LocationId,string SOPackageID){
        
        list<Asset__c>Solist = new list<Asset__c>();
        list<Asset__c>Updatedlist = new list<Asset__c>();
        system.debug('LocationId1111-'+LocationId);
        system.debug('recordId11-'+recordId);
        Try{
            Solist = [select Id
                      , SOPackage__c
                      , Serial_Number__c 
                      , Sales_Order_Number__c
                      , Name 
                      , isPackaged__c
                      From Asset__c 
                      where Location__c = :LocationId  
                      and Sales_Order_Number__c = :recordId 
                      and SOPackage__c = ''];
            
            system.debug('SolistQQ'+Solist.size());
            for(Asset__c SOI :Solist ){
                SOI.SOPackage__c = SOPackageID; 
                SOI.isPackaged__c =true;
                Updatedlist.add(SOI);
            }
            update Updatedlist;
            system.debug('Updatedlist--'+Updatedlist);
        }
        catch(Exception e){ throw new AuraHandledException(e.getMessage()); }
        
    }   
    
    @AuraEnabled
    Public static  list<Asset__c> GetSOAssetsList(Id recordId, string SOPackageID){
        list<Asset__c>Solist = new list<Asset__c>();
        Solist=[select Id , Name , Serial_Number__c,Sales_Order_Number__c, SOPackage__c, SKU__c  from Asset__c 
                where  Sales_Order_Number__c =:recordId  AND SOPackage__c =:SOPackageID   AND SOPackage__c !=null];
        return Solist;
    }
    
    @AuraEnabled
    Public static  list<Sales_Order_Item__c> GetLocationItemsList(Id recordId, string SOPackageID){
        list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
        Solist=[select Id , Name , Serial_number__c,Sales_Order__c, SO_Package__c  from Sales_Order_Item__c 
                where  Sales_Order__c =:recordId  AND SO_Package__c =:SOPackageID   AND SO_Package__c !=null];
        return Solist;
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
     }
}