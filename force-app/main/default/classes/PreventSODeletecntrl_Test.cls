/*** 
Apex class :                               Purpose ::  
Object :   Sales_Order__c                    Action ::    
Triger :: PreventSODelete
TestClass:     
* **/
@isTest
public class PreventSODeletecntrl_Test {
    @isTest Static void PreventSODelete(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        List<Sales_Order__c> salesordersList = New List<Sales_Order__c>();
        Sales_Order__c saleso =Testdatafactory.CreateSalesorder(True);
        saleso.Type__c='Resale';
        update saleso;
        asset__c ast =Testdatafactory.CreateAsset(True);
        ast.Asset_Stage__c='Resale';
        ast.Sales_Order_Number__c=saleso.id;
        update ast;
        saleso.SO_Stage__c ='Shipped';
        update saleso;
        salesordersList.add(saleso);
     //   sales_Order_item__c soi= Testdatafactory.salesorderitemwithoutPackage(True);
     //   ID SoId = soi.Sales_Order__c;  
     //   delete[select id from sales_order__c where id =:SoId];
        PreventSODeletecntrl.PreventSODelete(salesordersList);
         PreventSODeletecntrl.TEST();
    }    
}