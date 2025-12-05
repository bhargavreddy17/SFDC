public class commisionCalculationService 
{
    public static boolean skipAssetTrigger = false;
    public static boolean stopIntegration= false;

    public static void commisionCalculator(Integer month, Integer Year)
    {
        stopIntegration = true;
        Map<Id,CommissionSalesRep__c> mapOfCommision= new Map<Id,CommissionSalesRep__c>();
        list<CommissionSalesRep__c> listofCommisionforLotfinancial= new list<CommissionSalesRep__c>();
        list<CommissionSalesRep__c> listofCommisionforAsset= new list<CommissionSalesRep__c>();
        list<CommissionSalesRep__c> listofCommisionforlot= new list<CommissionSalesRep__c>();
        String inhouse= 'In-House';
        String brokered= 'Brokered';
        mapOfCommision=CommisionlistforThisMonth(month, Year);
        
        list<AggregateResult> listofLotfinancial = [select Lot_No__r.Sales_Rep__c, 
                                                    Sum(TotalAmountWithSign__c) totalamount 
                                                    from Lot_Financial__c 
                                                    where Month_For_Commission_Calculation__c =: month 
                                                    and Year_for_Commision_Calc__c =: Year group by Lot_No__r.Sales_Rep__c];
        for(AggregateResult ar: listofLotfinancial )
        {
            Id salesrep=(Id)ar.get('Sales_Rep__c');
            if(mapOfCommision.containsKey(salesrep))
            {
                CommissionSalesRep__c cr= new CommissionSalesRep__c();
                cr=mapOfCommision.get(salesrep);
                cr.SumOfLotFinancials__c= (Double)ar.get('totalamount');
                listofCommisionforLotfinancial.add(cr);
            }
        }
        if(listofCommisionforLotfinancial.size()> 0)
        {
             update listofCommisionforLotfinancial;
        }

        List<AggregateResult> listofAsset=[Select Lot_No__r.Sales_Rep__c, 
                                           Sum(Sold_Price__c) soldprice  from Asset__c 
                                           where Month_for_Commission_Calculation__c = : month 
                                           and Year_for_Commision_Calc__c = : Year group by Lot_No__r.Sales_Rep__c];
        for(AggregateResult ar: listofAsset )
        {
            Id salesrep=(Id)ar.get('Sales_Rep__c');
            if(mapOfCommision.containsKey(salesrep))
            {
                CommissionSalesRep__c cr= new CommissionSalesRep__c();
                cr=mapOfCommision.get(salesrep);
                cr.SumOfAssetSoldPrice__c= (Double)ar.get('soldprice');
                listofCommisionforAsset.add(cr);
            }
        }
        
        if(listofCommisionforAsset.size()> 0)
        {
            update listofCommisionforAsset;
        }
       
        list<AggregateResult> listOfLotobj = [select Sales_Rep__c, Sum(Additional_Service_Cost__c) totalamount from Lot__c 
                                              where (RecordTypeName__c =: brokered 
                                                     and Month_for_Commission_Calculation__c = : month 
                                                     and Year_for_Commision_Calc__c = : Year 
                                                     and Internal_Service_Cost__c = true) group by Sales_Rep__c];
/* 
        list<AggregateResult> listOfLotobj = [select Sales_Rep__c, Sum(Additional_Service_Cost__c) totalamount from Lot__c 
                                              where (Month_for_Commission_Calculation__c = : month 
                                                     and Year_for_Commision_Calc__c = : Year 
                                                     and Internal_Service_Cost__c = true) group by Sales_Rep__c];
                */
         for(AggregateResult ar: listOfLotobj )
        {
            system.debug('ar ' + ar);
            system.debug('Total amount' + (Double)ar.get('totalamount'));
            Id salesrep=(Id)ar.get('Sales_Rep__c');
            if(mapOfCommision.containsKey(salesrep))
            {
                system.debug('Total amount' + (Double)ar.get('totalamount'));
                CommissionSalesRep__c cr= new CommissionSalesRep__c();
                cr=mapOfCommision.get(salesrep);
                cr.Internal_Service_Costs__c= (Double)ar.get('totalamount');
                listofCommisionforlot.add(cr);
            }
        }
        
        if(!listofCommisionforlot.isEmpty())
        { 
            update listofCommisionforlot;
        }
        
		createRelationOfCommAssetLotF(month,Year);
            
    }
    
    public static void createRelationOfCommAssetLotF(Integer month, Integer Year)
    {	
        Map<Id,CommissionSalesRep__c> mapOfCommision= new Map<Id,CommissionSalesRep__c>();
        String inhouse= 'In-House';
        String brokered= 'Brokered';
        mapOfCommision=CommisionlistforThisMonth(month,Year);
        List<Lot_Financial__c> listOfLotFinancial= [select Lot_No__r.Sales_Rep__c, Id, Commission_Paid__c, 
                                                    Commission_Sales_Rep__c from Lot_Financial__c 
                                                    where  Month_For_Commission_Calculation__c =: month 
                                                    and Year_for_Commision_Calc__c =: Year ];
        
        List<Asset__c> listOfAssets= [Select Lot_No__r.Sales_Rep__c, ID ,Commission_Paid__c, 
                                      Commission_Sales_Rep__c from Asset__c where Date_Soldd__c=THIS_MONTH ] ;
       
        if(!listOfLotFinancial.isEmpty())
        {
            for(Lot_Financial__c lf : listOfLotFinancial)
            {
                system.debug('lf.Lot_No__r.Sales_Rep__c' + lf.Lot_No__r.Sales_Rep__c);
                if(mapOfCommision.containskey(lf.Lot_No__r.Sales_Rep__c))
                lf.Commission_Sales_Rep__c= mapOfCommision.get(lf.Lot_No__r.Sales_Rep__c).Id;
            }
        }
        
        if(!listOfAssets.isEmpty())
        {
            for(Asset__c asset: listOfAssets)
            {
                if(mapOfCommision.containskey(asset.Lot_No__r.Sales_Rep__c))
                asset.Commission_Sales_Rep__c = mapOfCommision.get(asset.Lot_No__r.Sales_Rep__c).Id;
            }
        }
        
        list<sObject> listOfBoth = new list<sObject>();
        listOfBoth.addAll(listOfLotFinancial);
        listOfBoth.addAll(listOfAssets);
        update listOfLotFinancial;
        list<List<Asset__c>> finalassetlist = (List<List<Asset__c>>)Do_list_Partition.doPartions(listOfAssets,8000,List<List<Asset__c>>.class);

        for(list<Asset__c> listval : finalassetlist) {
        //    RecursiveTriggerHandler.is_Asset_Before_Run = false;
            commisionCalculationService.skipAssetTrigger = true;
            if(!system.isbatch()){
                database.executeBatch(new Asset_Sold_Update_By_Salesorder(listval,true),50);
            }else{
                update listval;
            }
            
        }
        
     /*   if(!listOfBoth.isEmpty())
        {
            Database.update(listOfBoth,true);
        } */
    }

    private static  Map<Id,CommissionSalesRep__c> CommisionlistforThisMonth(Integer month, Integer Year)
    {
        Map<Id,CommissionSalesRep__c> mapOfCommision= new Map<Id,CommissionSalesRep__c>();
        for(CommissionSalesRep__c cs: [Select id ,Associated_User__c,CommisionPaid__c,SumOfAssetSoldPrice__c,SumOfLotFinancials__c 
                                       from CommissionSalesRep__c
                                       where MonthCommision__c = : month and Commission_Year__c = : Year ])
        {
            mapOfCommision.put(cs.Associated_User__c,cs )  ;
        }
        return mapOfCommision;
    }
 
    @AuraEnabled
    public static boolean updateCommisiononCurrent(Id recordId)
    {
        
        try
        {
            CommissionSalesRep__c currentRec = [Select id , MonthCommision__c,Commission_Year__c from CommissionSalesRep__c where 
                                                id = : recordId];
            commisionCalculator((Integer) currentRec.MonthCommision__c ,(Integer) currentRec.Commission_Year__c);
            return true;   
        }
        catch(Exception e)
        {
            return false;
        }
        
    }
    
   
    
}