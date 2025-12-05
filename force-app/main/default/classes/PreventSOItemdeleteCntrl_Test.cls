/** Created Date   : 13/01/2020
  Created By :   EMp 1100                Created for : Trigger              Sobject : Sales_Order_Item__c
 testclass Name :PreventSOItemdeleteCntrl_Test
 * */
@istest
Private class PreventSOItemdeleteCntrl_Test {
   @isTest static void BeforedeteleSOitemTest(){
        List<Sales_Order_Item__c> ListSOItem = New List<Sales_Order_Item__c>();
       Sales_Order_Item__c soi = testdatafactory.CreateSalesOrderItem(true);
        PreventSOItemdeleteCntrl.BeforedeteleSOitem(ListSOItem);
    }
    @isTest static void BeforedeteleSOOitemTest(){
        List<Sales_Order_Item__c> ListSOItem = New List<Sales_Order_Item__c>();
       Sales_Order_Item__c soi = testdatafactory.salesorderitemwithoutPackage(true);
       ID AssetId = soi.Item__r.Id;
        list<Asset__c> listasset = New list<Asset__c>();
        listasset =[Select Id , Name ,Asset_Stage__c , Allocated__c 
                    from Asset__c where Id=:AssetId];
         list<Asset__c> assetlissttt = new list<Asset__c>();
        for(Asset__c ass:listasset){
           ass.Allocated__c =false;
            ass.Asset_Stage__c= 'Resale';
            ass.Sales_Order_Number__c =null;
            assetlissttt.add(ass);
           }
        update assetlissttt;
        delete soi;
        PreventSOItemdeleteCntrl.BeforedeteleSOitem(ListSOItem);
    }
    
}