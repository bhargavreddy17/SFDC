@istest
public class BlanketCertificateCntrl_test {
 @istest static void Method1(){
            test.starttest();
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        test.stoptest();
         Location__c lc= Testdatafactory.CreateLocation(false);
         lc.Type__c='Warehouse';
         insert lc;
         Lot__c lot = Testdatafactory.CreateLot(True);
        
         ApexPages.StandardController sc = new ApexPages.standardController(lot);
        BlanketCertificateCntrl controller1= new BlanketCertificateCntrl(sc);
        //controller.resellerlist = new list<AggregateResult>();
         list<AggregateResult>resellerlist1 = controller1.resellerlist;
         list<AggregateResult>AssetStageList1=controller1.AssetStageList;
        list<Lot_Service__c>LotServiceList1=controller1.LotServiceList;
        
    }
}