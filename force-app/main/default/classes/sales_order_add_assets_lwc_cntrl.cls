public class sales_order_add_assets_lwc_cntrl {
    
    @AuraEnabled
    Public static List<Asset__c> 
        getAssetList( integer Liimit
                     , string Text
                     , Id SalesorderId)
    {
        Sales_Order__c salesorder=[Select id, Type__c,E_Commerce__c from Sales_Order__c where id =: SalesorderId];
        
        string SearchText = '%'+Text+'%';
        List<Asset__c> assetList = new list<Asset__c>();
        System.debug('SearchText ' + SearchText);
        
        System.debug('Liimit ' + Liimit);
        
        if(Liimit== Null || Liimit==0   ){
            Liimit =5; 
        }
         if(salesorder.E_Commerce__c == true){
                assetList = 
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
                     AND E_Commerce__c = true
                     AND Allocated__c = False
                     AND  Asset_Stage__c =: salesorder.Type__c ORDER BY createddate   LIMIT:Liimit];
                return assetList;
            }else{
                system.debug('in else Condtion');
                assetList = 
                    [SELECT ID, Name, UID__c, Asset_Stage__c
                     , Serial_Number__c, createddate, SKU__c
                     , Category_Config__r.Category__c, Category_Config__r.Subcategory__c  
                     FROM Asset__c
                     WHERE (Name LIKE :SearchText 
                          OR SKU__c LIKE :SearchText 
                          OR Serial_Number__c LIKE :SearchText
                          OR UID__c  LIKE :SearchText)
                     AND In_Parent_Asset__c=false
                     AND E_Commerce__c = false
                     AND Allocated__c = False  AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate   LIMIT  :Liimit ];   
            }
            
            system.debug('assetList '+assetList);
            return assetList;         
        
        
    }
    @AuraEnabled
    Public static List<Asset__c> getLocationAssetsList(string locationId , integer Liimit, Id SalesorderId){
        Sales_Order__c salesorder=[Select id, Type__c,E_Commerce__c from Sales_Order__c where id =: SalesorderId];
        List<Asset__c> conList = new list<Asset__c>();
        System.debug('SearchText ' + locationId);
        System.debug('Liimit ' + Liimit);
        
        if(Liimit== Null || Liimit==0   ){
            Liimit =5; 
        }        
        
        if(salesorder.E_Commerce__c == true){
            conList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                       Category_Config__r.Category__c, Category_Config__r.Subcategory__c   FROM Asset__c
                       where ( Location__c = :locationId )
                       AND In_Parent_Asset__c=false
                       AND E_Commerce__c = true
                       AND Asset_Stage__c = :salesorder.Type__c ORDER BY createddate Limit:Liimit];  
        }else{
            conList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                       Category_Config__r.Category__c, Category_Config__r.Subcategory__c   FROM Asset__c
                       where ( Location__c = :locationId )
                       AND In_Parent_Asset__c=false
                       AND E_Commerce__c = false
                       AND Asset_Stage__c = :salesorder.Type__c ORDER BY createddate Limit:Liimit]; 
        }
        
        System.debug('conList ' + conList);
        return conList;           
    }                      
    
    @AuraEnabled
    Public static List<Asset__c> getCategoryAssetsList(string CategoryConfigId , integer recordLimit, Id SalesorderId){
        Sales_Order__c salesorder=[Select id, Type__c,E_Commerce__c from Sales_Order__c where id =: SalesorderId];
        List<Asset__c> assetsList = new list<Asset__c>();
        System.debug('SearchText ' + CategoryConfigId);
        System.debug('Liimit ' + recordLimit);
        
        if(recordLimit== Null || recordLimit==0   ){
            recordLimit =5; 
        }
        if(salesorder.E_Commerce__c == true){
            assetsList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                          Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                          where ( CategoryConfigId__c = :CategoryConfigId )
                          AND In_Parent_Asset__c=false
                          AND E_Commerce__c = true
                          AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate LIMIT:recordLimit ];
            
        }else{
            assetsList = [SELECT ID, Name ,UID__c, Asset_Stage__c,Serial_Number__c,createddate,SKU__c,
                          Category_Config__r.Category__c, Category_Config__r.Subcategory__c  FROM Asset__c
                          where ( CategoryConfigId__c = :CategoryConfigId )
                          AND In_Parent_Asset__c=false
                          AND E_Commerce__c = false
                          AND Asset_Stage__c =: salesorder.Type__c ORDER BY createddate LIMIT:recordLimit ];  
        }
        
        System.debug('conList ' + assetsList);
        return assetsList;           
    }     
    
    @AuraEnabled
    Public static string
        updateSelectedAssets(list<ID> selectedAssets ,  
                             decimal SellingPrice,
                             Id recordid )
    {
        list<Asset__c> Assetlist1 = new list<Asset__c>([select id from Asset__c where id in :selectedAssets ] );
        system.debug(Assetlist1);
        list<Asset__c> Assetlist = new list<Asset__c>();
        List<Id> salesorderItemId = new List<Id>();
        list<Id> AssetsIds = new list<Id>();
        Sales_Order__c sotype =[SELECT id, Type__c from Sales_Order__c where Id =:recordid limit 1];
        set<id> set_salesorder =new set<id>();
        set_salesorder.add(recordid);
        list<sales_order__c> list_to_be_updated=new list<sales_order__c>();
        
        Try{
           
            
            if(sotype.Type__c=='Recycle')
            {
                for(Asset__c AssetsId :Assetlist1 ){
                    Asset__c asset = new Asset__c();
                    asset.Id = AssetsId.id;
                    asset.Allocated__c= true;
                    asset.Sales_Order_Number__c= recordid;
                    asset.Asset_Stage__c= 'Recycled Out';
                    asset.Sold_Price__c = SellingPrice;
                    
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
                return 'Success';
            }
            else{
                Database.executebatch(new batch_salesorder_update_asset(Assetlist,true,set_salesorder),  100);
                return 'Batch_run';
            //    update Assetlist; 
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
    
    @AuraEnabled
    public static list<Asset_Sales_Container__c> get_bundle_list(){
        
        list<Asset_Sales_Container__c> bundle_list = [select id,name from Asset_Sales_Container__c];
        return bundle_list;
    }
    
    @AuraEnabled
    public static string update_assets(string bundle_id,string Salesorder_id,decimal sold_price){
        system.debug('bundle_id '+bundle_id);
        system.debug('Salesorder_id '+Salesorder_id);
        system.debug('sold_price '+sold_price);
        
        list<asset__c> updated_assetlist = new list<asset__c>();
        sales_order__c soobj = new sales_order__c();
        soobj.id = Salesorder_id;
        soobj.Asset_Sales_Bundle__c = bundle_id;
        update soobj;
        
        sales_order__c so_list = [select id,name,type__c from sales_order__c where id=:Salesorder_id];
        list<asset__c> astlist = [select id,name from asset__c where Asset_Sales_Container__c =:bundle_id];
        system.debug('astlist '+astlist);
        if(astlist.isEmpty()){
           return 'Empty'; 
        }
        for(asset__c ast:astlist){
            asset__c astobj = new asset__c();
            astobj.id = ast.id;
            astobj.Sales_Order_Number__c = Salesorder_id;
            if(so_list.Type__c == 'Resale'){
                astobj.Asset_Stage__c = 'Sold'; 
            }else{
                astobj.Asset_Stage__c = 'Recycled Out'; 
            }
            astobj.Sold_Price__c = sold_price;
           
           
            updated_assetlist.add(astobj);
            
            
        }
        
        if(!updated_assetlist.isEmpty()){
            update updated_assetlist;
            system.debug('updated_assetlist '+updated_assetlist);
            return 'Success';
        }
        return '';
    }
  /*  
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;      
    }
    
  */
}