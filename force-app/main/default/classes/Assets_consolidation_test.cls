@istest
public class Assets_consolidation_test {
    @istest
    public static void consolidation(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        CPU_Model__c cpu =new CPU_Model__c();
        cpu.name='i5-1000';
        insert cpu;
        Master_Item__c masteritemList = TestDataFactory_New.CreateMasterItem(true,catConfigObj.id);        
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        
        Profile p = [select Id from profile where Name = 'System Administrator'];        
        User userInfo1 = [Select ContactId, Id,lastname,ProfileId from User where ProfileId =: P.Id limit 1];
        RecordType rtypes = [Select Name, Id From RecordType where sObjectType='Lot__c' and isActive=true and Name = 'In-house' limit 1];
        
        Lot__c lotObj = 
                TestDataFactory_New.CreateLot(true, 'In-house'
                                              , accountObj, contactObj.Id
                                              , null, accountAddress.Id, true);
        asset_types__c ast_typ_obj = new asset_types__c();
        ast_typ_obj.Default__c = true;
        insert ast_typ_obj;
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = masteritemList.id;
        ass.Lot_No__c = lotObj.id;
        ass.Category_Config__c=catConfigObj.Id;
        ass.Disposition__c = 'Resale';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'Astfd123457';
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=location.id;
        ass.AutoGenSerialNo__c = true;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd';
        ass.Sales_Order_Number__c = null;      
        
        
        RecursiveTriggerHandler.skip_all_asset_trigger =true;
        insert ass;
        list<lot__c> lotlist = new list<lot__c>();
        lotlist.add(lotObj);
        Assets_consolidation.Lot_calculations(lotlist,lotObj.id,true);
    }
}