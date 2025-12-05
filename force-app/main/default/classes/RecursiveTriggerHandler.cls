public class RecursiveTriggerHandler {
    public static Boolean isFirstTime = true;
    public static Boolean is_Asset_Before_Run= true;
    public static Boolean isLot_First_Time = true;
    public static Boolean isLot_First_Time_after_insert = true;
    public static Boolean skipAssetTrigger = true;
    
    public static Boolean skip_all_asset_trigger = Boolean.valueOf(label.skip_all_asset_trigger);
	public static Boolean is_Asset_Before_Insert = true;
    public static Boolean salesorder_methods_only =false;
    public static Set<Id> set_of_new_asset = new Set<Id>();
    public static Boolean is_Asset_After_Insert = true;
    public static Set<Id> set_of_new_asset_after_update = new Set<Id>();
    public static Set<Id> set_of_new_asset_before_update = new Set<Id>();
    
	public static Boolean skip_all_lot_trigger = Boolean.valueOf(label.skip_all_lot_trigger);
    public static Boolean is_lot_before_insert = true;
    public static Set<Id> set_of_new_lot = new Set<Id>();
    public static Boolean is_lot_after_insert = true;
    public static Set<Id> set_of_new_lot_after_update = new Set<Id>();
    public static Set<Id> set_of_new_lot_before_update = new Set<Id>();
    
    public static Set<Id> set_of_new_lot_financial_before_update = new Set<Id>();
    
	public static Boolean skip_all_opportunity_trigger = Boolean.valueOf(label.skip_all_opportunity_trigger);
    public static Boolean is_opportunity_before_insert = true;
    public static Set<Id> set_of_new_opportunity = new Set<Id>();
    public static Boolean is_opportunity_after_insert = true;
    public static Set<Id> set_of_new_opportunity_after_update = new Set<Id>();
    public static Set<Id> set_of_new_opportunity_before_update = new Set<Id>();
    
	public static Boolean skip_all_contact_trigger = Boolean.valueOf(label.skip_all_contact_trigger);
    public static Set<Id> set_of_new_contact = new Set<Id>();
    public static Boolean is_contact_before_insert = true;
    public static Boolean is_contact_after_insert = true;
    public static Set<Id> set_of_new_contact_after_update = new Set<Id>();
    public static Set<Id> set_of_new_contact_before_update = new Set<Id>();
    
	public static Boolean skip_all_account_trigger = Boolean.valueOf(label.skip_all_account_trigger);
    public static Set<Id> set_of_new_account = new Set<Id>();
    public static Boolean is_account_before_insert = true;
    public static Boolean is_account_after_insert = true;
    public static Set<Id> set_of_new_account_after_update = new Set<Id>();
    public static Set<Id> set_of_new_account_before_update = new Set<Id>();
    
    public static Boolean skip_all_masteritem_trigger = Boolean.valueOf(label.skip_all_masteritem_trigger);
    public static Boolean is_masteritem_before_insert = true;
    public static Set<Id> set_of_new_masteritem = new Set<Id>();
    public static Boolean is_masteritem_after_insert = true;
    public static Set<Id> set_of_new_masteritem_after_update = new Set<Id>();
    public static Set<Id> set_of_new_masteritem_before_update = new Set<Id>();
    
    public static Boolean skip_all_salesorder_trigger = Boolean.valueOf(label.skip_all_salesorder_trigger);
    public static Boolean is_salesorder_before_insert = true;
    public static Set<Id> set_of_new_salesorder = new Set<Id>();
    public static Boolean is_salesorder_after_insert = true;
    public static Set<Id> set_of_new_salesorder_after_update = new Set<Id>();
    public static Set<Id> set_of_new_salesorder_before_update = new Set<Id>();
    
    public static Boolean skip_all_data_destruction_trigger = Boolean.valueOf(label.skip_all_dd_trigger);
    public static Boolean data_destruction_before_insert = true;
    public static Set<Id> set_of_new_data_destruction = new Set<Id>();
    public static Boolean is_data_destruction_after_insert = true;
    public static Set<Id> set_of_new_data_destruction_after_update = new Set<Id>();
    public static Set<Id> set_of_new_data_destruction_before_update = new Set<Id>();

    public static Boolean is_sales_bundle_insert = true;
    public static Boolean stop_method = false;

}