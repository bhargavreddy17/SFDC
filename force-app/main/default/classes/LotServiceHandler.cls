/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 23, 2024
@description       : This class used to create the Lot Services while creation of Asset in LOT.
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   23-12-2024	Pradeep Barla							Initial Version
V2.0   06-02-2025	Pradeep Barla							Modified Version
*********************************************************
*/
public class LotServiceHandler {

    public static void processAssets(List<Asset__c> assetList) {
        // Collect Lot IDs and Category Config IDs from Assets
        Set<Id> lotIds = new Set<Id>();
        Set<Id> categoryConfigIds = new Set<Id>();
        for (Asset__c asset : assetList) {
            if (asset.Lot_No__c != null && asset.Category_Config__c != null) {
                lotIds.add(asset.Lot_No__c);
                categoryConfigIds.add(asset.Category_Config__c);
            }
        }
		// Query Lot Record
		Map<Id, Lot__c> lotMap = new Map<Id, Lot__c>([SELECT Id, Lot_Status__c,isSettled__c FROM Lot__c WHERE Id IN :lotIds]); //V2.0
        // Query related Category Config records
        Map<Id, Cat_Subcat_Config__c> categoryConfigMap = new Map<Id, Cat_Subcat_Config__c>(
            [SELECT Id, Reporting_Category__c, Reporting_Category_Amount__c FROM Cat_Subcat_Config__c WHERE Id IN :categoryConfigIds]
        );

        // Query existing Lot Services grouped by Lot and Reporting Category
        Map<Id, Map<String, Lot_Service__c>> existingLotServicesMap = new Map<Id, Map<String, Lot_Service__c>>();
        for (Lot_Service__c service : [
            SELECT Id, Lot_Services__c, Service_Type__c, Quantity__c, Unit_Price__c, Description__c
            FROM Lot_Service__c
            WHERE Lot_Services__c IN :lotIds
        ]) {
            if (!existingLotServicesMap.containsKey(service.Lot_Services__c)) {
                existingLotServicesMap.put(service.Lot_Services__c, new Map<String, Lot_Service__c>());
            }
            existingLotServicesMap.get(service.Lot_Services__c).put(service.Description__c, service);
        }

        // Query existing assets grouped by Lot and Category Config
        Map<Id, Map<Id, Integer>> assetCountMap = new Map<Id, Map<Id, Integer>>();
        for (AggregateResult result : [
            SELECT Lot_No__c lotId, Category_Config__c categoryId, COUNT(Id) assetCount
            FROM Asset__c
            WHERE Lot_No__c IN :lotIds AND Category_Config__c IN :categoryConfigIds
            GROUP BY Lot_No__c, Category_Config__c
        ]) {
            Id lotId = (Id) result.get('lotId');
            Id categoryId = (Id) result.get('categoryId');
            Integer count = (Integer) result.get('assetCount');

            if (!assetCountMap.containsKey(lotId)) {
                assetCountMap.put(lotId, new Map<Id, Integer>());
            }
            assetCountMap.get(lotId).put(categoryId, count);
        }

        // Process Lot Services
        // Use a map to ensure unique Lot Services
    	Map<String, Lot_Service__c> uniqueLotServicesMap = new Map<String, Lot_Service__c>();
        // Process Lot Services
    for (Asset__c asset : assetList) {
        if (asset.Lot_No__c != null && asset.Category_Config__c != null && categoryConfigMap.get(asset.Category_Config__c) != null) {
            if (lotMap.containsKey(asset.Lot_No__c) && ((lotMap.get(asset.Lot_No__c).Lot_Status__c == 'Settled') || (lotMap.get(asset.Lot_No__c).isSettled__c == True))) { //V2.0
                    continue; // Skip Lot Service creation for Settled Lots
            }
            String reportingCategory = categoryConfigMap.get(asset.Category_Config__c).Reporting_Category__c;
            Decimal reportingCategoryAmount = categoryConfigMap.get(asset.Category_Config__c).Reporting_Category_Amount__c;
            Integer quantity = assetCountMap.containsKey(asset.Lot_No__c) &&
                               assetCountMap.get(asset.Lot_No__c).containsKey(asset.Category_Config__c)
                               ? assetCountMap.get(asset.Lot_No__c).get(asset.Category_Config__c)
                               : 0;

            // Create a unique key for each Lot Service
            String uniqueKey = asset.Lot_No__c + '-' + reportingCategory;

            // Check if there is already a Lot Service for this Reporting Category
            Lot_Service__c existingService = existingLotServicesMap.containsKey(asset.Lot_No__c) &&
                                              existingLotServicesMap.get(asset.Lot_No__c).containsKey(reportingCategory)
                                              ? existingLotServicesMap.get(asset.Lot_No__c).get(reportingCategory)
                                              : null;

            if (existingService != null) {
                // Update existing Lot Service
                existingService.Quantity__c = quantity;
                existingService.Unit_Price__c = reportingCategoryAmount;
                existingService.Description__c = reportingCategory;
                uniqueLotServicesMap.put(uniqueKey, existingService);
            } else {
                // Create new Lot Service
                Lot_Service__c newService = new Lot_Service__c(
                    Lot_Services__c = asset.Lot_No__c,
                    Service_Type__c = 'Reporting',
                    Quantity__c = quantity,
                    Unit_Price__c = reportingCategoryAmount,
                    Description__c = reportingCategory
                );
                uniqueLotServicesMap.put(uniqueKey, newService);
            }
        }
    }
		// Add all unique Lot Services to a list for upsert
    	List<Lot_Service__c> lotServicesToUpsert = uniqueLotServicesMap.values();
        // Debugging to ensure we have unique lot services to upsert
        System.debug('Lot Services to Upsert: ' + lotServicesToUpsert);

        // Insert or Update Lot Services
        if (!lotServicesToUpsert.isEmpty()) {
            upsert lotServicesToUpsert;
        }
    }
    public static void updateLotServicesOnAssetDeletion(List<Asset__c> deletedAssets) {
        // Collect Lot IDs and Category Config IDs from deleted assets
        Set<Id> lotIds = new Set<Id>();
        Set<Id> categoryConfigIds = new Set<Id>();
        for (Asset__c asset : deletedAssets) {
            if (asset.Lot_No__c != null && asset.Category_Config__c != null) {
                lotIds.add(asset.Lot_No__c);
                categoryConfigIds.add(asset.Category_Config__c);
            }
        }

        // Query related Category Config records
        Map<Id, Cat_Subcat_Config__c> categoryConfigMap = new Map<Id, Cat_Subcat_Config__c>(
            [SELECT Id, Reporting_Category__c FROM Cat_Subcat_Config__c WHERE Id IN :categoryConfigIds]
        );

        // Query existing Lot Services grouped by Lot and Reporting Category
        Map<Id, Map<String, Lot_Service__c>> existingLotServicesMap = new Map<Id, Map<String, Lot_Service__c>>();
        for (Lot_Service__c service : [
            SELECT Id, Lot_Services__c, Quantity__c, Description__c
            FROM Lot_Service__c
            WHERE Lot_Services__c IN :lotIds
        ]) {
            if (!existingLotServicesMap.containsKey(service.Lot_Services__c)) {
                existingLotServicesMap.put(service.Lot_Services__c, new Map<String, Lot_Service__c>());
            }
            existingLotServicesMap.get(service.Lot_Services__c).put(service.Description__c, service);
        }

        // Adjust Lot Service quantities
        List<Lot_Service__c> lotServicesToUpdate = new List<Lot_Service__c>();
        for (Asset__c asset : deletedAssets) {
            if (asset.Lot_No__c != null && asset.Category_Config__c != null) {
                String reportingCategory = categoryConfigMap.get(asset.Category_Config__c).Reporting_Category__c;

                Lot_Service__c existingService = existingLotServicesMap.containsKey(asset.Lot_No__c) &&
                                                  existingLotServicesMap.get(asset.Lot_No__c).containsKey(reportingCategory)
                                                  ? existingLotServicesMap.get(asset.Lot_No__c).get(reportingCategory)
                                                  : null;

                if (existingService != null && existingService.Quantity__c > 0) {
                    // Reduce the quantity by 1 or ensure it does not go below zero
                    existingService.Quantity__c = Math.max(0, existingService.Quantity__c - 1);
                    lotServicesToUpdate.add(existingService);
                }
            }
        }

        // Update Lot Services
        if (!lotServicesToUpdate.isEmpty()) {
            update lotServicesToUpdate;
        }
    }
}