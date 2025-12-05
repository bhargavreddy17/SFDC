/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : Dec 15, 2024
@description       : This class is used to Display the Lot Services in UI
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   15-12-2024	Pradeep Barla							Initial Version
*********************************************************
*/
public class LotSummaryHelper {
    public class ReportingCategorySummary {
        @AuraEnabled public String reportingCategory { get; set; }
        @AuraEnabled public Decimal totalQuantity { get; set; }
        @AuraEnabled public Decimal totalAmount { get; set; }

        public ReportingCategorySummary(String reportingCategory) {
            this.reportingCategory = reportingCategory;
            this.totalQuantity = 0; // Initialize as Decimal
            this.totalAmount = 0;
        }
    }

    @AuraEnabled(cacheable=true) // Expose this method to LWC
    public static List<ReportingCategorySummary> getLotSummary(Id lotId) {
        List<Lot_Service__c> lotServices = [
            SELECT Description__c, Quantity__c, Unit_Price__c
            FROM Lot_Service__c
            WHERE Lot_Services__c = :lotId and Service_Type__c = 'Reporting'
        ];
		system.debug('lotServices-->'+lotServices);
        Map<String, ReportingCategorySummary> summaryMap = new Map<String, ReportingCategorySummary>();

        for (Lot_Service__c service : lotServices) {
            String reportingCategory = service.Description__c;

            if (!summaryMap.containsKey(reportingCategory)) {
                summaryMap.put(reportingCategory, new ReportingCategorySummary(reportingCategory));
            }

            ReportingCategorySummary summary = summaryMap.get(reportingCategory);
            summary.totalQuantity += service.Quantity__c;
            summary.totalAmount += (service.Quantity__c * service.Unit_Price__c);
        }
		system.debug('summaryMap.values()-->'+summaryMap.values());
        return new List<ReportingCategorySummary>(summaryMap.values());
    }
}