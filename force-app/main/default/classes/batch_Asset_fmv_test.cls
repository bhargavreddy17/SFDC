@isTest
public class batch_Asset_fmv_test {
    
    
    @istest
    public static void method1(){
    Database.executeBatch(new batch_asset_fmv_settlement(),1);
    }

}