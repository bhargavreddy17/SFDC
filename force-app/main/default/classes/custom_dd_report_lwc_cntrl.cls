public class custom_dd_report_lwc_cntrl {
    @AuraEnabled
    public static void get_assets_dd(string loc_id,string pg_name){
        system.debug('id '+loc_id);
        system.debug('pg_name '+pg_name);
        PageReference pdfPage  = new PageReference(pg_name);
        pdfPage = Page.custom_data_destruction_report; 
        
        pdfPage.getParameters().put('loc_id',loc_id);
        pdfPage.setRedirect(true);
        
        
    }
    
    @AuraEnabled
    public static list<location__c> get_default_location_details(id locid){
         String sObjName = '';
        system.debug('locid '+locid);
        list<location__c> loclist = new list<location__c>();
         list<location__c> blank_loclist = new list<location__c>();
        if(locid != null){
            
            sObjName = locid.getSObjectType().getDescribe().getName();
        }
        system.debug('sObjName '+sObjName);
        if(sObjName == 'Location__c'){
           loclist = [select id,name from location__c where id=:locid]; 
            return loclist;
        }else{
            return blank_loclist;
        }
        
    }
}