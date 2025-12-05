public class SalesOrderAssetsCntrl {
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    
    @AuraEnabled 
    /* public static PicklistWrapper getDependentPicklist(String ObjectName, string parentField, string childField){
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
} */
    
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
    
    
    
    /* public class PicklistEntryWrapper{
public String active;
public String defaultValue;
public String label;
public String value;
public String validFor;

} */
    @AuraEnabled
    Public static List<Asset__c> 
        getAssetList(string parentField 
                     , string ChildField 
                     , integer Liimit
                     , string Text
                     , Id SalesorderId)
    {
        Sales_Order__c salesorder=[Select id, Type__c from Sales_Order__c where id =: SalesorderId];
        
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
          )
        {
            system.debug('in If Condtion');
            List<Asset__c> assetList = 
                [SELECT ID
                 , Name, UID__c, Asset_Stage__c
                 , Serial_Number__c, createddate
                 , SKU__c, Category_Config__r.Category__c, Category_Config__r.Subcategory__c 
                 FROM Asset__c
                 where  
                 ( Name like :SearchText 
                  OR SKU__c like :SearchText 
                  OR Serial_Number__c like :SearchText 
                  OR UID__c LIKE :SearchText)
                 AND In_Parent_Asset__c=false
                 AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate   LIMIT:Liimit];
            System.debug('assetList ' + assetList);
            return assetList;           
        }                      
        else{
            system.debug('in else Condtion');
            List<Asset__c> assetList = 
                [SELECT ID, Name, UID__c, Asset_Stage__c
                 , Serial_Number__c, createddate, SKU__c
                 , Category_Config__r.Category__c, Category_Config__r.Subcategory__c  
                 FROM Asset__c
                 WHERE  Category_Config__r.Category__c = :parentField 
                 AND Category_Config__r.Subcategory__c = :ChildField 
                 AND (Name LIKE :SearchText 
                      OR SKU__c LIKE :SearchText 
                      OR Serial_Number__c LIKE :SearchText
                      OR UID__c  LIKE :SearchText)
                 AND In_Parent_Asset__c=false
                 AND Allocated__c = False  AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate   LIMIT  :Liimit     ];
            
            return assetList;         
        }
        
    }
    @AuraEnabled
    Public static List<Asset__c> getLocationAssetsList(string locationId , integer Liimit, Id SalesorderId){
        Sales_Order__c salesorder=[Select id, Type__c from Sales_Order__c where id =: SalesorderId];
        System.debug('SearchText ' + locationId);
        System.debug('Liimit ' + Liimit);
        
        if(Liimit== Null || Liimit==0   ){
            Liimit =5; 
        }
        
        List<Asset__c> conList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                                  Category_Config__r.Category__c, Category_Config__r.Subcategory__c   FROM Asset__c
                                  where ( Location__c = :locationId )
                                  AND In_Parent_Asset__c=false
                                  AND Asset_Stage__c = :salesorder.Type__c ORDER BY createddate Limit:Liimit];
        System.debug('conList ' + conList);
        return conList;           
    }                      
    
    @AuraEnabled
    Public static List<Asset__c> getCategoryAssetsList(string CategoryConfigId , integer recordLimit, Id SalesorderId){
        Sales_Order__c salesorder=[Select id, Type__c from Sales_Order__c where id =: SalesorderId];
        System.debug('SearchText ' + CategoryConfigId);
        System.debug('Liimit ' + recordLimit);
        
        if(recordLimit== Null || recordLimit==0   ){
            recordLimit =5; 
        }
        
        List<Asset__c> assetsList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                                     Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                                     where ( CategoryConfigId__c = :CategoryConfigId )
                                     AND In_Parent_Asset__c=false
                                     AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate LIMIT:recordLimit ];
        System.debug('conList ' + assetsList);
        return assetsList;           
    }     
    
    @AuraEnabled
    Public static void 
        updateSelectedAssets(list<ID> selectedAssets ,  
                             decimal SellingPrice,
                             Id recordid )
    {
        list<Asset__c> Assetlist1 = new list<Asset__c>([select id,repaired__c from Asset__c where id in :selectedAssets ] );
        system.debug(Assetlist1);
        list<Asset__c> Assetlist = new list<Asset__c>();
        List<Id> salesorderItemId = new List<Id>();
        list<Id> AssetsIds = new list<Id>();
        Sales_Order__c sotype =[SELECT id, Type__c from Sales_Order__c where Id =:recordid limit 1];
        set<id> set_salesorder =new set<id>();
        set_salesorder.add(recordid);
        list<sales_order__c> list_to_be_updated=new list<sales_order__c>();
        //  for(id currentso :set_salesorder){
        //      Sales_Order__c salesOrder_obj =new Sales_Order__c();
        //      salesOrder_obj.id=currentso;
        // salesOrder_obj.Asset_Update_In_Progress__c=true;
        //      list_to_be_updated.add(salesOrder_obj);
        //  }
        //  if(!list_to_be_updated.isEmpty()){
        //  update list_to_be_updated;
        //   }
        Try{
            /*
list<Sales_Order_Item__c> listsalesorder = new list<Sales_Order_Item__c>();
for(ID soo :selectedAssets ){
Sales_Order_Item__c soi = new Sales_Order_Item__c();
soi.item__c = soo;
soi.Quantity__c = 1;
// soi.Master_Item_Lookup__c =
soi.Sales_Order__c = recordid;
soi.Price__c = SellingPrice;

// insert soi;
listsalesorder.add(soi);                                                                    
}

//system.debug('Assetlist    :::'+Assetlist);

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
*/
            
            if(sotype.Type__c=='Recycle')
            {
                for(Asset__c AssetsId :Assetlist1 ){
                    Asset__c asset = new Asset__c();
                    asset.Id = AssetsId.id;
                    asset.Allocated__c= true;
                    asset.Sales_Order_Number__c= recordid;
                    asset.Asset_Stage__c= 'Recycled Out';
                    asset.Sold_Price__c = SellingPrice;
                    if(assetsid.Repaired__c == true){
                        asset.FMV_for_Settlement__c = SellingPrice/2; 
                        asset.Settlement_Value__c = SellingPrice/2;
                    }else{
                        asset.FMV_for_Settlement__c = SellingPrice; 
                        asset.Settlement_Value__c = SellingPrice;
                    }
                    
                    Assetlist.add(asset);
                }
            }
            else{
                for(Asset__c AssetsId :Assetlist1 ){
                    Asset__c asset = new Asset__c();
                    asset.Id = AssetsId.id;
                    asset.Allocated__c= true;
                    asset.Sales_Order_Number__c= recordid;
                    asset.Asset_Stage__c= 'Sold';
                    asset.Sold_Price__c = SellingPrice;
                    if(assetsid.Repaired__c == true){
                        asset.FMV_for_Settlement__c = SellingPrice/2; 
                        asset.Settlement_Value__c = SellingPrice/2;
                    }else{
                        asset.FMV_for_Settlement__c = SellingPrice;  
                        asset.Settlement_Value__c = SellingPrice/2;
                    }
                    
                    Assetlist.add(asset);
                }
            }
            if(Assetlist.size()<5001)
            {
                RecursiveTriggerHandler.skip_all_asset_trigger =true;
                update Assetlist;
                set<id> so_id = new set<id>();
                so_id.add(recordid);
                update_salesorder_total_sold_value(so_id);
                update_salesorder_pending_package_of_asset(so_id);
            }
            else{
                Database.executebatch(new batch_salesorder_update_asset(Assetlist,true,set_salesorder),  100);
                
                //update Assetlist; 
            }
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
    public static void update_salesorder_total_sold_value(set<id> SOIds){
        list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
        AggregateResult[]  arPendingPackaging ;
        if(! SOIds.isEmpty()){
            arPendingPackaging = [SELECT Count(ID) noofassets, sum(category_config__r.Assumed_Weight__c) totalassumedweight
                                  ,SUM(Sold_Price__c) totalSoldValue, Sales_Order_Number__c 
                                  FROM Asset__c 
                                  WHERE Sales_Order_Number__c in:SOIds 
                                  GROUP BY Sales_Order_Number__c];
        }
        if(! arPendingPackaging.isEmpty()){
            for(AggregateResult a :arPendingPackaging){
                Sales_Order__c SONew = new Sales_Order__c();
                SONew.No_Of_Assets__c= (Integer) a.get('noofassets');
                SONew.Assumed_Total_Weight_lbs__c = (decimal)a.get('totalassumedweight');
                SONew.TotalSoldValue__c = (Decimal) a.get('totalSoldValue');
                SONew.Id = (Id) a.get('Sales_Order_Number__c');
                SONew.Asset_Update_In_Progress__c=false;
                SOListnew.add(SONew);
            }
        }
        if(!SOListnew.isEmpty()){
            update SOListnew ; 
        }    
    }
    public static void update_salesorder_pending_package_of_asset(set<id>SOIds){
        list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
        if(!SOIds.isEmpty()){
            system.debug('SOIds - '+SOIds);
            for(AggregateResult a :[SELECT Count(ID) pendingPackaging, Sales_Order_Number__c 
                                    FROM Asset__c 
                                    WHERE Sales_Order_Number__c in:SOIds AND SOPackage__c = '' 
                                    GROUP BY Sales_Order_Number__c]){
                                        Sales_Order__c SONew = new Sales_Order__c();
                                        SONew.PendingPackaging__c = (Integer) a.get('pendingPackaging')!=null?(Integer) a.get('pendingPackaging'):0;
                                        SONew.Id = (Id) a.get('Sales_Order_Number__c');
                                        SONew.Asset_Update_In_Progress__c=false;
                                        SOListnew.add(SONew);
                                    }
            if(!SOListnew.isEmpty()){
                update SOListnew ;
            }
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