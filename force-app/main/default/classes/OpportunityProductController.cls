/*
*********************************************************
Apex Class Name    : OpportunityProductController
Created Date       : Jan 30, 2025
@description       : This class is used for Opportunity Products
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   30-01-2025	Pradeep Barla							Initial Version
*********************************************************
*/
public with sharing class OpportunityProductController {
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getProductsFromPricebook() {
        // Specify the Price Book ID
        String pricebookId = Label.Pricebook_ID;

        // Query PricebookEntry to fetch products from the specified price book
        List<PricebookEntry> pricebookEntries = [
            SELECT Id, Product2.Id, Product2.Name,Product2.Description, UnitPrice 
            FROM PricebookEntry
            WHERE Pricebook2Id = :pricebookId AND IsActive = true
        ];

        // Prepare the product list
        List<Map<String, Object>> products = new List<Map<String, Object>>();
        for (PricebookEntry entry : pricebookEntries) {
            products.add(new Map<String, Object> {
                'Id' => entry.Product2.Id,
                'Name' => entry.Product2.Name,
                'Description' => entry.Product2.Description, 
                'UnitPrice' => entry.UnitPrice,
                'PricebookEntryId' => entry.Id // Include the PricebookEntry ID for later use
            });
        }

        return products;
    }

    @AuraEnabled
    public static void addOpportunityServices(Id opportunityId, List<Map<String, Object>> products) {
        if (opportunityId == null) {
            throw new AuraHandledException('Opportunity ID is required.');
        }

            System.debug('Opportunity ID: ' + opportunityId);
            System.debug('Services received: ' + products);

            // Fetch existing Opportunity Services related to the Opportunity
            Map<String, Opportunity_Services__c> existingServices = new Map<String, Opportunity_Services__c>(
                [SELECT Id, Name, Quantity__c FROM Opportunity_Services__c WHERE Opportunity__c = :opportunityId]
            );

            System.debug('Existing Opportunity Services: ' + existingServices);

            List<Opportunity_Services__c> servicesToUpsert = new List<Opportunity_Services__c>();

            // Process the products received from the LWC
            for (Map<String, Object> product : products) {
                String productName = (String) product.get('Name');  // Get Product Name instead of Id
                String productDescription = (String) product.get('Description'); 
                Decimal decimalQuantity = (Decimal) product.get('quantity');
                Integer quantity = decimalQuantity.intValue(); // Convert Decimal to Integer

                System.debug('Processing Service - Name: ' + productName + ', Quantity: ' + quantity);

                // Check if product already exists in Opportunity Services for this Opportunity
                if (existingServices.containsKey(productName)) {
                    // If product with same name already exists, throw a custom exception
                    throw new AuraHandledException('Service "' + productName + '" has already been added to the Opportunity.');
                }

                // If no existing product found, add to upsert list
                servicesToUpsert.add(new Opportunity_Services__c(
                    Opportunity__c = opportunityId,
                    Name = productName,  // Store Product Name instead of Id
                    Description__c = productDescription, 
                    Quantity__c = quantity,
                    Unit_Price__c = (Decimal) product.get('UnitPrice')
                ));
                System.debug('Created new Opportunity Service for Product: ' + productName);
            }

            // Perform the upsert operation for services
            if (!servicesToUpsert.isEmpty()) {
                upsert servicesToUpsert;
                System.debug('Upsert successful: ' + servicesToUpsert);
            } else {
                System.debug('No services to upsert.');
            }

    }
}