public class shuffle_asset_type_lwc_cntrl {
    
    @AuraEnabled
    public static void call_shuffle_batch_class(){
        batch_shuffle_asset_type be = new batch_shuffle_asset_type();
        database.executeBatch(be,200);
    }

}