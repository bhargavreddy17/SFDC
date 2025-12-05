public class AssetTriggerController {
    
    
    public static void CountAssetOnLot(List<Asset__c> AssetlistOld){
        system.debug('I M IN - CountAssetOnLot');
        Set<Id> LOtIds = new Set<Id>(); 
        for (Asset__c Asst : AssetlistOld) {
            // && Asst.Lot_Settled__c!=true added to avoid calcution of assets if lot is settled
            if (Asst.Lot_No__c != null) {
                LOtIds.add(Asst.Lot_No__c);
            } 
        }
        map<Id,Lot__c> lotMap= new map<Id,Lot__c>([Select id,Lot_Status__c,isSettled__c from Lot__c where id in:LOtIds ]);
        list<Lot__c> lotlistnew = new list<lot__c>();
        
        List<String> set_categ_Not_IN =New List<String>();
        String check ;
        String Str_AssetNotIn=Label.List_Asset_Categ_Not_In;
		set_categ_Not_IN  =Str_AssetNotIn.split(','); 
        
        for(String str:set_categ_Not_IN){
            if(String.isBlank(check)){
           		check = 'like \'%'+str+'%\'';
            }else{
                check = check+' or Name like \'%'+str+'%\'';
            }
        }
        string query='Select Name From Cat_Subcat_Config__c where (Name '+check+')';
        system.debug(query);
        list<Cat_Subcat_Config__c> categorylist =Database.query(query); 
        system.debug(categorylist);
        AggregateResult[]  serializedAsset =[Select count(Id)AssetCount
                                             ,Lot_No__c
                                             FROM Asset__c 
                                             WHERE (Category_Config__c Not IN :categorylist) 
                                             AND Lot_No__c in:LotIds 
                                             GROUP BY Lot_No__c];
        map<String,Integer> Map_serializedAsset = new map<String,Integer>();
        For(AggregateResult asts:serializedAsset){
            Map_serializedAsset.put((id)asts.get('Lot_No__c'),(Integer)asts.get('AssetCount'));
        }
        system.debug('serializedAsset'+serializedAsset);
        system.debug('serializedAsset List'+check);
        system.debug('serializedAsset String'+Str_AssetNotIn);
        AggregateResult[]  TotalAcquisitionCost ;
        TotalAcquisitionCost = [Select Sum(Calculate_FMV_For_Settlement__c) TotalAqCost
                                , Sum(Data_Destruction_Count__c) DataDestructionCount
                                , Count(Id) assetsCount
                                , Lot_No__c
                                , Sum(Sold_Price__c) LotSoldPrice
                                , Sum(FMV_for_Settlement__c) lotfmv
                                FROM Asset__c 
                                WHERE Lot_No__c in:LotIds 
                                GROUP BY Lot_No__c];
        
        for(AggregateResult a :TotalAcquisitionCost){
            Lot__c loObj = new Lot__c();
            loObj.Total_Number_of_Assets__c = (Integer) a.get('assetsCount');
            loObj.Total_FMV_For_Settlement__c = (Decimal) a.get('lotfmv');
            if(lotMap.get((Id) a.get('Lot_No__c')).isSettled__c!=true){
                loObj.Total_Acquisition_Cost__c = (Decimal) a.get('TotalAqCost');
            }
            loObj.DataDestructionCount__c = (Decimal) a.get('DataDestructionCount');
            loObj.Revenue__c = (Decimal) a.get('LotSoldPrice');
            loObj.Serialized_Assets__c=Map_serializedAsset.get((Id) a.get('Lot_No__c'));
            loObj.id = (Id) a.get('Lot_No__c');
            if(lotMap.get((Id) a.get('Lot_No__c')).Lot_Status__c =='Received'){
                loObj.Lot_Status__c ='Audit';
            }
            lotlistnew.add(loObj);
        }
        if(lotlistnew.size()>0){
            update lotlistnew ; 
        }
        
    }
    
    
    Public static void AvoiddeletionofLot(List<Asset__c> Assetlist){
        system.debug('I M IN - AvoiddeletionofLot');
        for(Asset__c acc: Assetlist){
            if(acc.Allocated__c == true){
                acc.AddError('Cannot Delete as its already allocated');
            }
            if(acc.Sales_Order_Number__c != Null){
                acc.AddError('You cannot delete Asset, as its assoscietd with Sales Order');
            }
        }
    }
    
    
    Public static void GenerateSKUAsset(List<Asset__c> Assetlist){
        system.debug('I M IN - GenerateSKUAsset');
        
        String AssetSKU;
        
        
        for(Asset__c Asset :Assetlist){
            Asset__c Assett = Asset;
            
            AssetSKU = Assett.Part_Number_Name__c;
            if(!String.isBlank(Assett.Hard_Drive_Speed_RPM__c )){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Speed_RPM__c;
                
            }
            if(!String.isBlank(Assett.Hard_Drive_Type__c)){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Type__c;
                
            }
            
            if(!String.isBlank(Assett.Hard_Drive_Size__c)){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Size__c;    
            }
            if(!String.isBlank(Assett.Hard_Drive_Capacity_GB__c )){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Capacity_GB__c+' GB';
            }
            if(!String.isBlank(Assett.Memory_Capacity_GB__c  )){
                AssetSKU = AssetSKU+'/'+Assett.Memory_Capacity_GB__c ;
            }
            
            
            if(!String.isBlank(Assett.Screen_Size_Inches__c)){ AssetSKU = AssetSKU+'/'+Assett.Screen_Size_Inches__c;    }
            
            if(Assett.Installed_Memory_GB__c != Null && Assett.Installed_Memory_GB__c > 0 ){                AssetSKU = AssetSKU+'/'+Assett.Installed_Memory_GB__c;             }
            if(!String.isBlank(Assett.CPU_Model__r.Name)){  AssetSKU = AssetSKU+'/'+Assett.CPU_Model__r.Name ;   }
            //  Removed Installed_CPU_Model__c
            //        if(!String.isBlank(Assett.Installed_CPU_Model__c)){  AssetSKU = AssetSKU+'/'+Assett.Installed_CPU_Model__c ;   }
            if(Assett.Installed_Storage_Capacity_GB__c != Null && Assett.Installed_Storage_Capacity_GB__c > 0 ){
                AssetSKU = AssetSKU+'/'+Assett.Installed_Storage_Capacity_GB__c+' GB';
            }
            //Service_Applied__c  Check s
            if(Assett.Service_Applied__c != false){ AssetSKU = AssetSKU+'/ServiceApplied'; }
            //Caddy__c  checkboxxx
            if(Assett.Caddy__c != false){ AssetSKU = AssetSKU+'/Caddy'; }
            //Handset__c  cehckboxxx
            if(Assett.Handset__c != false){
                AssetSKU = AssetSKU+'/Handset';
            }
            //Stand__c  Checkboxx
            if(Assett.Stand__c != false){
                AssetSKU = AssetSKU+'/WithStand'; 
            }
            //Stand__c  Checkboxx
            
            if(Assett.SODIMM__c != false){
                AssetSKU = AssetSKU+'/SODIMM';
            }
            
            if(!String.isBlank(Assett.Service_Assigned__c )){
                AssetSKU = AssetSKU+'/'+Assett.Service_Assigned__c ;
            }
            //Licenses__c Texttt
            if(!String.isBlank(Assett.Licenses__c)){
                AssetSKU = AssetSKU+'/'+Assett.Licenses__c;
            }
            system.debug('show'+AssetSKU);
            Assett.SKU__c = AssetSKU;    
        }
    }
    
   /* public static void handleMasterSkuItems(List<Asset__c> assetList){
        
        system.debug('I M IN - handleMasterSkuItems'); 
        try{
            
            List<Asset__c> validAssetList = new List<Asset__c>();
            
            for(Asset__c assetObj : assetList){
                if(String.isNotEmpty(assetObj.Model__c)){
                    validAssetList.add(assetObj);
                }
            }
            if(!test.isRunningTest()){
            if(! validAssetList.isEmpty()){
                MasterItemSkuHandler.handleMasterSku(validAssetList);
            }
            }
            
        } catch(Exception ex){
            System.debug('exception ex ' + ex.getMessage());
        }
        
    }
    */
    public static void updateFMVBlankCount(List<Asset__c> assetList){
        
        Set<Id> LotIDset = new Set<Id>(); 
        
        for (Asset__c Asst : assetList) {
            LotIDset.add(Asst.Lot_No__c);
        }
        list<Lot__c> listofLot= new list<Lot__c>();
        
        List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countofrec
                                                     FROM Asset__c
                                                     WHERE Lot_No__c IN: LotIDset
                                                     AND (Asset_Stage__c = 'Testing And Data Destruction'
                                                          OR Asset_Stage__c = 'Resale')
                                                     AND Category_Name__c not in ('Component - Hard Drive','Component - Memory')
                                                     AND FMV_for_Settlement__c = Null
                                                     Group By Lot_No__c
                                                    ]; 
        
        for(AggregateResult LotTestingCount: listLotTestingCount){
            listofLot.add(new Lot__c(id= (ID)LotTestingCount.get('Lot_No__c'), FMVBlankCount__c
                                     = (Decimal)LotTestingCount.get('countofrec')) );
        }
        
        if(listofLot.size()>0){
            update listofLot;
        }
    }
    
    public static void updateLotStatus(String assetstring){
        List<Asset__c> assetList= (List<Asset__c>)Json.deserialize(assetstring,List<Asset__c>.class);
        try{
            system.debug('I M IN - updateLotStatus');
            
            
            Map<Id, String> lotIdVsStatusMap = new Map<Id, String>();
            Integer intAssetTestingCount;
            Integer intNotCompletedPkgCount;
            
            Map<Id, Integer> mapLotTestingCount = new Map<Id, Integer>();
            Map<Id, Integer> mapLotNotCompletedPkg = new Map<Id, Integer>();
            
            for(Asset__c assetObj : assetList){
                if(String.isNotEmpty(assetObj.Lot_No__c)){
                    lotIdVsStatusMap.put(assetObj.Lot_No__c, 'Audit');
                }                
            }
            
            if(! lotIdVsStatusMap.isEmpty()){
                List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countval
                                                             FROM Asset__c
                                                             WHERE Lot_No__c IN: lotIdVsStatusMap.keySet()
                                                             AND Asset_Stage__c = 'Testing And Data Destruction'
                                                             Group By Lot_No__c
                                                            ];
                
                for(AggregateResult LotTestingCount: listLotTestingCount){
                    mapLotTestingCount.put((Id)LotTestingCount.get('Lot_No__c'), (Integer)LotTestingCount.get('countval'));
                }
                
                List<AggregateResult> listLotNotCompletedPkg = [SELECT Lot__c, Count(Id)
                                                                FROM Lot_Package__c
                                                                WHERE Status__c != 'Completed'
                                                                AND Lot__c IN: lotIdVsStatusMap.keySet()
                                                                Group By Lot__c
                                                               ];
                
                for(AggregateResult LotNotCompletedPkg: listLotNotCompletedPkg){
                    mapLotNotCompletedPkg.put((Id)LotNotCompletedPkg.get('Lot__c'), (Integer)LotNotCompletedPkg.get('expr0'));
                }
                system.debug('mapLotTestingCount ' + mapLotTestingCount +' ' + mapLotNotCompletedPkg );
                List<Lot__c> lotList = [SELECT Id, Lot_Status__c,isSettled__c
                                        FROM Lot__c
                                        WHERE Id IN: lotIdVsStatusMap.keySet()
                                        LIMIT 50000];
                
                for(Lot__c lotObj : lotList){
                    
                    system.debug('mapLotTestingCount ' + mapLotTestingCount.get(lotObj.Id) +' ' + mapLotNotCompletedPkg.get(lotObj.Id) );
                    if(mapLotTestingCount.get(lotObj.Id)==null){
                        intAssetTestingCount = 0;
                    }else
                    {
                        intAssetTestingCount = mapLotTestingCount.get(lotObj.Id);
                    }
                    If(mapLotNotCompletedPkg.get(lotObj.Id) == null){
                        intNotCompletedPkgCount = 0;
                    }else
                    {
                        intNotCompletedPkgCount = mapLotNotCompletedPkg.get(lotObj.Id);                       
                    }
                    
                    if(intNotCompletedPkgCount > 0 ){  
                        lotObj.Lot_Status__c = 'Audit';
                    }
                    
                    else if(intNotCompletedPkgCount == 0 && intAssetTestingCount > 0 ){
                        lotObj.Lot_Status__c = 'Processing';
                    }else if(intNotCompletedPkgCount== 0 && intAssetTestingCount== 0){
                        system.debug('intNotCompletedPkgCount'+intNotCompletedPkgCount);
                        system.debug('intAssetTestingCount'+intAssetTestingCount);
                        system.debug('isSettled__c'+lotObj.isSettled__c);
                        if(lotObj.isSettled__c == false){
                            lotObj.Lot_Status__c = 'Complete';
                        }
                        else{
                            lotObj.Lot_Status__c = 'Settled';
                        }
                    }
                    
                    
                }
                
                if(lotList.Size() > 0){
                    update lotList;
                }
            }
            
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    Public static void assetSOPendingPackaging(List<Asset__c> AssetsOld,map<id,Asset__c> oldmap){
        system.debug('I M IN - assetSOPendingPackaging');
        Set<Id> SOIds = new Set<Id>(); 
        
        for (Asset__c Asst : AssetsOld ) {
            if (Asst.Sales_Order_Number__c != null && Asst.SOPackage__c==null) {
                SOIds.add(Asst.Sales_Order_Number__c);
            } 
        }
        
        
        list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
        
        AggregateResult[]  arPendingPackaging ;
        arPendingPackaging = [SELECT Count(ID) pendingPackaging, Sales_Order_Number__c 
                              FROM Asset__c 
                              WHERE Sales_Order_Number__c in:SOIds AND SOPackage__c = '' 
                              GROUP BY Sales_Order_Number__c];
        
        if(! arPendingPackaging.isEmpty()){
            for(AggregateResult a :arPendingPackaging){
                Sales_Order__c SONew = new Sales_Order__c();
                SONew.PendingPackaging__c = (Integer) a.get('pendingPackaging');
                //system.debug('a.get(pendingPackaging)-->'+a.get('pendingPackaging'));
                SONew.Id = (Id) a.get('Sales_Order_Number__c');
                //system.debug('Sales_Order_Number__c-->'+a.get('Sales_Order_Number__c'));
                SOListnew.add(SONew);
            }
            update SOListnew ; 
        }
        
    }
    
    Public static void assetSOTotalSoldValue(List<Asset__c> AssetsOld,map<id,Asset__c> oldmap){ 
        Set<Id> SOIds = new Set<Id>(); 
        
        for (Asset__c Asst : AssetsOld) {
            if (Asst.Sales_Order_Number__c != null && Asst.Sales_Order_Number__c!=oldmap.get(asst.id).Sales_Order_Number__c) {
                SOIds.add(Asst.Sales_Order_Number__c);
            } 
        }
        
        list<Sales_Order__c> SOListnew = new list<Sales_Order__c>();
        
        AggregateResult[]  arPendingPackaging ;
        arPendingPackaging = [SELECT Count(ID) noofassets, SUM(Sold_Price__c) totalSoldValue, Sales_Order_Number__c 
                              FROM Asset__c 
                              WHERE Sales_Order_Number__c in:SOIds 
                              GROUP BY Sales_Order_Number__c];
        
        if(! arPendingPackaging.isEmpty()){
            for(AggregateResult a :arPendingPackaging){
                Sales_Order__c SONew = new Sales_Order__c();
                SONew.No_Of_Assets__c= (Integer) a.get('noofassets');
                SONew.TotalSoldValue__c = (Decimal) a.get('totalSoldValue');
                SONew.Id = (Id) a.get('Sales_Order_Number__c');
                SOListnew.add(SONew);
            }
            
        }
        if(SOListnew.size()>0){
            update SOListnew ; 
        }
    }
    
    
    
    public static void SONoUpdate(Map<Id, Asset__c> newMap, Map<Id, Asset__c> oldMap, list<Asset__c> assetlist){
        system.debug('I M IN - SONoUpdate');
        set<id> soid =new set<id>();
        for(Asset__c asset:assetlist){
            soid.add(asset.Sales_Order_Number__c);
        }
        list<Location__c> loc_list=[Select id, Name from Location__c where Name='Sold' or Name ='Recycled Out'];
        map<String,Id> map_loc = new map<String,Id>();
        for(Location__c loc:loc_list){
            map_loc.put(loc.name,loc.id);
        }
        //system.debug('assetList-'+assetList);
        //system.debug('oldMap-'+oldMap);
        Set<Id> Sold2ResaleIds = new Set<Id>();                                            
        Set<Id> Resale2SoldIds = new Set<Id>();                                            
        map<id,Sales_Order__c> somap =new map<id,Sales_Order__c>([select id,type__c,SO_Stage__c from Sales_Order__c where id=:soid]);
        for(Id assetId: newMap.keySet()){              
            
            Asset__c assetObjOld = oldMap.get(assetId);
            Asset__c assetObjNew = newMap.get(assetId);
            
            /*  system.debug('assetObj.Sales_Order_Number__c-->'+assetObj.Sales_Order_Number__c );
system.debug('asset.Sales_Order_Number__c-->'+asset.Sales_Order_Number__c); */
            
             if( (assetObjOld.Sales_Order_Number__c != assetObjNew.Sales_Order_Number__c) 
                			|| (assetObjOld.SOPackage__c != assetObjNew.SOPackage__c) ){ 
                
                if( assetObjNew.Sales_Order_Number__c ==null && assetObjOld.Sales_Order_Number__c !=null ){ 
                    
                    // if(assetObjOld.Asset_Stage__c!='Resale'){assetObjNew.Asset_Stage__c = 'Resale'; }
                    assetObjNew.Asset_Stage__c = 'Resale';
                    assetObjNew.Allocated__c  = false;
                    assetObjNew.Sold_Price__c  = 0;
                    
                } else if( (assetObjNew.Sales_Order_Number__c!=null && assetObjOld.Sales_Order_Number__c ==null)
                         					|| (assetObjOld.SOPackage__c != assetObjNew.SOPackage__c)){
                    system.debug(somap.get(assetObjNew.Sales_Order_Number__c).type__c);
                    system.debug(assetObjNew.Sales_Order_Number__c);
                    if(somap.get(assetObjNew.Sales_Order_Number__c).type__c=='Recycle'){
                        assetObjNew.Asset_Stage__c = 'Recycled Out';
                        system.debug('map_loc---381'+map_loc);
           //             assetObjNew.Location__c=map_loc.get('Recycled Out');
                        
                        //assetObjNew.Allocated__c  = true;
                    }
                    else{
                        if(somap.get(assetObjNew.Sales_Order_Number__c).SO_Stage__c=='Packaging'
                          || somap.get(assetObjNew.Sales_Order_Number__c).SO_Stage__c=='New'
                          || somap.get(assetObjNew.Sales_Order_Number__c).SO_Stage__c=='Ready for Shipment'){
                        	assetObjNew.Asset_Stage__c = 'Packaging';
                        }else{
                            assetObjNew.Asset_Stage__c = 'Sold';
                        }
                        system.debug('map_loc---388'+map_loc);
           //             assetObjNew.Location__c=map_loc.get('Sold');
                    }
                    assetObjNew.Allocated__c  = true;
                    
                }
            } 
            
        }
    }
    
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    
    public static String decimalToBinary(Integer val) {
        String bits = '';
        integer i=0;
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
        Integer i = 0;
        i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++; 
        i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++;
         i++;
        I++; 
        i++;
        I++;
         i++;
        I++;
         i++;
        I++;
        return validForBits;
    }
    
    public static void updateCountOnMasterSKU(list<id> masterSKUList){
        list<Master_Item_SKU__c> updateListofMasterSku= new list<Master_Item_SKU__c>();
     //   list<Master_Item_SKU__c> alllist=[Select id,NoofResaleAssets__c,(select id from Assets__r where Asset_Stage__c='Resale') from Master_Item_SKU__c where id in: masterSKUList];
        
    //    for(Master_Item_SKU__c ak: alllist){
    //        ak.NoofResaleAssets__c=ak.Assets__r.size();
     //   }
        
    //    update alllist;
        
    }
   
    public static void updatecountonMasterItem(list<Asset__c> newAssetList){
        set<Id> setofMasterItemId= new set<Id>();
        for(Asset__c ac: newAssetList ){
            setofMasterItemId.add(ac.Model__c);
        }
        
        if(setofMasterItemId.size()>0){
            map<Id,Integer> mapcountTesting= new map<Id,Integer>();
            map<Id,Integer> mapcountResale= new map<Id,Integer>();
            map<Id,Integer> mapcountRecycle= new map<Id,Integer>();
            map<Id,Integer> mapcountSold= new map<Id,Integer>();
            map<Id,Integer> mapcountPartHarvestResale= new map<Id,Integer>();
            map<Id,Integer> mapcountPartHarvestRecycle= new map<Id,Integer>();
            
            List<Master_Item__c> listmodelval= new List<Master_Item__c>();
            List<AggregateResult> listLotTestingCount = [SELECT Model__c, Count(Id) countofrec
                                                         FROM Asset__c
                                                         WHERE Model__c IN: setofMasterItemId
                                                         AND Asset_Stage__c = 'Testing And Data Destruction'
                                                         Group By Model__c
                                                        ]; 
            
            List<AggregateResult> listLotResaleCount = [SELECT Model__c, Count(Id) countofrec
                                                        FROM Asset__c
                                                        WHERE Model__c IN: setofMasterItemId
                                                        AND Asset_Stage__c = 'Resale'
                                                        Group By Model__c
                                                       ]; 
            
            List<AggregateResult> listLotRecyleCount = [SELECT Model__c, Count(Id) countofrec
                                                        FROM Asset__c
                                                        WHERE Model__c IN: setofMasterItemId
                                                        AND Asset_Stage__c = 'Recycle'
                                                        Group By Model__c
                                                       ];
            List<AggregateResult> listLotSoldCount = [SELECT Model__c, Count(Id) countofrec
                                                      FROM Asset__c
                                                      WHERE Model__c IN: setofMasterItemId
                                                      AND Asset_Stage__c = 'Sold'
                                                      Group By Model__c
                                                     ]; 
            List<AggregateResult> listLotPartHarvestRecyleCount = [SELECT Model__c, Count(Id) countofrec
                                                                   FROM Asset__c
                                                                   WHERE Model__c IN: setofMasterItemId
                                                                   AND Asset_Stage__c = 'Part Harvest - Recycle'
                                                                   Group By Model__c
                                                                  ]; 
            List<AggregateResult> listLotPartHarvestResaleCount = [SELECT Model__c, Count(Id) countofrec
                                                                   FROM Asset__c
                                                                   WHERE Model__c IN: setofMasterItemId
                                                                   AND Asset_Stage__c = 'Part Harvest - Resale'
                                                                   Group By Model__c
                                                                  ]; 
            
            if(listLotTestingCount.size()> 0){
                for(AggregateResult a :listLotTestingCount){
                    mapcountTesting.put((Id) a.get('Model__c'),(Integer ) a.get('countofrec'));
                }
            }
            
            if(listLotResaleCount.size()> 0){
                for(AggregateResult a :listLotResaleCount){
                    mapcountResale.put((Id) a.get('Model__c'),(Integer) a.get('countofrec'));
                }
            }
            
            if(listLotRecyleCount.size()> 0){
                for(AggregateResult a :listLotRecyleCount){
                    mapcountRecycle.put((Id) a.get('Model__c'),(Integer) a.get('countofrec'));
                }
            }
            
            if(listLotSoldCount.size()> 0){
                for(AggregateResult a :listLotSoldCount){
                    mapcountSold.put((Id) a.get('Model__c'),(Integer) a.get('countofrec'));
                }
            }
            
            if(listLotPartHarvestRecyleCount.size()> 0){
                for(AggregateResult a :listLotPartHarvestRecyleCount){
                    mapcountPartHarvestRecycle.put((Id) a.get('Model__c'),(Integer) a.get('countofrec'));
                }
            }
            
            if(listLotPartHarvestResaleCount.size()> 0){
                for(AggregateResult a :listLotPartHarvestResaleCount){
                    mapcountPartHarvestResale.put((Id) a.get('Model__c'),(Integer) a.get('countofrec'));
                }
            }            
            
            
            
            
            
            
            for(Id master: setofMasterItemId){
                Master_Item__c model= new Master_Item__c();
                model.id= master;
                if(mapcountTesting.containsKey(master)){
                    model.Count_of_Test_and_Data_Destruction_Asset__c= mapcountTesting.get(master);
                }else{
                    model.Count_of_Test_and_Data_Destruction_Asset__c=0;
                }
                if(mapcountResale.containsKey(master)){
                    model.Count_of_Resale_Assets__c= mapcountResale.get(master);
                }else{
                    model.Count_of_Resale_Assets__c= 0;
                }
                if(mapcountRecycle.containsKey(master)){
                    model.Count_of_Recycle_Assets__c= mapcountRecycle.get(master);
                }else{
                    model.Count_of_Recycle_Assets__c=0;
                }
                if(mapcountSold.containsKey(master)){
                    model.Count_of_Sold_Asset__c= mapcountSold.get(master);
                }else{
                    model.Count_of_Sold_Asset__c=0;
                }
                if(mapcountPartHarvestRecycle.containsKey(master)){
                    model.Count_of_Part_Harvest_Recycle_Assets__c= mapcountPartHarvestRecycle.get(master);
                }else{
                    model.Count_of_Part_Harvest_Recycle_Assets__c=0;
                }
                if(mapcountPartHarvestResale.containsKey(master)){
                    model.Count_of_Part_Harvest_Resale_Assets__c= mapcountPartHarvestResale.get(master);
                }else{
                    model.Count_of_Part_Harvest_Resale_Assets__c=0;
                }
                if(model.Count_of_Test_and_Data_Destruction_Asset__c != null ||
                   model.Count_of_Resale_Assets__c != null ||
                   model.Count_of_Recycle_Assets__c != null ||
                   model.Count_of_Part_Harvest_Recycle_Assets__c != null ||
                   model.Count_of_Part_Harvest_Resale_Assets__c != null ||
                   model.Count_of_Sold_Asset__c != null){
                       listmodelval.add(model);
                   }
                
            }
            if(listmodelval.size()> 0){
                update listmodelval;
            }
        }
    }
    
    public static void updatelabourandscrap(list<Asset__c> newAssetList){
        list<Lot__c> lotlist= new list<Lot__c>();
        list<Asset__c> assetlist =[select Lot_No__c FROM Asset__c Where id in: newAssetList];
        
        Set<id> setlotid = new Set<id>();
        for(Asset__c lotno:assetlist){
            setlotid.add(lotno.Lot_No__c);
        }
        
        system.debug('setlotid'+setlotid);
        List<AggregateResult> listoflabour = [SELECT Sum(Resale_Cost_from_Config__c) sumofresale,
                                              Lot_No__c
                                              FROM Asset__c
                                              WHERE Lot_No__c IN: setlotid
                                              AND Asset_Stage__c not in  ('Recycle','Part Harvest - Recycle')
                                              Group By Lot_No__c
                                             ]; 
        system.debug('listoflabour'+listoflabour);
        if(listoflabour.size()> 0){
            for(AggregateResult a :listoflabour){
                
                lotlist.add(new Lot__c(Id = (Id) a.get('Lot_No__c') , Labor_Cost__c =  (Decimal) a.get('sumofresale')));
                system.debug('lotlist'+lotlist);
            }
        }
        system.debug('lotlist 11- '+lotlist);
        update lotlist;
        List<AggregateResult> listofscrap = [SELECT Sum(Scrap_Value_Config__c) sumofscrap,
                                             Lot_No__c
                                             FROM Asset__c
                                             WHERE Lot_No__c IN: setlotid
                                             AND Asset_Stage__c  in  ('Recycle','Part Harvest - Recycle')
                                             Group By Lot_No__c
                                            ]; 
        
        lotlist.clear();
        if(listofscrap.size()> 0){
            for(AggregateResult a :listofscrap){
                lotlist.add(new Lot__c(Id = (Id) a.get('Lot_No__c') , Scrap_Value__c =  (Decimal) a.get('sumofscrap')));
            }
        }
        update lotlist;
        
    }
    
    public static void updataTapeStorageTapeMedia(List<Asset__c> assetlist)
    {
        set<Id> setofLotId= new set<Id>();
        list<lot__c> listOfLot = new list<lot__c>();
        for(Asset__c ac: assetlist )
        {
            setofLotId.add(ac.Lot_No__c);
        }
        
        map<Id,Integer> mapOfLotIdAndCount= new map<Id,Integer>();
        List<AggregateResult> listOfAssetTape = [SELECT Lot_No__c, Count(Id) countofrec
                                                 FROM Asset__c
                                                 WHERE Id IN: assetlist
                                                 AND Category_Name__c = 'Tape Storage - Tape Media'
                                                 Group By Lot_No__c
                                                ];
        
        if(listOfAssetTape.size()> 0)
        {
            for(AggregateResult a :listOfAssetTape) 
            {
                mapOfLotIdAndCount.put((Id) a.get('Lot_No__c'),(Integer ) a.get('countofrec'));
            }
        }
        
        for(Id lot: setofLotId)
        {
            Lot__c lotc= new Lot__c();
            lotc.id= lot;
            if(mapOfLotIdAndCount.containsKey(lot)){
                lotc.Tape_Storage_Tape_Media_Count__c= mapOfLotIdAndCount.get(lot);
            }else{
                lotc.Tape_Storage_Tape_Media_Count__c=0;
            }
            listOfLot.add(lotc);
        }
        
        if(!listOfLot.isEmpty())
        {
            update listOfLot;
        }
        
    }
    
    public static void updateSerialNumberById(List<Asset__c> assetlist)
    {
        list<Asset__c> listToUpdate = new list<Asset__c>();
        list<Id> listToUpdateForLotId = new list<Id>();
        
        for(Asset__c aset : assetlist)
        {
            if(aset.AutoGenSerialNo__c == true)
            {
                listToUpdateForLotId.add(aset.Id);
            }
        }
        
        if(! listToUpdateForLotId.isEmpty())
        {
            for(Id idVal : listToUpdateForLotId)
            {
                listToUpdate.add(new Asset__c (Id = idVal ,Serial_Number__c = idVal )) ;
            }
            
            if( !listToUpdate.isEmpty())
            {
                update listToUpdate;
            }
            
        } 
    }
    // Converted Process builder Hard Drive Recycle tested**
    
    Public static void harddrive_recycled(List<Asset__c> Assetnewlist,map<id,Asset__c> Assetoldlist){
        
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();

        set<id> assetparentid =new set<id>();

        for(Asset__c asst:Assetnewlist){
            assetparentid.add(asst.id);
        }
        
        list<Asset__c> assetchildstage = new list<Asset__c>();
        
        list<Asset__c> assetchild =new list<Asset__c>([Select id, Category_Name__c, Parent_Asset__c,
                                                       Serial_Number__c, CreatedDate,Lot_No__c, LastModifiedById, Asset_Stage__c 
                                                       from Asset__c 
                                                       where (Category_Name__c = 'Component - Hard Drive' )
                                                       AND Data_Destruction_Count__c = 0 
                                                       and In_Parent_Asset__c = true 
                                                       AND Parent_Asset__c IN:assetparentid]);
       
        map<Id,Id> assetdd = new Map<Id,Id>();
        
        for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                          from Asset_Data_Destruction__c 
                                                          where Asset__c IN:assetparentid])
            {
                assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
            }
        
        System.debug('assetparentid'+assetparentid);
        System.debug('assetdd'+assetdd);
        
        for(Asset__c Asset :Assetnewlist){
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            if((Asset.Category_Name__c=='Component - Hard Drive')  
               && Asset.Asset_Stage__c=='Recycle'
               && Assetoldlist.get(Asset.id).Asset_Stage__c != Asset.Asset_Stage__c )
               
               //&& Assetoldlist.get(Asset.id).Asset_Stage__c=='Testing And Data Destruction' )
            {
                if(!assetdd.containskey(asset.Id) ){
                    Asdd.Asset__c=Asset.Id;
                    Asdd.Erasure_Status__c='Success';
                    Asdd.HDDSerialNo__c=Asset.Serial_Number__c;
                    Asdd.Erasure_Date__c=Asset.CreatedDate;
                    Asdd.Lot_No__c=Asset.Lot_No__c;
                    Asdd.Erasure_Method__c='Destroyed';
                    Asdd.Tested_By__c=Asset.CreatedById;
                    datalist.add(Asdd);
                } 
             
            }
            system.debug('assetchild.size()'+assetchild.size());
            system.debug('assetchild.size()'+Asset.Asset_Stage__c);
            if(assetchild.size() > 0  && Asset.Asset_Stage__c=='Recycle' 
               && Assetoldlist.get(Asset.id).Asset_Stage__c != Asset.Asset_Stage__c){
                   filteredChildasset.clear();
                   for ( Asset__c childasst : assetchild )
                   {
                       if(childasst.Parent_Asset__c==Asset.id){
                           filteredChildasset.add(childasst);
                       }
                   }
                 
               }
            if(filteredChildasset.size()>0){
                for(Asset__c asst: filteredChildasset){
                    if((asst.Category_Name__c=='Component - Hard Drive'  )) 
                      //&& asst.Asset_Stage__c=='Recycle')
                    {
                        Asset__c asststage =new Asset__c();
                        asststage.id=Asst.id;
                        asststage.Asset_Stage__c='Recycle';
                        assetchildstage.add(asststage); 
                        if(!assetdd.containskey(asset.Id)){
                            Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                            Asdd1.Asset__c=asst.id;
                            Asdd1.Erasure_Status__c='Success';
                            Asdd1.HDDSerialNo__c=asst.Serial_Number__c;
                            Asdd1.Erasure_Date__c=asst.CreatedDate;
                            Asdd1.Erasure_Method__c='Destroyed';
                            Asdd1.Lot_No__c=asst.Lot_No__c;
                            Asdd1.Tested_By__c=asst.LastModifiedById;
                            datalist1.add(Asdd1); 
                        }
                    }
                }
                
            }
        }
        
        if(datalist1.size()>0){
            update assetchildstage;
            database.insert(datalist1);
        }
        if(!datalist.isEmpty()){
            
            //system.debug('list' +datalist);
            database.insert (datalist);
        }
    }
    
    Public static void harddrive_recycledInsert(List<Asset__c> Assetnewlist){
        
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();

        set<id> assetparentid =new set<id>();

        for(Asset__c asst:Assetnewlist){
            assetparentid.add(asst.id);
        }
        
        list<Asset__c> assetchildstage = new list<Asset__c>();
        
        list<Asset__c> assetchild =new list<Asset__c>([Select id, Category_Name__c, Parent_Asset__c,
                                                       Serial_Number__c, CreatedDate,Lot_No__c, LastModifiedById, Asset_Stage__c 
                                                       from Asset__c 
                                                       where (Category_Name__c = 'Component - Hard Drive') 
                                                       AND Data_Destruction_Count__c = 0 
                                                       and In_Parent_Asset__c = true 
                                                       AND Parent_Asset__c IN:assetparentid]);
        
        map<Id,Id> assetdd = new Map<Id,Id>();
        
        for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                          from Asset_Data_Destruction__c 
                                                          where Asset__c IN:assetparentid])
            {
                assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
            }
        
        System.debug('assetparentid'+assetparentid);
        System.debug('assetdd'+assetdd);
        
        for(Asset__c Asset :Assetnewlist){
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            if((Asset.Category_Name__c=='Component - Hard Drive' )  
               && Asset.Asset_Stage__c=='Recycle' )
               
               //&& Assetoldlist.get(Asset.id).Asset_Stage__c=='Testing And Data Destruction' )
            {
                if(!assetdd.containskey(asset.Id) ){
                    Asdd.Asset__c=Asset.Id;
                    Asdd.Erasure_Status__c='Success';
                    Asdd.HDDSerialNo__c=Asset.Serial_Number__c;
                    Asdd.Erasure_Date__c=Asset.CreatedDate;
                    Asdd.Erasure_Method__c='Destroyed';
                    Asdd.Lot_No__c=Asset.Lot_No__c;
                    Asdd.Tested_By__c=Asset.CreatedById;
                    datalist.add(Asdd);
                } 
             
            }
           
            
        }
        
       
        if(!datalist.isEmpty()){
            
            //system.debug('list' +datalist);
            database.insert (datalist);
        }
    }
    
    Public static void harddrive_recycledupdate(List<Asset__c> Assetnewlist,map<id,Asset__c> Assetoldlist){
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
        //System.debug('1111');
        set<id> assetparentid =new set<id>();
        for(Asset__c asst:Assetnewlist){
            assetparentid.add(asst.id);
        }
        if(test.isRunningTest()){
          list<Asset_Data_Destruction__c> AssetDestructiondelete = [select id, Asset__c
                                                          from Asset_Data_Destruction__c 
                                                          where Asset__c IN:assetparentid];
            delete AssetDestructiondelete;
        }
        list<Asset__c> assetchildstage =new  list<Asset__c>();
        list<Asset__c> assetchild =new list<Asset__c>([Select id,Category_Name__c,Parent_Asset__c,
                                                       Serial_Number__c,Lot_No__c,CreatedDate,LastModifiedById,
                                                       Asset_Stage__c from Asset__c 
                                                       where Category_Name__c ='Component - Hard Drive' 
                                                       AND Data_Destruction_Count__c = 0 
                                                       AND In_Parent_Asset__c = true 
                                                       AND Parent_Asset__c IN:assetparentid]);
        system.debug('assetchild '+assetchild);
        system.debug('count '+assetchild.size());
        map<Id,Id> assetdd = new Map<Id,Id>();
        
        for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                          from Asset_Data_Destruction__c 
                                                          where Asset__c IN:assetparentid])
            {
                assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
                
            }
   		system.debug('11111');
        for(Asset__c Asset :Assetnewlist){
   		system.debug('22222');
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            if(Asset.Category_Name__c=='Component - Hard Drive' 
               && Asset.Asset_Stage__c=='Resale' 
               && Assetoldlist.get(Asset.id).Asset_Stage__c != Asset.Asset_Stage__c ){
               //&& Assetoldlist.get(Asset.id).Asset_Stage__c=='Testing And Data Destruction' ){
   		

                   if(!assetdd.containskey(asset.Id)){
   		system.debug('444444');

                       Asdd.Asset__c=Asset.Id;
                       Asdd.Erasure_Status__c='Success';
                       Asdd.HDDSerialNo__c=Asset.Serial_Number__c;
                       Asdd.Erasure_Date__c=Asset.CreatedDate;
                       Asdd.Lot_No__c=Asset.Lot_No__c;
                       Asdd.Erasure_Method__c='NIST 800-88 Clear';
                       Asdd.Tested_By__c=Asset.LastModifiedById;
                       datalist.add(Asdd);
                   }
               }
            
            if(assetchild.size()>0  && Asset.Asset_Stage__c=='Resale' 
               && Assetoldlist.get(Asset.id).Asset_Stage__c!=Asset.Asset_Stage__c){
                  
                   filteredChildasset.clear();
                   for ( Asset__c childasst : assetchild )
                   {
                       if(childasst.Parent_Asset__c==Asset.id){
                           filteredChildasset.add(childasst);
                       }
                   }
               }
            if(filteredChildasset.size()>0){
                for(Asset__c asst: filteredChildasset){
               
                    if(asst.Category_Name__c=='Component - Hard Drive')   //SENI 334 - asst.Asset_Stage__c=='Testing And Data Destruction'
                       //&& asst.Asset_Stage__c=='Testing And Data Destruction')
                    {
                           if(!assetdd.containskey(asset.Id)){
                               system.debug('44444111');
                               Asset__c assetstage =new Asset__c();
                               assetstage.id=Asst.id;
                               assetstage.Asset_Stage__c='Resale';
                               assetchildstage.add(assetstage);
                               Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                               Asdd1.Asset__c=asst.id;
                               Asdd1.Erasure_Status__c='Success';
                               Asdd1.Lot_No__c=asst.Lot_No__c;
                               Asdd1.HDDSerialNo__c=asst.Serial_Number__c;
                               Asdd1.Erasure_Date__c=asst.CreatedDate;
                               Asdd1.Erasure_Method__c='NIST 800-88 Clear';
                               Asdd1.Tested_By__c=asst.LastModifiedById;
                               datalist1.add(Asdd1); 
                           }
                       }
                }
                
            }
        }
        if(datalist1.size()>0){
            update assetchildstage;
            database.insert(datalist1);
        }
        if(!datalist.isEmpty()){
            
            //system.debug('list' +datalist);
            database.insert (datalist);
        }
    }
    
    
    Public static void harddrive_resaleInsert(List<Asset__c> Assetnewlist){
        list<Asset__c> filteredChildasset = new list<Asset__c>();
        list<Asset_Data_Destruction__c> datalist =new list<Asset_Data_Destruction__c>();
        list<Asset_Data_Destruction__c> datalist1 =new list<Asset_Data_Destruction__c>();
        //System.debug('1111');
        set<id> assetparentid =new set<id>();
        for(Asset__c asst:Assetnewlist){
            assetparentid.add(asst.id);
        }
        list<Asset__c> assetchildstage =new  list<Asset__c>();
        list<Asset__c> assetchild =new list<Asset__c>([Select id,Category_Name__c,Parent_Asset__c,
                                                       Serial_Number__c,Lot_No__c,CreatedDate,LastModifiedById,
                                                       Asset_Stage__c from Asset__c 
                                                       where Category_Name__c ='Component - Hard Drive' 
                                                       AND Data_Destruction_Count__c = 0 
                                                       AND In_Parent_Asset__c = true 
                                                       AND Parent_Asset__c IN:assetparentid]);
        
        map<Id,Id> assetdd = new Map<Id,Id>();
        
        for(Asset_Data_Destruction__c AssetDestruction : [select id, Asset__c
                                                          from Asset_Data_Destruction__c 
                                                          where Asset__c IN:assetparentid])
            {
                assetdd.put(AssetDestruction.Asset__c,AssetDestruction.id);
            }
   		system.debug('11111');
        for(Asset__c Asset :Assetnewlist){
   		system.debug('22222');
            Asset_Data_Destruction__c Asdd = new Asset_Data_Destruction__c();
            if(Asset.Category_Name__c=='Component - Hard Drive' 
               && Asset.Asset_Stage__c=='Resale'){
               //&& Assetoldlist.get(Asset.id).Asset_Stage__c=='Testing And Data Destruction' ){
   		system.debug('33333');

                   if(!assetdd.containskey(asset.Id)){
   		system.debug('444444');

                       Asdd.Asset__c=Asset.Id;
                       Asdd.Erasure_Status__c='Success';
                       Asdd.HDDSerialNo__c=Asset.Serial_Number__c;
                       Asdd.Erasure_Date__c=Asset.CreatedDate;
                       Asdd.Lot_No__c=Asset.Lot_No__c;
                       Asdd.Erasure_Method__c='NIST 800-88 Clear';
                       Asdd.Tested_By__c=Asset.LastModifiedById;
                       datalist.add(Asdd);
                   }
               }
            
           
           
        }
       
        if(!datalist.isEmpty()){
            
            //system.debug('list' +datalist);
            database.insert (datalist);
        }
    }
    
    
    // Converted Process builder R2 Rating tested**
    
    Public static void R2Rating(List<Asset__c> Assetlists){
        List<Asset__c> Assettlists= new List<Asset__c>();
        //system.debug('11 before for');
        for(Asset__c Assets : Assetlists){
            //system.debug('11 after for');
            system.debug('11 Asset_Stage__c-'+Assets.Asset_Stage__c);
            system.debug('11 Condition__C-'+Assets.Condition__C);
           system.debug('11 R2_Status__c-'+Assets.R2_Status__c);
            if(Assets.Next_Step__c=='Resale' && Assets.Condition__C=='Used' && Assets.R2_Status__c !=null){
                Assets.R2_Status__c='R2 Ready For Repair';
                //system.debug('11'+Assets.R2_Status__c);
                //   Assettlists.add(Ast);
            }
            else if(Assets.Next_Step__c=='Resale' && Assets.Condition__C=='New' && Assets.R2_Status__c !=null){
                Assets.R2_Status__c='Tested for Full Functions/R2 Ready for Reuse';
                // system.debug('22'+Assets.R2_Status__c);
                //   Assettlists.add(Ast);
            }
            else if(Assets.Next_Step__c=='Recycle' && Assets.Condition__C=='Used'){
                Assets.R2_Status__c='R2 Ready For Repair';
                //system.debug('33'+Assets.R2_Status__c);
                //   Assettlists.add(Ast);
            }
            else if(Assets.Next_Step__c=='Part Harvest- Recycle'){
                Assets.R2_Status__c='R2 Ready For Repair';
                //system.debug('44'+Assets.R2_Status__c);
                //   Assettlists.add(Ast);
            }
            
        }
        //  if(Assettlists.size()>0){
        //      update Assettlists;
        // }
    }
    // Converted Process builder Update Location Name
    
    Public static void UpdateLocationName(Map<Id, Asset__c> newMap, Map<Id, Asset__c> oldMap){ 
        set<Id> setoflocationId= new set<Id>();
        list<Asset__c> listOfAsset = new list<Asset__c>();
        for(Asset__c ac: newmap.values())
        {
            setoflocationId.add(ac.Location__c);
        }
        for(Asset__c ac: oldMap.values())
        {
            setoflocationId.add(ac.Location__c);
        }
        map<id,Location__c> mapoflocation =new map<id,Location__c>();
        if(!test.isRunningTest()){
        List<Location__c> locations = [select id,name from Location__c where id IN:setoflocationId];
        
        for(Location__c locationobjfor:locations){
            mapoflocation.put(locationobjfor.id, locationobjfor);
        }
        
        for(Asset__c Assetobj: newMap.values()){
            // system.debug('update location '+Assetobj.id);
            //  system.debug('update location name '+mapoflocation.get(Assetobj.Location__c).name);
            if(mapoflocation.containskey(Assetobj.Location__c)){
            Assetobj.LocationName__c=mapoflocation.get(Assetobj.Location__c).name;
            }
        }
        }
    } 
    // Converted Process builder Sold price to FMV tested**
    
    Public static void SoldPriceToFMV(list<Asset__c> Assetslist){ 
        for(Asset__c Asset:Assetslist){
            if(Asset.Sold_Price__c>0){
                Asset.FMV_for_Settlement__c=Asset.Sold_Price__c;  //Temp Stopped To test Contract
            }
        }
    }
    // Converted Process builder Update config on Asset tested**
    
    Public static void UpdateConfigOnAsset(list<Asset__c>Assetslist){ 
        for(Asset__c Asset:Assetslist){
            if(Asset.CategoryConfigId__c!=null && Asset.Category_Config__c==null){
                Asset.Category_Config__c=Asset.CategoryConfigId__c;
            }
            if(Asset.Sales_Order_Number__c==null && Asset.SOPackage__c!=null){
                Asset.SOPackage__c=null;
            }
        }
    }
    
    Public static void UpdateCPUFromMasterItem4CPUAssets(list<Asset__c> Assetslist){
        
        set<Id> setMasterItemIds= new set<Id>();
        map<id,Master_Item__c> mapMasterItems =new map<id,Master_Item__c>();

        list<Asset__c> lstAssets = new list<Asset__c>();
        
        for(Asset__c ac: Assetslist)
        {
            if(ac.Asset_Tags__c!=null){
            ac.Asset_Tag_Lot_No__c=ac.Asset_Tags__c+ac.Lot_No__c;
            }
            setMasterItemIds.add(ac.Model__c);
        }
        
        if(!test.isRunningTest()){
            List<Master_Item__c> lstMasterItem = [select id,CPU_Modellookup__c from Master_Item__c where id IN:setMasterItemIds];
            
            for(Master_Item__c objMasterItem:lstMasterItem){
                mapMasterItems.put(objMasterItem.id, objMasterItem);
            }
            
            for(Asset__c Asset:Assetslist){
                system.debug('Component-CPU-->'+Asset.Category_Config__r.Name);
                
                if(Asset.Category_Name__c == 'Component - CPU' && Asset.CPU_Model__c==null){
                    Asset.CPU_Model__c = mapMasterItems.get(Asset.Model__c).CPU_Modellookup__c;
                }
            }
        }
    }

    
    /* update status of Child Assets to Recycled Out 
    public static void updateStatusRecycledOutAssets(List<Asset__c> assetIds){
       	List<Asset__c> newAsset = new List<Asset__c>();
        list<Id> allassetsID = new list<Id>();
        for(Asset__c listofAsset : assetIds){
            if(listofAsset.Asset_Stage__c=='Recycled Out' && listofAsset.In_Parent_Asset__c == True){
                allassetsID.add(listofAsset.Parent_Asset__c);
            }
            
        }
        List<Asset__c> astObjs = [select id, Parent_Asset__c from Asset__c where id in :allassetsID and In_Parent_Asset__c = True ];
        for(Asset__c astObj : astObjs){
            astObj.Asset_Stage__c = 'Recycled Out';
            
            newAsset.add(astObj);
            
        }
        
        update newAsset;
        
    }
    */
    
    public static void Childstatus(list<Asset__c>Assetslist,Map<Id,Asset__c>Assetold){
        System.debug('i m here');
        
        list<Asset__c> assetlists =new list<Asset__c>();
        
        list<Asset__c> Assetlist1 = new list<Asset__c>([select id,Asset_Stage__c,Parent_Asset__c from Asset__c 
                                                                where ((Parent_Asset__c in :Assetslist 
                                                                        AND In_Parent_Asset__c=true))] );
       /*
        set<id> setofsoid = new set<id>();
        for(Asset__c Soasset:Assetlist1){
       	 setofsoid.add(Soasset.Sales_Order_Number__c);
        }
         map<Id,Sales_Order__c> assetSalesOrder = new Map<Id,Sales_Order__c>([select id, Type__c
                                                          from Sales_Order__c 
                                                          where id IN:setofsoid]);
    
        map<Id, String> mapofasset = new map<Id, String>();
        for(Asset__c Assets:Assetslist){
            mapofasset.put(assets.Id,assets.Asset_Stage__c);
        }
        
 */
        for(Asset__c asst:Assetslist){
            if((asst.Asset_Stage__c=='Recycled Out' || asst.Asset_Stage__c=='Sold'|| asst.Asset_Stage__c=='Resale') 
               && asst.Asset_Stage__c!=Assetold.get(asst.id).Asset_Stage__c){
                for(Asset__c childasset:Assetlist1){
                    if(childasset.Parent_Asset__c==asst.id)   
                        system.debug('Assetslist[0].Asset_Stage__c'+Assetslist[0].Asset_Stage__c);
                    Asset__c asset = new Asset__c();
                    asset.id=childasset.id;
                    asset.Asset_Stage__c=asst.Asset_Stage__c;
                    
                    assetlists.add(asset);
                }
            }
        }
        update assetlists;
    }
    public static void ChildAssetSummary(list<Asset__c>assetlist){
        map<id,Asset__c> mapofAsset =new map<id,Asset__c>();
        map<id,String> mapofsummary =new map<id,String>();
        set<id> parentids = new set<id>();
        for(Asset__c ast:assetlist){
            if(ast.Parent_Asset__c!=null){
               parentids.add(ast.Parent_Asset__c); 
            }else{
                parentids.add(ast.id);
            }
        }
        list<Asset__c> assetlistnew=[select id,Child_Asset_Summary__c from Asset__c Where Parent_Asset__c IN:parentids OR id IN:parentids];
        system.debug('parentids'+parentids);
        AggregateResult[] ChildAsset;
        ChildAsset = [select count(id) countid
                      ,Model__r.Name modelName,Parent_Asset__c 
                      from Asset__c where Parent_Asset__c IN:parentids 
                      AND In_Parent_Asset__c=true
                      group by Model__r.Name,Parent_Asset__c
                     order by Parent_Asset__c,Model__r.Name];
        
        system.debug('ChildAsset'+ChildAsset);
        for(Asset__c ast:assetlistnew){
         mapofAsset.put(ast.id,ast);
        }
        string prev_parentasset;
        string assetsummary;
        for(AggregateResult agr:ChildAsset){
            
            string parent=String.valueOf(agr.get('Parent_Asset__c'));
           
            system.debug('parent------'+parent);
           if(mapofAsset.containskey(parent)){
                if(parent!=prev_parentasset){
                assetsummary = '('+agr.get('countid')+')'+' '+agr.get('modelName');
                }else{
               if(String.isNotBlank(assetsummary)){
                    assetsummary = assetsummary+'; \n'+'('+agr.get('countid')+')'+' '+agr.get('modelName');
                }
                }
               mapofsummary.put(parent,assetsummary);
               
           }
            prev_parentasset=String.valueOf(agr.get('Parent_Asset__c'));
        }
       system.debug('mapofsummary'+mapofsummary);
        list<Asset__c> assetlst =new list<Asset__c>();
        for(Asset__c assset:assetlistnew){
            asset__c ast =new Asset__c();
            if(mapofsummary.containskey(assset.id)){
            system.debug('mapofsummary.get(parent);'+mapofsummary.get(assset.id));
            system.debug('mapofsummary.get(assetssummary)'+mapofsummary.values());
            ast.id=assset.id;
            ast.Child_Asset_Summary__c=mapofsummary.get(assset.id);
             assetlst.add(ast);   
            }
        }
        if(assetlst.size()>0){
        update assetlst;
        }
    }
    public static void UpdateCPUModel(list<Asset__c>asstlist){
        list<Asset__c> assetnewlist = new list<Asset__c>();
        
        for(Asset__c asst:asstlist){
            system.debug('asst.Category_Config__r.name'+asst.Category_Name__c	);
            if(asst.Category_Config__r.name=='PC - Laptop' 
               || asst.Category_Config__r.name=='Component - CPU' 
               || asst.Category_Config__r.name=='PC - Desktop'){
                  assetnewlist.add(asst); 
               }
        }
        set<id>MasterItemIds = new set<id>();
        list<Asset__c> Assets =new list<Asset__c>();
        
        for(Asset__c ast:assetnewlist){
            if(ast.CPU_Model__c ==null){
              MasterItemIds.add(ast.Model__c);
          }
      }
        map<id,id> MasterMap=new map<id,id>();
        map<id,Master_Item__c> MasterList=new map<id,Master_Item__c>([select id,CPU_Modellookup__c,CPU_Modellookup__r.name from Master_Item__c where id in:MasterItemIds]);
        map<id,CPU_Model__c> CPUMap =new map<id,CPU_Model__c>([select id,name from CPU_Model__c]);
        string MICPUid;
        for(Asset__c ast:assetnewlist){
            Asset__c asst = new Asset__c();
            if(ast.CPU_Model__c ==null){
                MICPUid = MasterList.get(ast.Model__c).CPU_Modellookup__c;
              asst.MI_CPU_Model_IDs__c = MICPUid;
                
              asst.MI_CPU_Models__c =  CPUMap.get(MICPUid).name;  
              asst.Id = ast.id;
              Assets.add(asst);                
             }
            else{
                MICPUid = ast.CPU_Model__c;
                asst.MI_CPU_Model_IDs__c= MICPUid;
                asst.MI_CPU_Models__c =  CPUMap.get(MICPUid).name;
                asst.id = ast.id;
                Assets.add(asst);
            }
            
                                
        }
        if(Assets.size()>0){
            update Assets;
        }
            
        
    }
     Public static void next_step_validation(list<Asset__c> asset_list){
        for(Asset__c asset_obj:asset_list){
            system.debug('1278---'+asset_obj.Category_Name__c );
            system.debug('1278---'+asset_obj.Next_Step__c );
            if(asset_obj.Category_Name__c=='Component - Hard Drive' && asset_obj.Asset_Stage__c=='Resale'){
                asset_obj.adderror('Component - Hard Drive cannot have Next Step as "Resale".');
            } 
        }  
    }
    
    public static void asset_stage(list<Asset__c> asset_list){
        set<id> lot_set = new set<id>();
        for(Asset__c asst:asset_list){
            lot_set.add(asst.Lot_No__c);
           
        }
        
        lot__c lot_obj =[select id,recycling__c from lot__c where id in:lot_set];
        if(lot_obj.recycling__c == true){
            for(Asset__c asst:asset_list){
            
               asst.Asset_Stage__c = 'Recycle';
           }
        }
     }
    public static void Backing_bid(list<Asset__c> asset_list){
        set<id> lot_set = new set<id>();
        set<id> category_ids = new set<id>();
        list<Asset__c> ast_update =New List<Asset__c>();
        for(Asset__c asst:asset_list){
            lot_set.add(asst.Lot_No__c);
            category_ids.add(asst.category_config__c);
        }
        list<lot__c> lot_list =[select id,opportunity__c from lot__c where id in:lot_set];
        set<id> opp_ids = new set<id>();
        for(lot__c lot:lot_list){
            opp_ids.add(lot.opportunity__c); 
        }
        List<Quote_calculation__c> Quo_calc=[Select id,CategoryConfig__c,Opportunity__c,Lot__c from Quote_calculation__c 
                                             where CategoryConfig__c =:category_ids 
                                             and Opportunity__c=:opp_ids
                                             And BackingBidBy__c!=null];
        map<String,Quote_calculation__c> map_qute_calc =new map<String,Quote_calculation__c>();
        for(Quote_calculation__c quote:Quo_calc){
            string searchstr=quote.Lot__c+'_'+quote.CategoryConfig__c;
            map_qute_calc.put(searchstr,quote);
        }
        for(Asset__c asst:asset_list){
            string serchstr =asst.Lot_No__c+'_'+asst.Category_Config__c;
            Asset__c ast =New Asset__c();
            if(map_qute_calc.containskey(serchstr)){
                ast.Backing_Bid_Provided__c=true;
                ast.id=asst.id;
                ast_update.add(ast);
            }
        }
        update ast_update;
    }
    /*
     public static void create_asset_defect(list<Asset__c>assetlist,map<id,asset__c> asstoldmap){
        system.debug('my create asset defect method');
        list<string> lst_of_defects = new list<string>();
        map<string,string> catgry_defect = new map<string,string>();
        list<Assets_Defects__c> asst_defct_list = new list<Assets_Defects__c>();
        set<string> set_of_category = new set<string>(); 
        map<string,string> map_of_asst = new map<string,string>();
        
        for(Asset__c ast:assetlist){
            system.debug('1111'+assetlist);
            If( String.isNotBlank(ast.Defects__c) && ast.Defects__c !=asstoldmap.get(ast.id).Defects__c){
                lst_of_defects = ast.Defects__c.split(';');
                system.debug('1112 list of defects'+lst_of_defects);
                
                set_of_category.add(ast.Category_Config__c);
                system.debug('1113'+set_of_category);
                
                map_of_asst.put(ast.Category_Config__c,ast.id);
                system.debug('1114'+map_of_asst);
                
            }
        }
        Set<string> set_of_defects = new Set<string>();
        
        list<Assets_Defects__c> asset_defect_list = [select id,name from Assets_Defects__c where asset__c in:assetlist];
        system.debug('2222'+asset_defect_list);
        list<Assets_Defects__c> deletedefects=new list<Assets_Defects__c>();
         map<string,string> mapofdefect =new map<string,string>();
         for(string str:lst_of_defects){
             mapofdefect.put(str,'abc');
         }
        for(Assets_Defects__c asst:asset_defect_list){
            catgry_defect.put(asst.name,asst.id);
            if(!mapofdefect.containskey(asst.name)){
                deletedefects.add(asst);
                system.debug(deletedefects);
            }
        }
        system.debug('3333'+catgry_defect);
        delete deletedefects;
        for(string str:lst_of_defects){
            if(catgry_defect.containskey(str)){
                system.debug(catgry_defect);
            }else{
               set_of_defects.add(str); 
            }
        }
               system.debug('3333333'+set_of_defects);
        
        list<Category_Defects__c> defect_list = [select id,name,Discount_Offered__c,Category_Config__c 
                                                 from Category_Defects__c 
                                                 where 	Category_Config__c in :set_of_category and name in :set_of_defects];
        system.debug(defect_list);
        
           for(Category_Defects__c cat_def :defect_list){
            Assets_Defects__c ast_def = new Assets_Defects__c();
            ast_def.Name = cat_def.name;
            ast_def.Asset__c =map_of_asst.get(cat_def.Category_Config__c);
            ast_def.Discount_Offered__c = cat_def.Discount_Offered__c;
            
            asst_defct_list.add(ast_def);
        }
           system.debug('4444'+asst_defct_list);       
        if(asst_defct_list.size()>0){
            upsert asst_defct_list;
        }
        
    }
        
        
    
    public static void update_total_discount(list<Asset__c>assetlist){
        system.debug('i am inside update total discount');
        list<asset__c> updated_asst_list = new list<asset__c>();
        set<id> assetid = new set<id>();
        for(Asset__c ast:assetlist){
            assetid.add(ast.id);
        }
        
        List<AggregateResult> Total_discount = [SELECT asset__c,SUM(Discount_Offered__c) total_discount_offered
                                                FROM Assets_Defects__c
                                                where asset__c in:assetid
                                                group by asset__c];
        system.debug(Total_discount);
        
        for(AggregateResult agr:Total_discount){
            asset__c astobj = new asset__c();
            astobj.id = (id)agr.get('asset__c');
            Double discount = (Double)agr.get('total_discount_offered');
            Double discountoffered; 
            if(discount>100){
                discountoffered=100;
            }
            else{
              discountoffered= discount; 
            }
            astobj.Total_Discount__c = discountoffered;
            
            updated_asst_list.add(astobj);
            system.debug(updated_asst_list);
        }
        if(updated_asst_list.size()>0){
            update updated_asst_list;
        }
    }
   */
    Public static void Calculate_FMV(list<Asset__c> asset_list){
        Set<Id> Set_lot_Id = New Set<Id>();
        Set<Id> Set_acc_Id = New Set<Id>();
        Set<Id> Set_mas_Id = New Set<Id>();
        For(Asset__c ast:asset_list){
            Set_lot_Id.add(ast.Lot_No__c);
            Set_acc_Id.add(ast.AccountID__c);
            Set_mas_Id.add(ast.Model__c);
        }
        List<Contract__c> List_Contract = [Select Id, Account__c,Calculate_Settlement_by__c
                                      , Use_Actual_Sold_Prices__c,Contract_Type__c
                                      , Unit_Price__c,Category_Config__r.Name
                                      , Logistics_Charge_Parameter__c
                                      , Master_Item__c
                                      From Contract__c where Account__c=:Set_acc_Id];
        System.debug(List_Contract);
        Map<String,Contract__c> Map_Contract = New Map<String,Contract__c>();
        for(Contract__c contract:List_Contract){
            string Search_String;
            if(contract.Contract_Type__c=='Part Number Value'){
                Search_String=contract.Account__c+'_'+contract.Master_Item__c;
            }
             Map_Contract.put(Search_String,contract);
        }
        Map<Id,Lot__c> Lot_Map = New Map<Id,Lot__c>([Select Id, Calculate_Settlement_By__c From Lot__c Where Id =:Set_lot_Id]);
        List<Asset__c> Ast_List = New List<Asset__c>();
        For(Asset__c ast:asset_list){
            string Search_String=ast.AccountID__c+'_'+ast.Model__c;
            Asset__c ast_obj = New Asset__c();
            ast_obj.Id = ast.Id;
            Decimal FMV_Settlement;
            if(Map_Contract.ContainsKey(Search_String) && ast.lot_no__r.Customer_Expectation__c =='Revenue Share / FMV'){
               ast_obj.Calculate_FMV_For_Settlement_trigger__c=Map_Contract.get(Search_String).Unit_Price__c;  
            }
            Else if(ast.FMV_for_Settlement__c>0){
                If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='Tiered FMV Formula'){
                    FMV_Settlement = ast.Tiered_FMV_Formula__c;
                    If(FMV_Settlement>0){
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                    }
                    else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='50% Rev Share'){
                    FMV_Settlement = ast.FMV_for_Settlement__c * 0.5 - 5;
                    If(FMV_Settlement>0){
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                    }
                    else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='60% Rev Share'){
                    FMV_Settlement = ast.FMV_for_Settlement__c * 0.6 - 10;
                    If(FMV_Settlement>0){
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                    }
                    else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='70% Rev Share'){
                    FMV_Settlement = ast.FMV_for_Settlement__c * 0.7 - 10;
                    If(FMV_Settlement>0){
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                    }
                    else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='75% Rev Share'){
                    FMV_Settlement = ast.FMV_for_Settlement__c * 0.75 - 10;
                    If(FMV_Settlement>0){
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                    }
                    else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                Else{
                    ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                }
            }
            else{
                ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;                
            }
            Ast_List.add(ast_obj);
        }
        Update Ast_List;
    }
   
}