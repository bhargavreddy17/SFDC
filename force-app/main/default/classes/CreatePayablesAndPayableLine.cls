public class CreatePayablesAndPayableLine {
    public static void CreatePayableAndLine(){
        
    }
  /*  public static String LFCreatedDateText;
    public static String LFLotAdjustmentTo;
    public static String LFType;
    public static String LotRecordType;
    public static String LotShipping_Vendor;
    public static String LotShipping_Vendor_InvoiceNo;
    public static String Secondary_Shipping_Vendor;
    public static String Secondary_Shipping_Vendor_InvoiceNo;
    public static String Lot_No;
    public static String Lot_RecordTypeName;
    public static list<AcctSeed__Account_Payable__c> payables = new List <AcctSeed__Account_Payable__c> ();
    public static list<AcctSeed__Billing__c> LFAcctBillings = new List <AcctSeed__Billing__c> ();
    public static String GLAcctExpLotShipping = Label.GLAcctExpLotShipping;
    public static String GLAcctExpLotPayment = Label.GLAcctExpLotPayment;
    public static String GLAcctRevITDisposition = Label.GLAcctRevITDisposition;
    public static String GLAcctExpLotService =Label.GLAcctExpLotService;
    
   public static String BillingLineProduct_ITDisposition = Label.AcctSeed_BillLineProduct_ITDisposition;
    
    public static void CreatePayableAndLine(List<Lot_Financial__c> allFinancialLot, Map<Id,Lot__c>lotlist){
        
        //  Map<Id,AcctSeed__Accounting_Period__c> AcctPeriodMap = 
        //      new Map<Id,AcctSeed__Accounting_Period__c>([Select Name, Id from AcctSeed__Accounting_Period__c]);
        Map<String,Id> AcctPeriodMap= new Map<String,Id>();
        for(AcctSeed__Accounting_Period__c acc:[Select Name, Id from AcctSeed__Accounting_Period__c])
        {
            AcctPeriodMap.put(acc.Name, acc.Id);  
        }
        Set<Id> LotFinancialids = new Set<Id>();       
        for (Lot_Financial__c LF : allFinancialLot) 
        {
            LotFinancialids.add(LF.Id);
        }        
        
        Map<ID, Lot_Financial__c> LFMap = new Map<ID, 
            Lot_Financial__c>([SELECT Id, Total_Amount__c,CreatedDate, LotAdjustmentTo__c, Type__c,Account__c
                               FROM Lot_Financial__c Where Id IN :LotFinancialids]);
        system.debug('LFMap'+LFMap.size());
        
        //    Map<ID, Lot_Financial__c> LFMap = new Map<ID, Lot_Financial__c>(allFinancialLot) ;
        // Avik -> Map<ID, Lot_Financial__c> LFMap = new Map<ID, Lot_Financial__c>(allFinancialLot) ;
        
        Map<Id,AggregateResult> AcctPayableLFGroup = new Map<id,AggregateResult>(
            [SELECT Lot_Financial__c Id, COUNT(Id) PayableLFCount 
             FROM AcctSeed__Account_Payable__c 
             WHERE Lot_Financial__c IN :LotFinancialids 
             GROUP BY Lot_Financial__c]);
        system.debug('AcctPayableLFGroup-->'+AcctPayableLFGroup);
        
        Map<Id,AggregateResult> AcctBillingLFGroup = new Map<id,AggregateResult>(
            [SELECT Lot_Financial__c Id, COUNT(Id) BillingLFCount 
             FROM AcctSeed__Billing__c 
             WHERE Lot_Financial__c IN :LotFinancialids 
             GROUP BY Lot_Financial__c]);
        
        system.debug('AcctBillingLFGroup-->'+AcctBillingLFGroup);
        
        /*
Map<ID, Lot__c> LotMap = new Map<ID, 
Lot__c>([SELECT Id, Total_Amount__c, LotAdjustmentTo__c
FROM Lot_Financial__c Where Id IN :LotFinancialids]);
*/
        /**
Avik - Use Having clause and put 68 if 

AcctPayableLFGroup ={key,value}
*/     
    /*    for(Lot_Financial__c LF :allFinancialLot)
        {
            if(AcctPayableLFGroup.containskey(LF.Id)) {
            if(AcctPayableLFGroup.size() > 0)
            { 
               // SYSTEM.DEBUG('integer.valueOf(AcctPayableLFGroup.get(LF.Id).get(PayableLFCount)'+integer.valueOf(AcctPayableLFGroup.get(LF.Id).get('PayableLFCount')));
                //if(AcctPayableLFGroup.containskey(lf.Id))
                 
                if(integer.valueOf(AcctPayableLFGroup.get(LF.Id).get('PayableLFCount')) == 0){
               
               
                    CreatePayable(lotlist, LF, AcctPeriodMap);
                }
            }
            }
            else
            {
                CreatePayable(lotlist, LF, AcctPeriodMap);
            }
            if(AcctBillingLFGroup.containskey(LF.Id)) {
            if(AcctBillingLFGroup.size()>0){
                
                if(integer.valueOf(AcctBillingLFGroup.get(LF.Id).get('BillingLFCount')) == 0){
               
               
                    CreateBillings(LF,AcctPeriodMap,LFMap);
                }
                }
            }
            else{
                CreateBillings(LF,AcctPeriodMap,LFMap); 
            }
        }     
        system.debug('payables'+payables);
        if(payables.size()>0){
            if(Test.isRunningTest())
            {
                AcctSeed__Ledger__c ledger =[Select id from AcctSeed__Ledger__c where Name =: 'Actual' limit 1];
                for(AcctSeed__Account_Payable__c ap : payables)
                {
                    ap.AcctSeed__Ledger__c = ledger.id;
                }
            }
            if(!test.isrunningtest())
            {
                insert payables;
            }
            
            
        }        
        if(LFAcctBillings.size()>0){
            Insert LFAcctBillings;
        }
        
        list<AcctSeed__Account_Payable_Line__c> apLines = new List <AcctSeed__Account_Payable_Line__c> (); 
        
        for (AcctSeed__Account_Payable__c ap : payables) { 
            if(!test.isrunningtest())
            {
                CreatePayableLines(LFMap, ap, lotlist, apLines);
            }
            
        }
        
        if(apLines.size()>0){
            system.debug(apLines);
            upsert apLines;
        }   
        list<AcctSeed__Billing_Line__c> billingLines = new List <AcctSeed__Billing_Line__c> ();        
        for (AcctSeed__Billing__c bill : LFAcctBillings) {             
            CreateBillingLine(LFMap,Bill,billingLines);   
            system.debug(billingLines);
        }
        if(billingLines.size()>0){
            upsert billingLines;
        }  
    }
    
    public static void CreatePayable(Map<Id,Lot__c>lotlist,Lot_Financial__c LF, Map<String,Id> AcctPeriodMap ){
        DateTime dT = DateTime.now();
       // String payee = dt.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');
        String payee =lf.id;
        LotShipping_Vendor = lotlist.get(LF.Lot_No__c).Shipping_Vendor__c;
        LotShipping_Vendor_InvoiceNo = lotlist.get(LF.Lot_No__c).Shipping_Vendor_InvoiceNo__c;
        Secondary_Shipping_Vendor = lotlist.get(LF.Lot_No__c).Secondary_Shipping_Vendor__c;
        Secondary_Shipping_Vendor_InvoiceNo = lotlist.get(LF.Lot_No__c).Secondary_Shipping_Vendor_InvoiceNo__c;
        Lot_No = lotlist.get(LF.Lot_No__c).Name; 
        
        Lot_RecordTypeName = lotlist.get(LF.Lot_No__c).RecordTypeName__c;
        
        if(LF.Type__c == 'Purchase Order'){
            AcctSeed__Account_Payable__c aacp=new AcctSeed__Account_Payable__c();
            aacp.lot__c= LF.Lot_No__c;
            aacp.AcctSeed__Vendor__c = LF.Account__c;
            if(LF.Posted_Date__c == null){
               aacp.AcctSeed__Date__c=LF.LF_Date__c;
            }else{
               aacp.AcctSeed__Date__c=LF.Posted_Date__c;  
            }
            
            aacp.Lot_Financial__c=LF.id;
            
            system.debug('LF.LotAdjustmentTo__c-->'+LF.LotAdjustmentTo__c);
            system.debug('LF.Type__c-->'+LF.Type__c);
            system.debug('LF.Account__c-->'+LF.Account__c);
            system.debug('LotShipping_Vendor-->'+LotShipping_Vendor);
            system.debug('LotShipping_Vendor_InvoiceNo-->'+LotShipping_Vendor_InvoiceNo);
            
            If(LF.LotAdjustmentTo__c == 'Shipping Vendor'
               && LF.Type__c == 'Purchase Order'
               //&& LF.Lot_No__r.RecordTypeName__c =='In-house'
               && LF.Account__c == LotShipping_Vendor 
               && LotShipping_Vendor_InvoiceNo != Null
              ){
                  system.debug('LF.id-->'+LF.id);
                  aacp.AcctSeed__Payee_Reference__c ='Lot Shipment' + LotShipping_Vendor_InvoiceNo;
              }
            
            If(LF.LotAdjustmentTo__c == 'Shipping Vendor' 
               && LF.Type__c == 'Purchase Order'
               //&& LF.Lot_No__r.RecordTypeName__c == 'In-house'
               && LF.Account__c == Secondary_Shipping_Vendor
               && Secondary_Shipping_Vendor_InvoiceNo != Null
              ){
                  system.debug('LF.id-->'+LF.id);
                  aacp.AcctSeed__Payee_Reference__c = Secondary_Shipping_Vendor_InvoiceNo;
              }
            
            If(LF.LotAdjustmentTo__c == 'Upstream' 
               && LF.Type__c == 'Purchase Order'
               && Lot_RecordTypeName == 'In-house'
              ){
                  system.debug('LF.id-->'+LF.id);
                  aacp.AcctSeed__Payee_Reference__c = Lot_No + 'Lot Payment - Upstream';
              }
            
            If(LF.LotAdjustmentTo__c == 'Upstream - Split Amount' 
               && LF.Type__c == 'Purchase Order'
               && Lot_RecordTypeName == 'In-house'
              ){
                  system.debug('LF.id-->'+LF.id);
                  aacp.AcctSeed__Payee_Reference__c =Lot_No + 'Lot Payment - Upstream - Split Amount';
              }
            
            If(LF.LotAdjustmentTo__c == 'Downstream' 
               && LF.Type__c == 'Purchase Order'
               && Lot_RecordTypeName == 'Brokered'
              ){
                  system.debug('LF.id-->'+LF.id);
                  aacp.AcctSeed__Payee_Reference__c =Lot_No + 'Lot Payment - Downstream';
              }
            
            if(aacp.AcctSeed__Payee_Reference__c == NULL){
                system.debug('LF.id-->'+LF.id);
                aacp.AcctSeed__Payee_Reference__c = payee;
            }
            
            payables.add(aacp);
            
            system.debug(aacp);
        }
        
    }
    
    public static void 
        CreatePayableLines(
            Map<ID, Lot_Financial__c> LFMap
            , AcctSeed__Account_Payable__c ap
            , Map<Id,Lot__c>lotlist
            , list<AcctSeed__Account_Payable_Line__c> apLines ){
                // Secondary_Shipping_Vendor = lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor__c;
                LFLotAdjustmentTo = LFMap.get(ap.Lot_Financial__c).LotAdjustmentTo__c;
                LFType = LFMap.get(ap.Lot_Financial__c).Type__c;
                LotRecordType = lotlist.get(ap.Lot__c).RecordTypeName__c;
                system.debug('LFLotAdjustmentTo'+LFLotAdjustmentTo);
                system.debug('LFType'+LFType);
                system.debug('LotRecordType'+LotRecordType);
                
                
                AcctSeed__Account_Payable_Line__c apLine = new AcctSeed__Account_Payable_Line__c();
                apLine.lot__c=ap.lot__c;
                apLine.AcctSeed__Account_Payable__c = ap.Id;
                apLine.AcctSeed__Quantity__c = 1;
                apline.AcctSeed__Unit_Cost__c= LFMap.get(ap.Lot_Financial__c).Total_Amount__c;
                
                //dont Hard code id put in custom Label  ===>> label.labelname
                system.debug('LFMap.get(ap.Lot_Financial__c).Account__c'+LFMap.get(ap.Lot_Financial__c).Account__c);
                system.debug('lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor__c'+lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor__c);
                system.debug('lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor_Service__c'+lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor_Service__c);
                if(LFLotAdjustmentTo == 'Shipping Vendor'
                   && LFType == 'Purchase Order'
                   && LFMap.get(ap.Lot_Financial__c).Account__c== lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor__c
                   && lotlist.get(ap.Lot__c).Secondary_Shipping_Vendor_Service__c=='Service')
                {
                    apLine.AcctSeed__Expense_GL_Account__c = GLAcctExpLotService; // Lot Service
                }
                else If(LFLotAdjustmentTo == 'Shipping Vendor'
                        && LFType == 'Purchase Order'
                       )
                {
                    apLine.AcctSeed__Expense_GL_Account__c = GLAcctExpLotShipping; // Lot Shipping
                }
                
                If((LFLotAdjustmentTo == 'Upstream' || LFLotAdjustmentTo == 'Downstream' || LFLotAdjustmentTo == 'Upstream - Split Amount')
                   && LFType == 'Purchase Order'){
                       apLine.AcctSeed__Expense_GL_Account__c = GLAcctExpLotPayment; // Lot Payment
                   }
                
                apLine.AcctSeed__Quantity__c=1;
                if(apline.AcctSeed__Unit_Cost__c > 0 || apline.AcctSeed__Unit_Cost__c!= NULL)
                {
                    apLines.add(apLine);
                }
                
                system.debug(apLine);
                system.debug('131  - '+apLines);
                
            }
    public static void CreateBillingLine(Map<ID, Lot_Financial__c> LFMap,
                                         AcctSeed__Billing__c bill,
                                         list<AcctSeed__Billing_Line__c> billingLines)
    {
        AcctSeed__Billing_Line__c billLine = new AcctSeed__Billing_Line__c();
        billLine.AcctSeed__Billing__c = bill.id;
        billLine.AcctSeed__Rate__c = LFMap.get(bill.Lot_Financial__c).Total_Amount__c;
        billLine.AcctSeed__Hours_Units__c = 1;
        
        LFLotAdjustmentTo = LFMap.get(bill.Lot_Financial__c).LotAdjustmentTo__c;
        LFType = LFMap.get(bill.Lot_Financial__c).Type__c;
        
        system.debug('LFLotAdjustmentTo-->'+LFLotAdjustmentTo);
        system.debug('LFType-->'+LFType);
        
        
        If(LFLotAdjustmentTo == 'Upstream'
           && LFType == 'Sales Order'){
               billLine.AcctSeed__Revenue_GL_Account__c = GLAcctRevITDisposition; // IT Asset Disposition Services
               billLine.AcctSeed__Product__c = BillingLineProduct_ITDisposition;
           }
        
        if(billLine.AcctSeed__Rate__c > 0 || billLine.AcctSeed__Rate__c!= NULL)
        {
            billingLines.add(billLine);
        }
        
    }
    
    Public static void CreateBillings(Lot_Financial__c LF,Map<String,Id> AcctPeriodMap,Map<ID, Lot_Financial__c> LFMap){
        system.debug('LF-->'+LF);
        system.debug('LFType-->'+LF.Type__c);
        system.debug('LFCreatedDate-->'+LFMap.get(LF.ID).CreatedDate);
        system.debug('LFCreatedDate-->'+LFMap.get(LF.ID).CreatedDate.year());
        system.debug('LFCreatedDate-->'+LFMap.get(LF.ID).CreatedDate.month());
        
        if(LF.Type__c == 'Sales Order'){
            
            system.debug('type value for LF' + LF.Type__c);
            //date dtCreate
            // LFCreatedDateText = String.valueOf((LF.CreatedDate.year()))+'-'+String.valueOf(LF.CreatedDate.month()).leftPad(2,'0');
            LFCreatedDateText = String.valueOf((LFMap.get(LF.ID).CreatedDate.year()))+'-'
                +String.valueOf(LFMap.get(LF.ID).CreatedDate.month()).leftPad(2,'0');
            
            AcctSeed__Billing__c AcctBill = new AcctSeed__Billing__c();
            AcctBill.lot__c=LF.Lot_No__c;
            AcctBill.Lot_Financial__c=LF.id;
            AcctBill.AcctSeed__Customer__c = LFMap.get(LF.ID).Account__c;
            AcctBill.AcctSeed__Date__c = LFMap.get(LF.ID).CreatedDate.date();
            AcctBill.AcctSeed__Accounting_Period__c = AcctPeriodMap.get(LFCreatedDateText);
    //        AcctBill.Lot__c = LF.Lot_No__c;
            LFAcctBillings.add(AcctBill);
        }
    } */
}