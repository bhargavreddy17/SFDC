@isTest(SeeAllData=true)
public class CreateLotFinancecntrl_Test {
    
    @isTest static void CheckLotStatus(){
        id recordId;
        Lot_Financial__c LFC =   Testdatafactory.lotfinancialitemwithitem(True);
        Lot__c lot = Testdatafactory.CreateLot(true);
        CreateLotFinancecntrl.CheckLotPOsted(LFC.Lot_No__c);
        CreateLotFinancecntrl.CheckLotStatus(lot.id);  
    }
    @Istest Static void CreateLot(){
        Lot_Financial__c LFC =   Testdatafactory.lotfinancialitemwithitem(True);
        CreateLotFinancecntrl.CreateLotFinancerecords(LFC.Lot_No__c);
        Lot_Financial__c LFCc =   Testdatafactory.lotfinancialitemwithzero(True);
        CreateLotFinancecntrl.CreateLotFinancerecords(LFCc.Lot_No__c);
        
        Lot__c lot1 = Testdatafactory.LotFinancialTestData(1,1,1,true,true,true,'Brokered');
        CreateLotFinancecntrl.CreateLotFinancerecords(lot1.Id);
        
        Lot__c lot2 = Testdatafactory.LotFinancialTestData(-1,1,-1,false,false,false,'Brokered');
        CreateLotFinancecntrl.CreateLotFinancerecords(lot2.Id);
        
        Lot__c lot3 = Testdatafactory.LotFinancialTestData(1,1,1,true,true,true,'In-house');
        CreateLotFinancecntrl.CreateLotFinancerecords(lot1.Id);
        
        Lot__c lot4 = Testdatafactory.LotFinancialTestData(-1,1,-1,false,false,false,'In-house');
        CreateLotFinancecntrl.CreateLotFinancerecords(lot2.Id);
        
        
       
        Account acc = new Account();
        acc.Name = 'TestDean';
        acc.Type = 'Upstream';
        insert acc;
        Contact con = new Contact();
        con.LastName = 'Testing';
        con.AccountId = acc.Id;
        insert con;
        Lot__c lot = new Lot__c();
        lot.Account__c = acc.Id;
        lot.Contact__c = con.Id;
        lot.Buyout_Offer__c = -123;
        lot.Total_Acquisition_Cost__c= 234;
        //lot.New_Settlement_Amount__c = 1;
        lot.Actual_Shipping_Charges__c = 1;
        lot.Actual_Price_to_Downstream__c = -1;
        lot.Lot_Status__c = 'Pending';
        lot.Pickup_Date__c = system.today();
        lot.Package_Type__c='Pallet';
        lot.Priority__c = 'High';
        insert lot;
        system.debug('lot---->>>'+lot.id);
        Lot_Financial__c LF =New Lot_Financial__c	();
        Lf.Type__c='Purchase Order';
        LF.LF_Date__c = lot.Pickup_Date__c;
        LF.Is_Posted__c =true;
        Lf.Lot_No__c = lot.Id;
        Lf.LotAdjustmentTo__c = 'Upstream';
        insert LF;
        Lot_Financial_Item__c LFI = New Lot_Financial_Item__c();
        LFI.Lot_Financial__c = LF.Id;
         
        LFI.Quantity__c = 123;
           LFI.Lot_Services__c='Lot Commercial';
            LFI.Quantity__c = 1;   
            LFI.Unit_Price__c =lot.New_Settlement_Amount__c;
        Insert LFI;
        
         CreateLotFinancecntrl.CreateLotFinancerecords(Lf.Lot_No__c); 
        
        
        
        
        
        
        // Sandbox Id
       /* CreateLotFinancecntrl.CreateLotFinancerecords('a1MP0000001MD4sMAG');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1M22000001eE6SEAU');*/
	
        
        // production key a1h2E0000024oEAQAY
       /* CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024oEAQAY');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024o1zQAA'); 
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024o1BQAQ'); 
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024oHJQAY'); 
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E000002bQ0HQAU');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024o6kQAA');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024o1LQAQ');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E0000024oEAQAY');
        CreateLotFinancecntrl.CreateLotFinancerecords('a1h2E000002bQ31QAE');*/
        
        
        
        
        
       
        
    }
    
    @Istest Static void CreateLot2(){
        Lot__c lot = Testdatafactory.CreateLot(true);
        CreateLotFinancecntrl.CreateLotFinancerecords(lot.Id);
        //Lot_Financial__c LFCc =   Testdatafactory.lotfinancialitemwithzero(True);
        //CreateLotFinancecntrl.CreateLotFinancerecords(LFC.Lot_No__c);
    }
    
}