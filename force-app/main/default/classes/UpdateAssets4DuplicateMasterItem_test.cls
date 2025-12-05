@istest
public class UpdateAssets4DuplicateMasterItem_test {
 Public testmethod static void MINametoUpperCase(){
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id );
        list<Master_Item__c> listofmasteritem = new list<Master_Item__c>();
        listofmasteritem.add(MasterItemObj);
     
     
     
     
     
       
     
     
     
     
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        
        insert configObj;
        
     	Manufacturer__c mnf = new Manufacturer__c();
		mnf.Name='Dell'; 
        insert mnf;
        
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity__c = '512';
        mas.Memory_Capacity__c = '32';
     	mas.Correct_Master_Item__c=MasterItemObj.id;
        
        insert mas;
     
     
        List<Asset__c> assetsList = new List<Asset__c>();
        List<Id> lotId = new List<Id>();
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Lot__c lotObj = TestDataFactory_New.CreateLot(true, 'In-house'
                                                      ,accountObj, contactObj.Id
                                                      , location.Id, accountAddress.Id, false);
        Asset__C assetObj = TestDataFactory_New.CreateAsset(true, mas.id, lotObj.id );
        assetsList.add(assetObj);
     
     
     
		Logistics_Cost_by_Location__c loc= new Logistics_Cost_by_Location__c(Name='US', Vendor__c=accountObj.id, Country__c='US');
        insert loc;
        
        opportunity opp = New opportunity();
        opp.AccountId =accountObj.id;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =contactObj.id;
        opp.StageName='Proposal';
        opp.CloseDate =system.today();
        Opp.Name = 'OppoName';
        
        opp.Pickup_Location__c = loc.Id;
        insert opp;		
     
     
            Quote_Calculation__c QCalc = New Quote_Calculation__c();
            QCalc.Lot__c = lotObj.id;
            QCalc.Master_Item__c = mas.id;
            QCalc.CategoryConfig__c = configObj.id;
            QCalc.Opportunity__c = opp.id;                        
     		insert QCalc;
     
     
     
        UpdateAssets4DuplicateMasterItem.UpdateAssets4DuplicateMasterItem();   
    }
}