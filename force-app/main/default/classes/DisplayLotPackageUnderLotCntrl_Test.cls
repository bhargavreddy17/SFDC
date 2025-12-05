@istest
public class DisplayLotPackageUnderLotCntrl_Test {
    @istest static void method1(){
        lot__c lot = testdatafactory.CreateLot(True);
        DisplayLotPackageUnderLotCntrl.getAssets(lot.ID);
        DisplayLotPackageUnderLotCntrl.TotalNos(lot.ID);
    }
}