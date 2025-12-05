@isTest
public class createAssetLwc_controller_Test {
        @testSetup static void test_data_set_up() {
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        String uniqueUserName0 = 'standarduser0' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName = 'standarduser' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName1 = 'standarduser1' + DateTime.now().getTime() + '@testorg.com';
        String uniqueUserName3 = 'standarduser2' + DateTime.now().getTime() + '@testorg.com';
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        User u1 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing0', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName0,
                           isactive=true);
        User u2 = new User(Alias = 'standt', Email='standarduser@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName,
                           isactive=true);
        User u3 = new User(Alias = 'standt', Email='standarduser1@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing1', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName1,
                           isactive=true);
        User u4 = new User(Alias = 'standt', Email='standarduser0@testorg.com',
                           EmailEncodingKey='UTF-8', LastName='Testing3', LanguageLocaleKey='en_US',
                           LocaleSidKey='en_US', ProfileId = p.Id,
                           TimeZoneSidKey='America/Los_Angeles',
                           UserName=uniqueUserName3,
                           isactive=true);
        
        System.runAs(u1) {
            
            Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
            Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
            Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
            
            Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
            
            Lot__c lotObj2 = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
            
            
        }
        
        System.runAs(u2) {
            account accntobj = [select id from account where name ='Test Account' limit 1];
            lot__c lotObj = [select id from lot__c limit 1]; 
            
            Sales_Order__c SOObj = TestDataFactory_New.CreateSalesOrder(true,accntobj.id);
            SO_Package__c sop = new SO_Package__c();
            sop.Sales_Order__c = SOObj.id;
            sop.Name = 'xyz';
            insert sop;
            Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true);
            Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );  
        }
        test.startTest();
        System.runAs(u3) {
            
            account accntobj = [select id from account where name ='Test Account' limit 1];
            Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
            Cat_Subcat_Config__c category_obj = [select id from Cat_Subcat_Config__c where Category__c = 'PC' AND Subcategory__c = 'Laptop' limit 1];
            lot__c lotObj = [select id from lot__c limit 1];
            asset_types__c ast_typ_obj = new asset_types__c();
            ast_typ_obj.Default__c = true;
            insert ast_typ_obj;
            Asset__c assetObj = TestDataFactory_New.CreateAsset(true, master_item_obj.id,lotObj.id,category_obj.id); 
            //Asset__c assetObj1 = TestDataFactory_New.CreateAsset1(true, master_item_obj.id,lotObj.id,category_obj.id,assetObj.id);
            
            Category_Defects__c catdef_obj = new Category_Defects__c();
            catdef_obj.name = 'Screen';
            catdef_obj.Category_Config__c = category_obj.id; 
            insert catdef_obj;
            test.stopTest();  
        }
        
        System.runAs(u4) {
            asset__c astobj = [select id,Reason_for_change__c,Sales_Order_Number__c from asset__c limit 1];
            Asset_Return__c ast_ret_obj = new Asset_Return__c();
            ast_ret_obj.Asset__c = astobj.id;
            ast_ret_obj.Reason__c = 'Unknown';
            ast_ret_obj.Status__c = 'Unknown';
            ast_ret_obj.Set_Asset_Stage__c='Resale';
     //       ast_ret_obj.Set_Asset_Stage__c = 'Testing And Data Destruction';
            insert ast_ret_obj;
            
            
            CPU_Model__c cpu_obj = new CPU_Model__c();
            cpu_obj.name = 'i7-3540M';
            insert cpu_obj;
            
        }  
        
    }
 
    @isTest
    public static void testmethod1(){
		 test.startTest();
        lot__c lotobj = [select id,recycling__c from lot__c limit 1];
        Lot_Package__c LP = New Lot_Package__c();
            Lp.Status__c = 'Pending';
            LP.Lot__c = lotObj.id;
            insert LP;
        Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        asset__c astobj = [select id,Reason_for_change__c,Lot_Package__c,Sales_Order_Number__c,asset_stage__c from asset__c limit 1];
        
        Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
        location__c location =[select id from location__c limit 1];
        CPU_Model__c cpu_obj = [select id from CPU_Model__c limit 1];
        List<Asset__c> asstlist =new List<Asset__c>();
        asstlist.add(astobj);
        createAssetLwc_Controller.findsubCatconfig(master_item_obj.id);
        createAssetLwc_Controller.findMasterItemAttribute(master_item_obj.id); 
        
        createAssetLwc_Controller.findLotfromLotPackage(Lp.id);  
        createAssetLwc_Controller.getWFHPackageAssets(Lp.id);  
        createAssetLwc_Controller.ParentAssetDetail(astobj.id);  
        createAssetLwc_Controller.isSerialNumberExist(master_item_obj.id,location.id,'As120030');   
        createAssetLwc_Controller.RefreshAssetlist(asstlist);  
        createAssetLwc_Controller.createworkinsConfirmation(LP.id); 
        test.stopTest();
        createAssetLwc_Controller.lotpackage_complete(LP.id);  
        createAssetLwc_Controller.getgrplp(asstlist);  
        createAssetLwc_Controller.updtSerialNumber(asstlist);  
        createAssetLwc_Controller.getPicklistValues('asset__c','Asset_Stage__c');
        
        createAssetLwc_Controller.test_integer();
      }
         
   @isTest
    public static void testmethod2(){
        test.startTest();
         LastNumber__c last=new LastNumber__c();
        last.Type__c ='Bulk Asset';
        last.LastNumber__c=10;
        insert last;
         asset__c astobj = [select id,Reason_for_change__c,Lot_Package__c,Sales_Order_Number__c,asset_stage__c from asset__c limit 1];
         Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
         Master_Item__c master_item_obj = [select id from Master_Item__c limit 1];
        location__c location =[select id from location__c limit 1];
        CPU_Model__c cpu_obj = [select id from CPU_Model__c limit 1];
        List<Asset__c> asstlist =new List<Asset__c>();
        asstlist.add(astobj);
        lot__c lotobj = [select id,recycling__c from lot__c limit 1];
        Lot_Package__c LP = New Lot_Package__c();
            Lp.Status__c = 'Pending';
            LP.Lot__c = lotObj.id;
            insert LP;
        string aststr ='{"Conditionval":"Used","Defects":"Damaged","Caddy":false,"Stand":false,"Handset":false,"asset_tag":"","serialno":"xhvxvb"}';
        string mass =master_item_obj.id;
		string lpp =lp.id;
        string locc=location.id;
        string lott= lotObj.id;
        string cpu =cpu_obj.id;
     //   Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
       // createAssetLwc_Controller.createRecord(aststr,'12',mnf.id,'Resale',mass,LPp,asstlist,1,'',locc,'Sold','4','512','SATA','','10','600','','512',lott,'',cpu_obj.id,false,'',''); 
 
        test.stopTest();
        
    }

    
     public class Asset_wrap {
 		 public String Conditionval {get; set;}
         public Boolean Handset {get; set;}
         public Boolean Caddy {get; set;}
         public String serialno {get; set;}
        }    	
}