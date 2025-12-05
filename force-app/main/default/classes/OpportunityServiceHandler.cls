/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 13, 2024
@description       : This class is used to Create Opp Services while creation of Oppty
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   13-12-2024	Pradeep Barla							Initial Version
*********************************************************
*/
public class OpportunityServiceHandler {
        public static void processOppService(List<Opportunity> oppList) {
            // Fetch all active custom metadata records using CMDT methods
            Map<String, Service_Category__mdt> categoryMetadataMap = Service_Category__mdt.getAll();
            List<Service_Category__mdt> categoryMetadataList = new List<Service_Category__mdt>();
            
            // Filter for active categories
            for (Service_Category__mdt metaRecord : categoryMetadataMap.values()) {
                if (metaRecord.Active__c) {
                    categoryMetadataList.add(metaRecord);
                }
            }
            
            // Lists to hold records for insertion
            List<Opportunity_Services__c> oppServicesToInsert = new List<Opportunity_Services__c>();
            List<Services__c> servicesToInsert = new List<Services__c>();
            // Iterate through Opportunities
            for (Opportunity opp : oppList) {
                for (Service_Category__mdt metaRecord : categoryMetadataList) {
                    // Create a new Services__c record
                    Services__c newService = new Services__c(
                        Name = metaRecord.Category_Name__c // Set Name as the category name
                    );
                    servicesToInsert.add(newService);
                    Opportunity_Services__c oppService = new Opportunity_Services__c(
                        Name = metaRecord.Category_Name__c, // Service Name
                        Quantity__c = 1,
                        Unit_Price__c = metaRecord.Price__c,
                        Description__c = metaRecord.Description__c,
                        Opportunity__c = opp.Id // Associate with Opportunity
                    );
                    
                    oppServicesToInsert.add(oppService);
                }
            }
            // Insert Services__c records
            insert servicesToInsert;
            
            //Map to hold the created Services__c IDs
            Map<String, Id> servicesMap = new Map<String, Id>();
            for (Services__c service : servicesToInsert) {
                servicesMap.put(service.Name, service.Id);
            }
            // Update Opportunity_Services__c with the newly created Services__c IDs
            for (Opportunity_Services__c oppService : oppServicesToInsert) {
                if (servicesMap.containsKey(oppService.Name)) {
                    oppService.Services__c = servicesMap.get(oppService.Name);
                }
            }
            // Insert Opportunity_Services__c records
            insert oppServicesToInsert;
        }
    }