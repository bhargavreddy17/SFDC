@isTest
public class GetOpportunityQuoteCalc_Test {
    @isTest(SeeAllData=true) 
    static void CalcMasterPriceHistory(){
        Test.startTest(); 
 		//Development Sandbox
         //List<Master_Item__c> lstPriceHistory=  GetOpportunityQuoteCal.getMasterItemPriceHistory('a1RR0000006lSqQMAU');
         //List<Master_Item__c> lstPriceHistory11=  GetOpportunityQuoteCal.getMasterItemPriceHistory('a1R22000000NjQVEA0');
         //List<Master_Item_SKU__c> lstPriceHistory1=  GetOpportunityQuoteCal.getMISKUPriceHistory('a1jP0000001leO4IAI');
		
        //Production
         List<Master_Item__c> lstPriceHistory=  GetOpportunityQuoteCal.getMasterItemPriceHistory('a1j2E00000CVzLVQA1');
         List<Master_Item__c> lstPriceHistory11=  GetOpportunityQuoteCal.getMasterItemPriceHistory('a1j2E00000E1RN5QAN');
         List<Master_Item_SKU__c> lstPriceHistory1=  GetOpportunityQuoteCal.getMISKUPriceHistory('a1i2E000006sDBAQA2');

        Test.stopTest();

        
        
        
        /*
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Type = 'Upstream';
        insert acc;
        
        Contact con = new Contact();
        con.LastName = 'Test Contact';
        con.AccountId = acc.Id;
        insert con;
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        configObj.Bulk_Add__c = true;
        
        insert configObj;
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = configObj.id;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturer__c = 'Dell';
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        
        mas.QuoteHistoryCount__c = 1;
        mas.QuoteHistoryMaxPrice__c = 200;
        mas.QuoteHistoryMinPrice__c= 200;
        mas.QuoteHistoryAvgPrice__c= 200;
        mas.SO_COUNT_Price__c = 1;
        mas.SO_MAX_Price__c= 200;
        mas.SO_MIN_Price__c= 200;
        mas.SO_AVG_Price__c= 200;
        insert mas;
        
        Sales_Order__c Soo = New Sales_Order__c();
        Soo.SODate__c = System.today();
        soo.Account__c = acc.Id;
        insert Soo;
        
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Priority__c = 'High';
        insert lot;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
       
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = mas.Id;
        ass.Lot_No__c = lot.Id;
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Audit';
        ass.Sub_Category__c = 'Desktop';
        insert ass;
        
        SO_Package__c SOP = New SO_Package__c();
        SOP.name = 'Abs';
        SOP.Sales_Order__c=Soo.ID;
        insert SOP;
        
        Sales_Order_Item__c SOI = new Sales_Order_Item__c();
        SOI.Sales_Order__c= Soo.ID;
        SOI.Item__c = ass.Id;
        SOI.Lot_Number__c= Lot.Id;
        SOI.Price__c = 200;
        SOI.Quantity__c = 123;
        SOI.SO_Package__c =SOP.ID;
        SOI.Master_Item_Lookup__c = mas.id;
        insert SOI;
        
        
        
        Opportunity Oppo = new Opportunity();
        Oppo.Name = 'Oppo Test';
        Oppo.AccountId = acc.id;
        Oppo.Primary_Contact__c = con.id;
        Oppo.CloseDate = System.today();
        Oppo.StageName = 'Qualification';
        Insert Oppo;
        
        Quote_Calculation__c QC = new Quote_Calculation__c();
        QC.Opportunity__c = Oppo.Id;
        QC.Master_Item__c = mas.id;
        QC.Unit_Value_Manual__c = 250;
        Insert QC;
*/
    }
    
}