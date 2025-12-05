public class data_destruction_trigger_cntrl {
    
    public static void beforeInsert(list<Asset_Data_Destruction__c> data_destruction_newlist, map<id,Asset_Data_Destruction__c> data_destruction_newmap,
                                    list<Asset_Data_Destruction__c> data_destruction_oldlist, map<id,Asset_Data_Destruction__c> data_destruction_oldmap)
    {
        update_tested_by(data_destruction_newlist);
    }
    
    public static void beforeupdate(list<Asset_Data_Destruction__c> data_destruction_newlist, map<id,Asset_Data_Destruction__c> data_destruction_newmap,
                                    list<Asset_Data_Destruction__c> data_destruction_oldlist, map<id,Asset_Data_Destruction__c> data_destruction_oldmap){
        
    }
    
    public static void update_tested_by(list<Asset_Data_Destruction__c> data_destruction_newlist){
        set<id> asset_set = new set<id>();
        list<asset__c> assetlist = new list<asset__c>();
        map<id,asset__c> asset_map = new map<id,asset__c>();
        for(Asset_Data_Destruction__c dd:data_destruction_newlist){
            asset_set.add(dd.Asset__c);
        }
        
        if(!asset_set.isEmpty()){
            assetlist = [select id,name,Processing_Center__c  from asset__c where id in:asset_set];
            for(asset__c ast:assetlist) {
               asset_map.put(ast.id,ast); 
            }
        }
        
        for(Asset_Data_Destruction__c dd:data_destruction_newlist){
            if(asset_map.containskey(dd.Asset__c)){
                if(asset_map.get(dd.Asset__c).Processing_Center__c == 'Arizona'){
                     dd.Tested_By__c = label.travis_bowman_dd;
                }else if(asset_map.get(dd.Asset__c).Processing_Center__c == 'Texas'){
                    dd.Tested_By__c = label.alafi_mohamed_dd;
                }
            }
        }
        
    }

}