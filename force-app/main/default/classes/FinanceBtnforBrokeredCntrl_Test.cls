@istest
public class FinanceBtnforBrokeredCntrl_Test {
    @isTest static void CheckLotStatus(){
        id recordId;
        Lot_Financial__c LFC =   Testdatafactory.lotfinancialitemwithitem(True);
        Lot__c lot = Testdatafactory.CreateLot(true);
        FinanceBtnforBrokeredCntrl.CheckLotPOsted(LFC.Lot_No__r.ID);
        FinanceBtnforBrokeredCntrl.CheckLotStatus(lot.id);  
    }
    @Istest Static void CreateLot(){
        
        Lot_Financial__c LFC =   Testdatafactory.lotfinancialitemwithitem(True);
        FinanceBtnforBrokeredCntrl.CreateLotFinancerecords(LFC.Lot_No__c);
        Lot_Financial__c LFCc =   Testdatafactory.lotfinancialitemwithzero(True);
        // Lot_Financial__c LFCc =   Testdatafactory.lotfinancialitemwithzero(True);
        
        FinanceBtnforBrokeredCntrl.CreateLotFinancerecords(LFCc.Lot_No__c);
    }
    
    @Istest Static void CreateLotTest2(){
        Lot_Financial__c LFC =   Testdatafactory.lotfinancialitemwithitem(True);
        FinanceBtnforBrokeredCntrl.CreateLotFinancerecords(LFC.Lot_No__c);
        Lot_Financial__c LFCc =   Testdatafactory.lotfinancialitemwithzero(True);
        Lot__c lot = Testdatafactory.CreateLot(true);
        FinanceBtnforBrokeredCntrl.insertLfList(new List<Lot_Financial_Item__c>(), 2.2, LFCc.Id, 
                                               Date.today(), '', lot, '', new List<Lot_Financial__c>());
    }
    
}