/*
Created By :Emp 1100                          Created date:18/12/2019
Controlled By:CreateSoPackageController                      Apex class
Purpose :  Controller of CreateSoPackagever2         
*/


public class CreateSoPackageController {
  public static string SopackageID;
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
    // Used in CreateSpoPackageVer1
  @AuraEnabled
    public static string  CheckSerialNoExist(string SerialNumber,Id recordId){
       string Message1;
      string Message2;
      String Message3;
    //    Message1 ='No SO Item Exist With Serial Number';
    //    Message2='Serial Number is already PAcked';
     //   Message3 ='GoToNext';
      
        list<Sales_Order_Item__c> Solist = new list<Sales_Order_Item__c>();
      Solist =[select Id , Name ,SO_Package__c, Serial_Number__c ,Sales_Order__c   from Sales_Order_Item__c 
               where Sales_Order__c =:recordId  AND ( Serial_Number__c =:SerialNumber OR Item__c =:SerialNumber   )];
      system.debug('QQQQQ'+Solist.size());
          if(Solist.size()> 0){
               string Abc;
              for(Sales_Order_Item__c SO :Solist ){
                 If(SO.SO_Package__c == Null){    Abc='Message3'; }
                 else{  Abc='Message2';}
             }
              return Abc;
          }
         else{
            return 'Message1';
      }  
    }
     //Go to next method Message3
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
     catch(Exception e){
            //get exception message
            throw new AuraHandledException(e.getMessage());
        }
       
    }   
   
    
     @AuraEnabled
    Public static void addLocationItems(Id recordId, string LocationId,string SOPackageID){
        
        list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
        list<Sales_Order_Item__c>Updatedlist = new list<Sales_Order_Item__c>();
        system.debug('LocationId1111-'+LocationId);
         system.debug('recordId11-'+recordId);
        Try{
        Solist = [select Id, SO_Package__c, Serial_Number__c ,Sales_Order__c, Name ,isPackaged__c
                  From Sales_Order_Item__c where Item__r.Location__c = :LocationId  and Sales_Order__c = :recordId and SO_Package__c = ''];
        system.debug('SolistQQ'+Solist.size());
        for(Sales_Order_Item__c SOI :Solist ){
            SOI.SO_Package__c = SOPackageID; 
            SOI.isPackaged__c =true;
            Updatedlist.add(SOI);
        }
            update Updatedlist;
            system.debug('Updatedlist--'+Updatedlist);
        }
     catch(Exception e){
            //get exception message
            throw new AuraHandledException(e.getMessage());
        }
       
    }   
   
      @AuraEnabled
    Public static  list<Sales_Order_Item__c> GetSOItemsList(Id recordId, string SOPackageID){
          list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
        Solist=[select Id , Name , Serial_number__c,Sales_Order__c, SO_Package__c  from Sales_Order_Item__c 
               where  Sales_Order__c =:recordId  AND SO_Package__c =:SOPackageID   AND SO_Package__c !=null];
        return Solist;
    }
    
       @AuraEnabled
    Public static  list<Sales_Order_Item__c> GetLocationItemsList(Id recordId, string SOPackageID){
          list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
        Solist=[select Id , Name , Serial_number__c,Sales_Order__c, SO_Package__c  from Sales_Order_Item__c 
               where  Sales_Order__c =:recordId  AND SO_Package__c =:SOPackageID   AND SO_Package__c !=null];
        return Solist;
    }
     
}