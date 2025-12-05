public class MasterItemSKUHandlerAssetBeforeUpdate {
    
   
    public static void handleMasterSku(List<Asset__c> assetList, Map<id, Asset__c> newMap){
        try{
            Set<Id> masterIds = new Set<Id>();
            Map<Id, Master_Item__c> masterIdVsMasterObjMap = new  Map<Id, Master_Item__c>();
            Map<Id, Master_Item_SKU__c> masterIdVsMasterSkuMap = new Map<Id, Master_Item_SKU__c>();
            map<id, asset__c> assetsNewMap = new map<id, asset__c>();
            
            for(Asset__c assetObj : assetList){
                if(String.isNotEmpty(assetObj.Model__c)){
                    masterIds.add(assetObj.Model__c);
                }
            }
            
            if(! masterIds.isEmpty()){
                masterIdVsMasterObjMap = getMasterIdVsMasterObjMap(masterIds);
                String skuWhereClause = getSKUWhereClause(assetList, masterIdVsMasterObjMap);
                masterIdVsMasterSkuMap = getMasterIdVSMasterSkuMap(masterIds, skuWhereClause);
               	assetsNewMap = MasterItemSKUHandlerAssetBeforeUpdate.checkSkuItemRecords(assetList, masterIdVsMasterSkuMap);
            }
            
            for(Id assetId: assetsNewMap.keySet()) {
                asset__c assetObjMISKU = assetsNewMap.get(assetId);
                asset__c assetObjUpdate = newMap.get(assetId);
                
                assetObjUpdate.Master_Item_SKU__c =  assetObjMISKU.Master_Item_SKU__c;
            }           
            
             
             
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    public static Map<Id, asset__c> checkSkuItemRecords(List<Asset__c> assetList,
                                           Map<Id, Master_Item_SKU__c> masterIdVsMasterSkuMap)
    {
        List<Asset__c> assetUpdateList = new List<Asset__c>();
        Map<id, asset__c> assetUpdateMap = new map<id, asset__c>();
        Map<Id, Master_Item_SKU__c> assetVsNewSkuItemMap = new Map<Id, Master_Item_SKU__c>();
        
        for(Asset__c assetObj : assetList){
            if(String.isNotEmpty(assetObj.Model__c)){
                Asset__c updateAssetObj = new Asset__c();
                updateAssetObj.Id = assetObj.Id;
                if(masterIdVsMasterSkuMap.containsKey(assetObj.Model__c)){
                    updateAssetObj.Master_Item_SKU__c = masterIdVsMasterSkuMap.get(assetObj.Model__c).Id;
                    assetUpdateList.add(updateAssetObj);
                } else{
                    assetVsNewSkuItemMap.put(updateAssetObj.Id, createMasterSKUData(assetObj));
                }
            }
        }
        
        if(! assetVsNewSkuItemMap.isEmpty()){
            insert assetVsNewSkuItemMap.values();
            
            for(Id assetId : assetVsNewSkuItemMap.keySet()){
                Asset__c assetObj = new Asset__c();
                assetObj.Id = assetId;
                assetObj.Master_Item_SKU__c = assetVsNewSkuItemMap.get(assetId).Id;
                assetUpdateList.add(assetObj);
            }
        }
        
        if(! assetUpdateList.isEmpty()){
            assetUpdateMap.putAll(assetUpdateList);
            //update assetUpdateList;
        }
        return assetUpdateMap;
        
    }
    
    public static Master_Item_SKU__c createMasterSKUData(Asset__c assetObj){
        Master_Item_SKU__c masterSkuItem = new Master_Item_SKU__c();
        masterSkuItem.Name = 
        masterSkuItem.Master_Item__c = assetObj.Model__c;
        masterSkuItem.Caddy__c = assetObj.Caddy__c;
        masterSkuItem.Handset__c = assetObj.Handset__c;
        
       // Removed Installed_CPU_Model__c
       // masterSkuItem.Installed_CPU_Model__c = assetObj.Installed_CPU_Model__c;
       
        masterSkuItem.CPU_Model__c = assetObj.CPU_Model__c;
        masterSkuItem.Installed_Memory_GB__c = assetObj.Installed_Memory_GB__c;
        masterSkuItem.Installed_CPU_Quantity__c = assetObj.Installed_CPU_Quantity__c;
        masterSkuItem.Installed_Storage_Capacity_GB__c = assetObj.Installed_Storage_Capacity_GB__c;
        masterSkuItem.Licenses__c = assetObj.Licenses__c;
        masterSkuItem.Service_Applied__c = assetObj.Service_Applied__c;
        masterSkuItem.Service_Assigned__c = assetObj.Service_Assigned__c;
        
        return masterSkuItem;
    }
    
    public static String getSKUWhereClause(List<Asset__c> assetList,
                                           Map<Id, Master_Item__c> masterIdVsMasterObjMap)
    {
        String whereFields = '';
        
        for(Asset__c assetObj : assetList){
            if(String.isNotEmpty(assetObj.Model__c)){
                if(masterIdVsMasterObjMap.containsKey(assetObj.Model__c)){
                    Master_Item__c masterItem = masterIdVsMasterObjMap.get(assetObj.Model__c);
                    if(assetObj.Installed_Memory_GB__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Installed_Memory_GB__c == true){
                            whereFields += ' AND Installed_Memory_GB__c = '  + assetObj.Installed_Memory_GB__c;
                        }
                    }
                       // Removed Installed_CPU_Model__c
                    
           /*         if(assetObj.Installed_CPU_Model__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Installed_CPU_Model__c == true){
                            whereFields += ' AND Installed_CPU_Model__c = ' + '\'' + assetObj.Installed_CPU_Model__c + '\'';
                        }
                    } */
                    
                    if(assetObj.CPU_Model__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Installed_CPU_Model__c == true){
                            whereFields += ' AND CPU_Model__c = ' + '\'' + assetObj.CPU_Model__c + '\'';
                        }
                    }
                    if(assetObj.Installed_CPU_Quantity__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_CpuQuantity__c == true){
                            whereFields += ' AND Installed_CPU_Quantity__c = ' + '\'' + assetObj.Installed_CPU_Quantity__c + '\'';
                        }
                    }
                    if(assetObj.Installed_Storage_Capacity_GB__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Install_Storage_Capacity__c == true){
                            whereFields += ' AND Installed_Storage_Capacity_GB__c = ' + assetObj.Installed_Storage_Capacity_GB__c;
                        }
                    }
                    if(assetObj.Service_Applied__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Service_Applied__c == true){
                            whereFields += ' AND Service_Applied__c = ' + assetObj.Service_Applied__c;
                        }
                    }
                    if(assetObj.Service_Assigned__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Service_Assigned__c == true){
                            whereFields += ' AND Service_Assigned__c = ' + '\'' + assetObj.Service_Assigned__c + '\'';
                        }
                    }
                    if(assetObj.Caddy__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Caddy__c == true){
                            whereFields += ' AND Caddy__c = ' + assetObj.Caddy__c;
                        }
                    }
                    if(assetObj.Licenses__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Licenses__c == true){
                            whereFields += ' AND Licenses__c = ' + assetObj.Licenses__c;
                        }
                    }
                    if(assetObj.Handset__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_HandSet__c == true){
                            whereFields += ' AND Handset__c = ' + assetObj.Handset__c;
                        }
                    }
                    if(assetObj.Handset__c != null){
                        if(masterItem.Category_Config__r.IsSKUAffecting_Stand__c == true){
                            whereFields += ' AND Stand__c = ' + assetObj.Stand__c;
                        }
                    }
                }
            }
        }
        
        return whereFields;
    }
    
    public static Map<Id, Master_Item_SKU__c> getMasterIdVSMasterSkuMap(Set<Id> masterIds, String skuWhereClause){
        Map<Id, Master_Item_SKU__c> masterIdVsMasterSkuMap = new Map<Id, Master_Item_SKU__c>();
        List<Master_Item_SKU__c> masterSkuList = new List<Master_Item_SKU__c>();
  //Removed Installed_CPU_Model__c
    /*    String query = 'SELECT Id, Caddy__c, Handset__c, Installed_CPU_Model__c,' +
            ' Installed_Memory_GB__c, Installed_Storage_Capacity_GB__c,Installed_CPU_Quantity__c,' + 
            ' Licenses__c, Service_Applied__c, Service_Assigned__c, Master_Item__c FROM Master_Item_SKU__c' + 
            ' WHERE Master_Item__c IN: masterIds';
        */
        String query = 'SELECT Id, Caddy__c, Handset__c, CPU_Model__c,' +
            ' Installed_Memory_GB__c, Installed_Storage_Capacity_GB__c,Installed_CPU_Quantity__c,' + 
            ' Licenses__c, Service_Applied__c, Service_Assigned__c, Master_Item__c FROM Master_Item_SKU__c' + 
            ' WHERE Master_Item__c IN: masterIds';
        
        if(String.isNotEmpty(skuWhereClause)){
            query += skuWhereClause;
        }
        query += ' LIMIT 10000';
        
        masterSkuList = Database.query(query);
        
        for(Master_Item_SKU__c skuItem : masterSkuList){
            masterIdVsMasterSkuMap.put(skuItem.Master_Item__c, skuItem);
        }
        
        return masterIdVsMasterSkuMap;
    }
    
    public static Map<Id, Master_Item__c> getMasterIdVsMasterObjMap(Set<Id> masterIds){
        Map<Id, Master_Item__c> masterIdVsMasterObjMap = new Map<Id, Master_Item__c>();
        
        List<Master_Item__c> masterItemList = [SELECT Id, Category_Config__r.IsSKUAffecting_Installed_Memory_GB__c,
                                               Category_Config__r.IsSKUAffecting_Installed_CPU_Model__c,
                                               Category_Config__r.IsSKUAffecting_Install_Storage_Capacity__c,
                                               Category_Config__r.IsSKUAffecting_Service_Applied__c,
                                               Category_Config__r.IsSKUAffecting_Service_Assigned__c,
                                               Category_Config__r.IsSKUAffecting_Caddy__c,
                                               Category_Config__r.IsSKUAffecting_Licenses__c,
                                               Category_Config__r.IsSKUAffecting_HandSet__c,
                                               Category_Config__r.IsSKUAffecting_Stand__c,
                                               Category_Config__r.IsSKUAffecting_CpuQuantity__c
                                               FROM Master_Item__c
                                               WHERE Id IN: masterIds
                                               AND Category_Config__c != null
                                               LIMIT 50000];
        
        for(Master_Item__c masterItem : masterItemList){
            masterIdVsMasterObjMap.put(masterItem.Id, masterItem);
        }
        
        return masterIdVsMasterObjMap;
    }

}