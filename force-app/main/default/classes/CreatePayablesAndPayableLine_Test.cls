@istest
public class CreatePayablesAndPayableLine_Test {
    @isTest static void testCreatePayableLines() {
        CreatePayablesAndPayableLine.CreatePayableAndLine();
    }
    
  /*  @testSetup static void setup() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = new Account();
        accountObj.Name = 'Test Account - Payable';
        accountObj.Type = 'Upstream';
        accountObj.Shipping_Vendor__c= true;
        accountObj.AcctSeed__Accounting_Type__c = 'Vendor';
        insert accountObj;
        
        Account accountSecondaryVendor = TestDataFactory_New.createSecondaryShipVendor(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c loc = TestDataFactory_New.createLocation(true,'Warehouse',true);
        /*
        Lot__c lotObj = TestDataFactory_New.CreateLot(true
                                                      , 'In-house'
                                                      , accountObj
                                                      , accountSecondaryVendor
                                                      , contactObj.Id
                                                      , loc.Id
                                                      , accountAddress.Id
                                                      , false
                                                      ,'Pending');
        */
        
 /*       
        Lot__c lotObj = TestDataFactory_New.CreateLot(true
                                                      , 'In-house'
                                                      , accountObj
                                                      , contactObj.Id
                                                      , loc.Id
                                                      , accountAddress.Id
                                                      , false);
        Lot_Financial__c LotFinancial =  TestDataFactory.CreateLotFinancialWithItem(
            true
            , accountObj
            , contactObj
            , lotObj);
        
        Lot_Financial__c LotFinancial2 =  TestDataFactory.CreateLotFinancialWithItem(
            true
            , accountObj
            , contactObj
            , lotObj);
        LotFinancial2.Type__c = 'Sales Order';
        update LotFinancial2;
        
        // insert 4 billing formats
        AcctSeed__Billing_Format__c[] PDFformats = new List<AcctSeed__Billing_Format__c>();
        PDFformats.add(
            new AcctSeed__Billing_Format__c(
                Name = 'Default Billing Product',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingProductPDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__Type__c = 'Billing',
                AcctSeed__Sort_Field__c = 'Name'
            )
        );
        
        PDFformats.add(
            new AcctSeed__Billing_Format__c(
                Name = 'Default Billing Service',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingServicePDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__Type__c = 'Billing',
                AcctSeed__Sort_Field__c = 'Name'
            )
        );
        
        PDFformats.add(
            new AcctSeed__Billing_Format__c (
                Name = 'Billing Outstanding Statement',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingOutstandingStatementPDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__ReplyTo_Email__c = 'test3463464364646@gmail.com',
                AcctSeed__Type__c = 'Outstanding Statement'
            )
        );
        
        PDFformats.add(
            new AcctSeed__Billing_Format__c (
                Name = 'Billing Activity Statement',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingActivityStatementPDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__ReplyTo_Email__c = 'test3463464364646@gmail.com',
                AcctSeed__Type__c = 'Activity Statement'
            )
        );
        
        PDFformats.add(
            new AcctSeed__Billing_Format__c(
                Name = 'Default Purchase Order',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingServicePDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__Type__c = 'Purchase Order',
                AcctSeed__Sort_Field__c = 'Name'
            )
        );
        
        PDFformats.add(
            new AcctSeed__Billing_Format__c(
                Name = 'Default Packing Slip',
                AcctSeed__Visualforce_PDF_Page__c = 'BillingServicePDF',
                AcctSeed__Default_Email_Template__c = [Select Id, DeveloperName From EmailTemplate limit 1].DeveloperName,
                AcctSeed__Type__c = 'Packing Slip',
                AcctSeed__Sort_Field__c = 'Name'
            )
        );
        
        insert PDFformats;
        
        AcctSeed__GL_Account__c cashGL = new AcctSeed__GL_Account__c(
            Name = '1000-Cash',
            AcctSeed__Active__c = true,
            AcctSeed__Type__c = 'Balance Sheet',
            AcctSeed__Bank__c = true,
            AcctSeed__Sub_Type_1__c = 'Assets',
            AcctSeed__Sub_Type_2__c = 'Cash');
        insert CashGL;
        
        AcctSeed__Ledger__c ledger = new AcctSeed__Ledger__c(
            Name = 'Actual',
            AcctSeed__Type__c = 'Transactional',
            AcctSeed__Default_Bank_Account__c = CashGL.id,
            AcctSeed__Default_Billing_Format__c = PDFformats[0].Id,
            AcctSeed__Billing_Outstanding_Statement_Format__c = PDFformats[2].Id,
            AcctSeed__Billing_Activity_Statement_Format__c = PDFformats[3].Id,
            AcctSeed__Default_Purchase_Order_Format__c = PDFformats[4].Id,
            AcctSeed__Default_Packing_Slip_Format__c = PDFformats[5].Id);
        insert ledger;
        
        AcctSeed__Accounting_Period__c acctPeriod = new AcctSeed__Accounting_Period__c(
            Name = '2021-04',
            AcctSeed__Start_Date__c = Date.newinstance(2021, 04, 1),
            AcctSeed__End_Date__c = Date.newinstance(2021, 04, 31),
            AcctSeed__Status__c = 'Open');
        insert acctPeriod;
        AcctSeed__Account_Payable__c invoice = new AcctSeed__Account_Payable__c(
            AcctSeed__Payee_Reference__c = '1',
            AcctSeed__Vendor__c = accountObj.Id,
            AcctSeed__Accounting_Period__c = acctPeriod.Id,
            AcctSeed__Ledger__c = ledger.Id,
            Lot_Financial__c = LotFinancial.Id,
            Lot__c =lotObj.Id
        );
        insert invoice;
        AcctSeed__Billing__c[] billings = new List <AcctSeed__Billing__c> ();
        
        billings.add(
            new AcctSeed__Billing__c(
                AcctSeed__Billing_Cycle_Start_Date__c = System.today(),
                AcctSeed__Billing_Cycle_End_Date__c = System.today() + 30,
                AcctSeed__Date__c = System.today(),
                AcctSeed__Customer__c = [Select Id From Account limit 1].Id,
                AcctSeed__Status__c = 'Approved',
                AcctSeed__Due_Date2__c = System.today() + 30,
                AcctSeed__Ledger__c = ledger.Id,
                AcctSeed__Billing_Format__c = PDFformats[0].Id,
                Lot_Financial__c =LotFinancial.Id,
                AcctSeed__Accounting_Period__c = [Select Id From AcctSeed__Accounting_Period__c limit 1].Id
            )
        );
        
        billings.add(
            new AcctSeed__Billing__c(
                AcctSeed__Billing_Cycle_Start_Date__c = System.today(),
                AcctSeed__Billing_Cycle_End_Date__c = System.today() + 30,
                AcctSeed__Date__c = System.today(),
                AcctSeed__Customer__c = [Select Id From Account limit 1].Id,
                AcctSeed__Status__c = 'Approved',
                AcctSeed__Due_Date2__c = System.today() + 30,
                AcctSeed__Ledger__c = ledger.Id,
                AcctSeed__Billing_Format__c = PDFformats[0].Id,
                Lot_Financial__c =LotFinancial.Id,
                AcctSeed__Accounting_Period__c = [Select Id From AcctSeed__Accounting_Period__c limit 1].Id
            )
        );
        
        insert billings;
    }
    
    @isTest Static void testCreatePayableAndLine()
    {
        Lot__c lot = [Select id, Actual_Shipping_Charges__c from Lot__c limit 1 ];
        lot.Actual_Shipping_Charges__c = 70;
        update lot;
    }
    
    @isTest static void testCreatePayableLines()
    {
        Map<ID, Lot_Financial__c> LFMap = new Map<ID, 
            Lot_Financial__c>([SELECT Id, Total_Amount__c,CreatedDate, LotAdjustmentTo__c, Type__c,Account__c
                               FROM Lot_Financial__c ]);
        AcctSeed__Account_Payable__c ap =[Select Lot_Financial__c,Id,Lot__c from AcctSeed__Account_Payable__c limit 1 ];
        Map<Id,Lot__c> lotlist = new Map<Id,Lot__c>([Select id,Secondary_Shipping_Vendor__c,
                                                     Secondary_Shipping_Vendor_Service__c, RecordTypeName__c from Lot__c ]);
        
        CreatePayablesAndPayableLine.CreatePayableLines(LFMap,ap,lotlist, new list<AcctSeed__Account_Payable_Line__c>());
    }
    
    @isTest static void testCreateBillingLine()
    {
        
        Map<ID, Lot_Financial__c> LFMap = new Map<ID, 
            Lot_Financial__c>([SELECT Id, Total_Amount__c,CreatedDate, LotAdjustmentTo__c, Type__c,Account__c
                               FROM Lot_Financial__c ]);
        AcctSeed__Billing__c bill =[Select Lot_Financial__c,Id from AcctSeed__Billing__c limit 1 ];
        
        CreatePayablesAndPayableLine.CreateBillingLine(LFMap,bill,new list<AcctSeed__Billing_Line__c>()); 
    }
    
    @isTest static void testCreateBillings()
    {
        Map<String,Id> AcctPeriodMap= new Map<String,Id>();
        for(AcctSeed__Accounting_Period__c acc:[Select Name, Id from AcctSeed__Accounting_Period__c])
        {
            AcctPeriodMap.put(acc.Name, acc.Id);  
        }
        Map<ID, Lot_Financial__c> LFMap = new Map<ID, 
            Lot_Financial__c>([SELECT Id,Lot_No__c, Total_Amount__c,CreatedDate, LotAdjustmentTo__c, Type__c,Account__c
                               FROM Lot_Financial__c where Type__c = 'Sales Order']);
        AcctSeed__Billing__c bill =[Select Lot_Financial__c,Id from AcctSeed__Billing__c limit 1 ];
        
        CreatePayablesAndPayableLine.CreateBillings(LFMap.values()[0],AcctPeriodMap,LFMap); 
    } */
}