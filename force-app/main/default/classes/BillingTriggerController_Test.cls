@isTest
public class BillingTriggerController_Test {

    @isTest
    public static void BillingMethod(){
        BillingTriggerController.CountBillingOnLotFinance();
        PayableTriggerController.CountPayableOnLotFinance();
    }
   /* 
    @isTest
    public static void BillingMethod(){
        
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

        
        
        Lot__c lotObj = TestDataFactory_New.CreateLot(true
                                                      , 'In-house'
                                                      , accountObj
                                                      , contactObj.Id
                                                      , loc.Id
                                                      , accountAddress.Id
                                                      , false);
        Lot_Financial__c LotFinancial = TestDataFactory.CreateLotFinancialWithItem(
            true
            , accountObj
            , contactObj
            , lotObj);
        
        Lot_Financial__c LotFinancial2 = TestDataFactory.CreateLotFinancialWithItem(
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
        
        invoice.AcctSeed__Discount_Amount__c = 1;
        update invoice;
        AcctSeed__Billing__c  billings =  new AcctSeed__Billing__c();
                billings.AcctSeed__Billing_Cycle_Start_Date__c = System.today();
                billings.AcctSeed__Billing_Cycle_End_Date__c = System.today() + 30;
                billings.AcctSeed__Date__c = System.today();
                billings.AcctSeed__Customer__c = [Select Id From Account limit 1].Id;
                billings.AcctSeed__Status__c = 'Approved';
                billings.AcctSeed__Due_Date2__c = System.today() + 30;
                billings.AcctSeed__Ledger__c = ledger.Id;
                billings.AcctSeed__Billing_Format__c = PDFformats[0].Id;
                billings.Lot_Financial__c =LotFinancial.Id;
                billings.AcctSeed__Accounting_Period__c = [Select Id From AcctSeed__Accounting_Period__c limit 1].Id;
            
        
        
        
        insert billings;
        
         billings.AcctSeed__Billing_Cycle_End_Date__c = System.today() + 29;
        update billings;
       
    }  */ 
}