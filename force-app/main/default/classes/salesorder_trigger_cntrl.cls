public class salesorder_trigger_cntrl {
    public static void beforeupdate(List<Sales_Order__c> salesorder_newlist,map<id,Sales_Order__c> salesorder_newmap
                                    ,list<Sales_Order__c> salesorder_oldlist,map<id,Sales_Order__c> salesorder_oldmap)
    {
        soldpriceupdate(salesorder_newlist);
       // check_for_salesorder_and_package(salesorder_newlist,salesorder_oldmap);
    }
    public static void beforedelete(List<Sales_Order__c> salesorder_newlist,map<id,Sales_Order__c> salesorder_newmap
                                    ,list<Sales_Order__c> salesorder_oldlist,map<id,Sales_Order__c> salesorder_oldmap)
    {
        PreventSODelete(salesorder_oldlist);
    }
    public static void afterUpdate(List<Sales_Order__c> salesorder_newlist,map<id,Sales_Order__c> salesorder_newmap
                                   ,list<Sales_Order__c> salesorder_oldlist,map<id,Sales_Order__c> salesorder_oldmap)
    {
        update_sopackage_stage(salesorder_newlist);
    }
    
    public static void PreventSODelete(List<Sales_Order__c> salesordersList)
    {
        List<ID> salesorderID = new List<ID>();
        list<Sales_Order_Item__c> SoItemList = new list<Sales_Order_Item__c>();
        list<Asset__c> SOAssetList = new list<Asset__c>();
        list<ID> DeleteSoItemList = new list<ID>();
        List<ID> AssetsIds = new List<ID>();
        List<Asset__c> UpdatedAssetID = new List<Asset__c>();
        
        for(Sales_Order__c So :salesordersList)
        {
            salesorderID.add(So.Id);
            SOAssetList = [Select id from Asset__c where Sales_Order_Number__c =: So.Id and SOPackage__c !=Null ]; 
            if(SOAssetList.Size()>0)
            {
                So.adderror('Cannot delete, Item(s) may be assosciated to package(s) !');    
            }else
            {  
                SOAssetList = [Select id from Asset__c where Sales_Order_Number__c =: So.Id  ];
                for(Asset__c AsetsItem :SOAssetList)
                {
                    Asset__c asstItem = new Asset__c();       
                    asstItem.Sales_Order_Number__c = Null;
                    asstItem.Allocated__c= false;
                    asstItem.Asset_Stage__c= 'Resale';
                    asstItem.Id= AsetsItem.Id;
                    UpdatedAssetID.Add(asstItem);
                }  
            }
            Database.SaveResult [] updateResult = Database.update(UpdatedAssetID, false);
        }  
    }
    
    public static void update_sopackage_stage(List<Sales_Order__c> salesordersList)
    {
        set<id>soIDs = new set<id>();
        map<id,Sales_Order__c> somap = new map<id,Sales_Order__c>();
        list<SO_Package__c> updatedSOpckge = new list<SO_Package__c>();
        for(Sales_Order__c so:salesordersList)
        {
            soIDs.add(so.id); 
            somap.put(so.id,so);
        }        
        for(SO_Package__c sop:[select id,Sales_Order__c 
                               from SO_Package__c
                               where Sales_Order__c in:soIDs])
        {
            SO_Package__c sopObj = new SO_Package__c();
            if(somap.get(sop.Sales_Order__c).SO_Stage__c == 'Shipped')
            {
                sopObj.Package_Stage__c = 'Shipped';
                sopObj.id = sop.id;
                updatedSOpckge.add(sopObj); 
            }  
        }
        if(updatedSOpckge.size()>0)
        {
            update updatedSOpckge;
        }
    }
    
    public static void soldpriceupdate(List<Sales_Order__c> listOFNewSalesOrder)
    {
        list<Sales_Order__c> listOfsalesOrderToBeUpdated =New list<Sales_order__c>();
        set<id> setOfSalesOrder =New set<id>();
        AggregateResult[]  arsoldPrice ;
        map<id,Decimal> mapOfagrSalesOrder = new map<id,Decimal>();
        map<id,integer> mapOfagrNoOfAsset = new map<id,integer>();
        map<id,Decimal> mapOfagrSalesOrderpendingpackage = new map<id,Decimal>();
        for(Sales_order__c currentSalesOrder:listOFNewSalesOrder)
        {
            setOfSalesOrder.add(currentSalesOrder.id);  
        }
        
        for(AggregateResult a :[SELECT Count(ID) pendingPackaging, Sales_Order_Number__c 
                                FROM Asset__c 
                                WHERE Sales_Order_Number__c in:setOfSalesOrder AND SOPackage__c = '' 
                                GROUP BY Sales_Order_Number__c])
        {
            mapOfagrSalesOrderpendingpackage.put((Id) a.get('Sales_Order_Number__c'),(Decimal) a.get('pendingPackaging'));             
        }
        for(AggregateResult a :[SELECT Count(ID) noofassets, SUM(Sold_Price__c) totalSoldValue, Sales_Order_Number__c 
                                FROM Asset__c 
                                WHERE Sales_Order_Number__c in:setOfSalesOrder 
                                GROUP BY Sales_Order_Number__c])
        {
            mapOfagrSalesOrder.put((Id) a.get('Sales_Order_Number__c'),(Decimal) a.get('totalSoldValue'));
            mapOfagrNoOfAsset.put((Id) a.get('Sales_Order_Number__c'),(integer) a.get('noofassets'));
        }
        for(Sales_order__c currentSalesOrder:listOFNewSalesOrder)
        {
            if(currentSalesOrder.Type__c=='Resale')
            {
                currentSalesOrder.TotalSoldValue__c = mapOfagrSalesOrder.get(currentSalesOrder.Id);
            }else if(currentSalesOrder.Type__c=='Recycle')
            {
                Double Total_Scrap_Value=0;
                if(currentSalesOrder.Total_Scrap_Value__c!= null)
                {
                    Total_Scrap_Value =currentSalesOrder.Total_Scrap_Value__c;
                }
                else
                {
                    Total_Scrap_Value =0;
                }
                if(mapOfagrSalesOrder.containsKey(currentSalesOrder.id))
                {
                    currentSalesOrder.TotalSoldValue__c = Total_Scrap_Value + mapOfagrSalesOrder.get(currentSalesOrder.id);
                } 
                else
                {
                    currentSalesOrder.TotalSoldValue__c = Total_Scrap_Value;
                }
            }
            currentSalesOrder.PendingPackaging__c=mapOfagrSalesOrderpendingpackage.get(currentSalesOrder.Id)!=null?mapOfagrSalesOrderpendingpackage.get(currentSalesOrder.Id):0;
            currentSalesOrder.No_Of_Assets__c =mapOfagrNoOfAsset.get(currentSalesOrder.Id);
        }   
    }
  /*  public static void check_for_salesorder_and_package(List<Sales_Order__c> salesorder_newlist,map<id,Sales_Order__c> salesorder_oldmap)
    {
        set<id> set_salesorder_id =new set<id>();
        string asset_list_diff_sopackage='';
        for(Sales_Order__c current_salesorder:salesorder_newlist)
        {
            if(current_salesorder.SO_Stage__c=='Shipped' && salesorder_oldmap.get(current_salesorder.id).SO_Stage__c !=current_salesorder.SO_Stage__c)
            {
                set_salesorder_id.add(current_salesorder.id);
            }
        }
        if(!set_salesorder_id.isEmpty())
        {
            map<id,SO_Package__c> map_sopackage =new map<id,SO_Package__c>([select id,name,Sales_Order__c from SO_Package__c where Sales_Order__c in :set_salesorder_id]);
            for(Asset__c current_asset:[select id,name, SOPackage__c,Sales_Order_Number__c from asset__c where Sales_Order_Number__c in :set_salesorder_id ])
            {
                if(!map_sopackage.containskey(current_asset.SOPackage__c) )
                {
                    asset_list_diff_sopackage+= current_asset.name;
				}
            }
        }
        for(Sales_Order__c current_salesorder:salesorder_newlist)
        {
             current_salesorder.adderror('Sales Order can'+asset_list_diff_sopackage);    
        }
    } */
}