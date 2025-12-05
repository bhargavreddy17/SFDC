@istest
public class custom_dd_report_cntrl_test {
    
    
    Public testmethod static void DataDestructiveReportVFCntrl(){
       qouteIntegrationServiceClass.sentFromQouteIntegration = true;
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
       // Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        //Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 

        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, true);
        

        
        Cat_Subcat_Config__c cs =TestDataFactory_New.CreateCatConfig(true);
        Master_Item__c mi = TestDataFactory_New.CreateMasterItem(true,cs.Id);
         asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
        Asset__C ac = TestDataFactory_New.CreateAsset(true , mi.Id,lotObj.Id,cs.id);
        
        Asset_Data_Destruction__c ad = new Asset_Data_Destruction__c();
        ad.Asset__c	= ac.Id;
        ad.HDDSerialNo__c ='567557657';
        insert ad;
        
        //Lot__c lot = Testdatafactory.CreateLot(True);
       /** Lot_Settlement__c lc= new Lot_Settlement__c();
        lc.Lot__c = lot.Id;
        lc.Settlement_Date__c = system.today();
        insert lc;  
        **/
        test.startTest();
        ApexPages.StandardController sc = new ApexPages.standardController(lotObj);
        custom_data_destruction_report_cntrl controller = new custom_data_destruction_report_cntrl(sc);
 //       custom_data_destruction_report_cntrl.AssetDataWrapper asset = new custom_data_destruction_report_cntrl.AssetDataWrapper(ad);
     test.stopTest();
    }

}