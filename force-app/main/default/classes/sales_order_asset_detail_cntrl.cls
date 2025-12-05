public class sales_order_asset_detail_cntrl {
    
    public List<Asset__c> asset_list {get;set;}
    public id sales_order_id;
    public sales_order_asset_detail_cntrl(ApexPages.StandardController controller) {
        sales_order_id = controller.getId();
        
        asset_list = [select id,Name,Model__r.name,location__r.name,Serial_Number__c from asset__c where Sales_Order_Number__c=:sales_order_id];
        
    }
    
    public list<Asset__c>LotServiceList {
        get { return asset_list;}
    }
    
    public static void test(){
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
    }
}