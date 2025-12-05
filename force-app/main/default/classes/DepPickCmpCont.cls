/* Created by : Emp 1100                            Created Date : 26/12/2019 
Covered by : LightningDependentPicklistCmp          Called by : LightningDependentPicklistCmp 
test class : DepPickCmpCont_test
*/


public class DepPickCmpCont {
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    
    @AuraEnabled 
    public static PicklistWrapper getDependentPicklist(String ObjectName, string parentField, string childField){
        Map<String,List<String>> pickListMap = new Map<String,List<String>>();
        PicklistWrapper pw = new PicklistWrapper();
        pw.pickListMap = pickListMap;
        
        if (Schema.getGlobalDescribe().get(ObjectName) ==null || String.isBlank(parentField) || String.isBlank(ChildField)){
            return pw;
        }
        
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(ObjectName).newSObject().getSObjectType();
        Map<String, Schema.SObjectField> objFieldMap = objType.getDescribe().fields.getMap();
        
        if (!objFieldMap.containsKey(parentField) || !objFieldMap.containsKey(childField)){
            return pw;     
        }
        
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
    
    
    
    public class PicklistEntryWrapper{
        public String active;
        public String defaultValue;
        public String label;
        public String value;
        public String validFor;
        
    }
    @AuraEnabled
    Public static List<Asset__c> getAssetList(string parentField , string ChildField ,integer Liimit
                                              ,string Text){
                                                  string SearchText = '%'+Text+'%';
                                                  System.debug('SearchText ' + SearchText);
                                                  System.debug('ChildField ' + ChildField);
                                                  System.debug('parentField ' + parentField);
                                                  System.debug('Liimit ' + Liimit);
                                               
                                                  if(Liimit== Null || Liimit==0   ){
                                                      Liimit =5; 
                                                  }
                                                  if(string.isBlank(ChildField) || string.isEmpty(ChildField) 
                                                     && string.isBlank(parentField) || string.isEmpty(parentField)
                                                    ){
                                                        List<Asset__c> conList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                                                                                  Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                                                                                  where  
                                                                                  ( Name like :SearchText OR SKU__c like :SearchText OR Serial_Number__c    like :SearchText 
                                                                                   OR UID__c LIKE :SearchText)
                                                                                  AND Asset_Stage__c ='Resale' ORDER BY createddate   LIMIT:Liimit];
                                                        System.debug('conList ' + conList);
                                                        return conList;           
                                                    }                      
                                                  else{
                                                      List<Asset__c> conList = [SELECT ID, Name ,UID__c,  Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                                                                                Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                                                                                where  Category_Config__r.Category__c = :parentField AND Category_Config__r.Subcategory__c = :ChildField AND ( 
                                                                                    Name like :SearchText OR SKU__c like :SearchText OR Serial_Number__c    like :SearchText
                                                                                    OR UID__c  LIKE :SearchText)
                                                                                AND Allocated__c = False  AND Asset_Stage__c ='Resale' ORDER BY createddate   LIMIT  :Liimit     ];
                                                      
                                                      return conList;         
                                                  }
                                                  
                                              }
	@AuraEnabled
	 Public static List<Asset__c> getLocationAssetsList(string locationId , integer Liimit){
                                                 
                                                  System.debug('SearchText ' + locationId);
                                                  System.debug('Liimit ' + Liimit);
                                               
                                                  if(Liimit== Null || Liimit==0   ){
                                                      Liimit =5; 
                                                  }
                                                 
                                                   List<Asset__c> conList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                                                                               Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                                                                               where ( Location__c = :locationId )
                                                                               AND Asset_Stage__c ='Resale' ORDER BY createddate ];
                                                     System.debug('conList ' + conList);
                                                     return conList;           
                                                 }                      
                                                  
                                             
    
    @AuraEnabled
    Public static void AddSelectedRecordinSalesOrderItem(list<ID> selectedContacts ,  decimal SellingPrice,
                                                         Id recordid ){
                                                             system.debug('selectedContacts  ::'+selectedContacts);
                                                             system.debug('SellingPrice    "::'+SellingPrice);
                                                             list<Asset__c> Assetlist = new list<Asset__c>();
                                                             List<Id> salesorderItemId = new List<Id>();
                                                             list<Id> AssetsIds = new list<Id>();
                                                           
                                                             Try{
                                                                 list<Sales_Order_Item__c> listsalesorder = new list<Sales_Order_Item__c>();
                                                                 for(ID soo :selectedContacts ){
                                                                     Sales_Order_Item__c soi = new Sales_Order_Item__c();
                                                                     soi.item__c = soo;
                                                                     soi.Quantity__c = 1;
                                                                     // soi.Master_Item_Lookup__c =
                                                                     soi.Sales_Order__c = recordid;
                                                                     soi.Price__c = SellingPrice;
                                                                     
                                                                    // insert soi;
                                                                     listsalesorder.add(soi);                                                                    
                                                                 }
                                                                 
                                                                 system.debug('Assetlist    :::'+Assetlist);
                                                                 
                                                                 //update listsalesorder; 
                                                                Database.SaveResult[] srList = Database.insert(listsalesorder, false);  
                                                                for (Database.SaveResult sr : srList) {
                                                                    if (sr.isSuccess()) {
                                                                        
                                                                        system.debug('Save Result Value- '+sr);
                                                                        salesorderItemId.add(sr.getId());
                                                                        
                                                                    }else
                                                                        {
                                                                       for(Database.Error objErr : sr.getErrors()) {
                                                                        
                                                                        System.debug(objErr.getStatusCode() + ': ' + objErr.getMessage());
                                                                        System.debug('Invoice oject field which are affected by the error:' 
                                                                                             + objErr.getFields());
                                                                            }
                                                                        }
                                                                }
                                                               		List<Sales_Order_Item__c> SuccesSalesOrders = [SELECT id, Item__c from Sales_Order_Item__c where Id in :salesorderItemId ];
                                                               		for(Sales_Order_Item__c SuccesSalesOrder : SuccesSalesOrders ){
                                                               			AssetsIds.add(SuccesSalesOrder.Item__c);      
                                                               		} 
                                                                 
                                                                 for(ID AssetsId :AssetsIds ){
                                                                     Asset__c asset = new Asset__c();
                                                                     asset.Id = AssetsId;
                                                                     asset.Allocated__c= true;
                                                                     asset.Sales_Order_Number__c= recordid;
                                                                     asset.Asset_Stage__c= 'Sold';
                                                                     asset.Sold_Price__c = SellingPrice;
                                                                     
                                                                     Assetlist.add(asset);
                                                                 }
                                                                 
                                                                 
                                                                update Assetlist; 
                                                             }
                                                             
                                                             catch(DmlException e) {
                                                                 //get DML exception message
                                                                 throw new AuraHandledException(e.getMessage());
                                                             }catch(Exception e){
                                                                 //get exception message
                                                                 throw new AuraHandledException(e.getMessage());
                                                             }
                                                             finally {
                                                             }
                                                             
                                                         }
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;      
    }
    
}