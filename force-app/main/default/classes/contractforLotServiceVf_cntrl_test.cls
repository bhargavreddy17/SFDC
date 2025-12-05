@isTest
public class contractforLotServiceVf_cntrl_test {
@isTest
    public static void TestMethod1(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      ,location.Id, accountAddress.Id, true);
        
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        contract__c part_number_conobj = new contract__c();
        part_number_conobj.Account__c = accountObj.id;
        part_number_conobj.Contract_Type__c = 'Part Number Value';
        part_number_conobj.Master_Item__c = MasterItemObj.id;
        part_number_conobj.Unit_Price__c = 10;
        insert part_number_conobj;
        
        contract__c category_config_conobj = new contract__c();
        category_config_conobj.Account__c = accountObj.id;
        category_config_conobj.Contract_Type__c = 'Category Config';
        category_config_conobj.Category_Config__c = catConfigObj.id;
        category_config_conobj.Unit_Price__c = 10;
        insert category_config_conobj;
        
        contract__c category_config_conobj1 = new contract__c();
        category_config_conobj1.Default_Contract__c = true;
        category_config_conobj1.Contract_Type__c = 'Category Config';
        category_config_conobj1.Category_Config__c = catConfigObj.id;
        category_config_conobj1.Unit_Price__c = 10;
        insert category_config_conobj1;
        
        contract__c rev_share_conobj = new contract__c();
        rev_share_conobj.Account__c = accountObj.id;
        rev_share_conobj.Contract_Type__c = 'Revenue Share';
        rev_share_conobj.Calculate_Settlement_by__c = '75% Rev Share';
        //rev_share_conobj.Unit_Price__c = 10;
        insert rev_share_conobj;
        
        contract__c logistics_conobj = new contract__c();
        logistics_conobj.Account__c = accountObj.id;
        logistics_conobj.Contract_Type__c = 'Logistics';
        logistics_conobj.Logistics_Charge_Parameter__c = 'Weight';
        logistics_conobj.Unit_Price__c = 10;
        insert logistics_conobj;

 		ApexPages.StandardController sc = new ApexPages.standardController(accountObj);
        contractforLotServiceVf_cntrl controller = new contractforLotServiceVf_cntrl(sc);
        
      //  contractforLotServiceVf_cntrl.AssetDataWrapper asset = new contractforLotServiceVf_cntrl.AssetDataWrapper(ad);
    }
    
     
}