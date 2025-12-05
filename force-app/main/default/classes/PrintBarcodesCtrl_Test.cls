/**Apex class
 * Called By :        
 * Test class :                                Purpose :
 *  
 * ***/
@istest
public class PrintBarcodesCtrl_Test {
    @istest static void method(){
            
        Asset__c Asset = Testdatafactory.CreateAsset(True);     

        Test.StartTest(); 
        Test.setMock(HttpCalloutMock.class, new portalIntegrationtest.MockHttpResponseGenerator());
        ApexPages.currentPage().getParameters().put('assetIds',Asset.Id);
        ApexPages.StandardController sc = new ApexPages.StandardController(Asset);
        PrintBarcodesCtrl testAccPlan = new PrintBarcodesCtrl();
        Test.StopTest();
        
        
    }

}