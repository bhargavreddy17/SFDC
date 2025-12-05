@istest
public class DataDestructiveReportVFCntrl_Test {
    Public testmethod static void DataDestructiveReportVFCntrl(){
       qouteIntegrationServiceClass.sentFromQouteIntegration = true;
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
       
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
        ad.Erasure_Method__c = 'Secure Erase';
        ad.Erasure_Status__c = 'Success';
        ad.Tested_By__c = UserInfo.getUserId();
        
        insert ad;
        
        Third_Party_COD__c thirdpartyCOD = new Third_Party_COD__c();
        thirdpartyCOD.Name ='COD123';
        thirdpartyCOD.Destruction_Date__c = Date.today();
        thirdpartyCOD.Erasure_Method__c ='Secure Erase';
        thirdpartyCOD.Erasure_Status__c = 'Success';
        thirdpartyCOD.Lot_No__c = lotObj.Id;
        INSERT thirdpartyCOD;
        
        test.startTest();
        Test.setCurrentPage(Page.DataDestructionReportVfPage); 
        ApexPages.currentPage().getParameters().put('id', lotObj.Id);
       ApexPages.StandardController sc = new ApexPages.standardController(lotObj);
        DataDestructiveReportVFCntrl controller = new DataDestructiveReportVFCntrl(sc);
     test.stopTest();
    }

}