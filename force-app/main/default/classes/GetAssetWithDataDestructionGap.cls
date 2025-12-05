public class GetAssetWithDataDestructionGap {
    public static void count_of_assets (){
        //Count_Assets_Data_Destruction cadd= new Count_Assets_Data_Destruction();
        set<id> Lotids = New Set<Id>();
        
        List<Lot__c> lotList = [select id from Lot__c where Lot_Status__c = 'Complete' 
                                and RecordType.Name='In-house'];
            
        for(lot__c objLot:lotList)
        {
        	lotids.add(objLot.Id);
        }
        
        List<AggregateResult> asset_list= [select Lot_No__c
                                          , count(id) countofasset
                                          from Asset__c 
                                          where Lot_No__c IN :lotList 
                                          AND Category_Name__c='Component - Hard Drive'
                                          group by Lot_No__c];
        
        Map<string, Integer> asset_map = new Map<string, Integer>();
        
        for(AggregateResult agr_asset:asset_list){
            asset_map.put((string)agr_asset.get('Lot_No__c'),(Integer)agr_asset.get('countofasset'));
        }
        
        List<AggregateResult> count_of_destruction = [select Asset__r.Lot_No__c
                                                    , count(id) totalDataDestruction
                                                    from Asset_Data_Destruction__c
                                                    where Asset__r.Lot_No__c IN:lotList 
                                                    AND Asset__r.Category_Name__c='Component - Hard Drive' 
                                                    group by Asset__r.Lot_No__c
                                                   ];
        
        Map<string, Integer> DDestruction_map = new Map<string, Integer>();
        
        for(AggregateResult agr_asset:count_of_destruction){
            DDestruction_map.put((string)agr_asset.get('Lot_No__c'),(Integer)agr_asset.get('totalDataDestruction'));
        }
        
        system.debug(count_of_destruction);
        
        list<lot__c> update_lot_list = New list<Lot__c>();
                
        for(Lot__c objlot:lotList){
            lot__c objLotUpdate = new lot__c();
            objLotUpdate.Id = objLot.Id;
            objLotupdate.HDDAssets__c = asset_map.get(objlot.Id);
            objLotUpdate.HDDAssetsDestruction__c = DDestruction_map.get(objlot.Id);
            update_lot_list.add(objLotUpdate);
        }
        
        If(update_lot_list.size()>0)
        {
            update update_lot_list;
        }
        
    }
    
}