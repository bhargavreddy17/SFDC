@istest
public class settlementStatamentLotCntrl_Test {
    @istest static void Method1(){
            test.starttest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.stoptest();
         Location__c lc= Testdatafactory.CreateLocation(false);
         lc.Type__c='Warehouse';
         insert lc;
         Lot__c lot = Testdatafactory.CreateLot(True);
        
         ApexPages.StandardController sc = new ApexPages.standardController(lot);
        settlementStatamentLotCntrl controller= new settlementStatamentLotCntrl(sc);
        //controller.resellerlist = new list<AggregateResult>();
         list<AggregateResult>resellerlist = controller.resellerlist;
         list<AggregateResult>AssetStageList=controller.AssetStageList;
        list<Lot_Service__c>LotServiceList=controller.LotServiceList;
       
        
    }
}