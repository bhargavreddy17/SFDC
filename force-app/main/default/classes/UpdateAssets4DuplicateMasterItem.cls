public class UpdateAssets4DuplicateMasterItem {
    Public static void UpdateAssets4DuplicateMasterItem(){
        set<id> masterids = new set<id>();
        list<Master_Item__c> ltofmaster =new list<Master_Item__c>([select id,Correct_Master_Item__c from Master_Item__c where Correct_Master_Item__c!=null]);
        map<id,Master_Item__c> mapofmaster=new map<id,Master_Item__c>([select id,Correct_Master_Item__c from Master_Item__c where Correct_Master_Item__c!=null]);
        if(ltofmaster.size()>0){
            for(Master_Item__c lstids:ltofmaster){
                masterids.add(lstids.id); 
            }
        }
        system.debug(masterids);
        list<Asset__c> lstofasset = [Select id,Model__c from Asset__c where Model__c =: masterids];
        system.debug(lstofasset);
        list<Asset__c> newlistasset =new list<Asset__c>();
        for(Asset__c lstasset:lstofasset){
            
            lstasset.Model__c= mapofmaster.get(lstasset.Model__c).Correct_Master_Item__c;
            newlistasset.add(lstasset);
            system.debug(lstasset.Model__c);
        }
        update newlistasset;
        
        list<Quote_Calculation__c> lstofquote = [Select id,Master_Item__c from Quote_Calculation__c where Master_Item__c =: masterids];
        system.debug(lstofasset);
        list<Quote_Calculation__c> newlistquote =new list<Quote_Calculation__c>();
        for(Quote_Calculation__c lstasset:lstofquote){
            
            lstasset.Master_Item__c= mapofmaster.get(lstasset.Master_Item__c).Correct_Master_Item__c;
            newlistquote.add(lstasset);
            system.debug(lstasset.Master_Item__c);
        }
        update newlistquote;
        
        list<Master_Item_SKU__c> lstofmisku = [Select id,Master_Item__c from Master_Item_SKU__c where Master_Item__c =: masterids];
        system.debug(lstofasset);
        list<Master_Item_SKU__c> newlistmisku =new list<Master_Item_SKU__c>();
        for(Master_Item_SKU__c lstasset:lstofmisku){
            
            lstasset.Master_Item__c= mapofmaster.get(lstasset.Master_Item__c).Correct_Master_Item__c;
            newlistmisku.add(lstasset);
            system.debug(lstasset.Master_Item__c);
        }
        update newlistmisku;
    }
}