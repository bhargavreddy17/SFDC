/*
*********************************************************
Apex Class Name    : OpportunityProductControllerTest
Created Date       : Feb 05, 2025
@description       : This Test class is used for Opportunity Products
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   05-02-2025	Pradeep Barla							Initial Version
*********************************************************
*/
@isTest
public class OpportunityProductControllerTest {
@TestSetup
    static void setup() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account acc = TestDataFactory_New.createAccount(true, 'Customer');
        Contact con = TestDataFactory_New.createContact(true, acc.Id);
Opportunity opp = TestDataFactory_New.CreateOpportunityrequested(true, acc.Id, con.Id);
        // Create a Price Book
        PriceBook2 priceBook = new PriceBook2(Name='Test PriceBook');
        insert priceBook;

        // Retrieve or create the Standard Price Book
        List<PriceBook2> standardPriceBooks = [SELECT Id FROM PriceBook2 WHERE IsStandard = true];
        if (standardPriceBooks.size() == 0) {
        PriceBook2 newStandardPriceBook = new PriceBook2(Name='Standard Price Book'); // Create a new PriceBook2 object
        insert newStandardPriceBook;
        standardPriceBooks = [SELECT Id FROM PriceBook2 WHERE IsStandard = true]; 
    }
   // Handle the case where no Standard Price Book is found 
    PriceBook2 standardPriceBook; 
    if (!standardPriceBooks.isEmpty()) { 
        standardPriceBook = standardPriceBooks[0]; 
    } 
        // Create Product2 and add to Standard Price Book (handle null standardPriceBook)
        Product2 product1 = new Product2(Name='Product 1'); 
        insert product1;
        if (standardPriceBook != null) {
            PricebookEntry standardPriceEntry1 = new PricebookEntry(Pricebook2Id=standardPriceBook.Id, Product2Id=product1.Id, UnitPrice=100); 
            insert standardPriceEntry1;
        }
        
        // Create Product2 and add to Standard Price Book
        Product2 product2 = new Product2(Name='Product 2'); 
        insert product2;
        if (standardPriceBook != null) {
        PricebookEntry standardPriceEntry2 = new PricebookEntry(Pricebook2Id=standardPriceBook.Id, Product2Id=product2.Id, UnitPrice=200); 
        insert standardPriceEntry2;
        }
        // Create PricebookEntries for the Test Price Book
        if (standardPriceBook != null) { 
        PricebookEntry entry1 = new PricebookEntry(Pricebook2Id=priceBook.Id, Product2Id=product1.Id, UnitPrice=100);
        PricebookEntry entry2 = new PricebookEntry(Pricebook2Id=priceBook.Id, Product2Id=product2.Id, UnitPrice=200);
        insert new List<PricebookEntry>{entry1, entry2}; 
            }
    }
    
   
  @IsTest
    public static void testGetProductsFromPricebookTest() {
        // Use the ID of your Opp Service PriceBook
        Id pricebookId = '01sVF000001xl5ZYAQ';

        // Call the method
        List<Map<String, Object>> products = OpportunityProductController.getProductsFromPricebook();

        // Handle the case where no products are retrieved
        if (products.isEmpty()) {
            System.debug('No products found in Opp Service PriceBook');
            // You might want to assert this behavior based on your test scenario
            // System.assert(true); // Uncomment if you expect no products
        } else {
            // Assert that products are retrieved and have expected fields
            for (Map<String, Object> product : products) {
                System.assert(product.containsKey('Id'));
                System.assert(product.containsKey('Name'));
                //System.assert(product.containsKey('UnitPrice'));
                System.assert(product.containsKey('PricebookEntryId'));
            }}}
    @IsTest
    public static void testAddOpportunityServicesTest() {
        // Create an Opportunity
       Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account acc = TestDataFactory_New.createAccount(true, 'Customer');
        Contact con = TestDataFactory_New.createContact(true, acc.Id); 
        Opportunity opp = TestDataFactory_New.CreateOpportunityrequested(true, acc.Id, con.Id);
//Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test Opportunity']; // Or other unique criteria
        // Prepare the product list
        List<Map<String, Object>> products = new List<Map<String, Object>>();
        products.add(new Map<String, Object>{
            'Name' => 'Product 1',
           'UnitPrice' => 100,
            'quantity' => 2
        });
        products.add(new Map<String, Object>{
            'Name' => 'Product 2',
            'UnitPrice' => 200,
            'quantity' => 1
        });

        // Call the method
        OpportunityProductController.addOpportunityServices(opp.Id, products);

        // Verify that Opportunity Services records were created
        List<Opportunity_Services__c> services = [SELECT Id, Name, Quantity__c, Unit_Price__c 
                                               FROM Opportunity_Services__c 
                                               WHERE Opportunity__c = :opp.Id];
        System.assertEquals(2, services.size());

        // Verify the data of the created Opportunity Services records
        for (Opportunity_Services__c service : services) {
            if (service.Name == 'Product 1') {
                System.assertEquals(2, service.Quantity__c);
                System.assertEquals(100, service.Unit_Price__c);
            } else if (service.Name == 'Product 2') {
                System.assertEquals(1, service.Quantity__c);
                System.assertEquals(200, service.Unit_Price__c);
            }
        }
    }

    @IsTest
    public static void testAddOpportunityServicesEmptyProductListTest() {
        // Create an Opportunity
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
       Account acc = TestDataFactory_New.createAccount(true, 'Customer');
       Contact con = TestDataFactory_New.createContact(true, acc.Id); 
       Opportunity opp = TestDataFactory_New.CreateOpportunityrequested(true, acc.Id, con.Id);
//Opportunity opp = [SELECT Id FROM Opportunity WHERE Name = 'Test Opportunity']; // Or other unique criteria
        // Call the method with an empty product list
        OpportunityProductController.addOpportunityServices(opp.Id, new List<Map<String, Object>>());

        // Verify that no Opportunity Services records were created
        List<Opportunity_Services__c> services = [SELECT Id FROM Opportunity_Services__c WHERE Opportunity__c = :opp.Id];
        System.assert(services.isEmpty());
    }
  
  /*  @isTest
    static void testAddOpportunityServices_Update() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account acc = TestDataFactory_New.createAccount(true, 'Customer');
        Contact con = TestDataFactory_New.createContact(true, acc.Id); 
        Opportunity opp = TestDataFactory_New.CreateOpportunityrequested(true, acc.Id, con.Id);

        
        Product2 prod = [SELECT Id, Name FROM Product2 WHERE Name = 'Test Product'];
        PricebookEntry pbe = [SELECT Id, UnitPrice FROM PricebookEntry WHERE Product2Id = :prod.Id];

        // Create a list of products to send from the LWC (for update)
        List<Map<String, Object>> products = new List<Map<String, Object>>();
        products.add(new Map<String, Object>{
            'Name' => prod.Name,
            'quantity' => 30,
            'UnitPrice' => pbe.UnitPrice
        });

        // Call the Apex method
        OpportunityProductController.addOpportunityServices(opp.Id, products);

        // Query the updated Opportunity Service
        List<Opportunity_Services__c> services = [SELECT Quantity__c FROM Opportunity_Services__c WHERE Opportunity__c = :opp.Id AND Name = :prod.Name];

        // Assert that the quantity is correct (20 + 30 = 50 for update)
        System.assertEquals(50, services[0].Quantity__c, 'Incorrect quantity for update');
    }
*/
   }