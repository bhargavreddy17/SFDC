public class LotResettleUnsettleHandler {
    
    @AuraEnabled
    public static Id createCreditLot(Id lotId) {
        return createLot(lotId, 'CM', 'Settled', true, false);
    }
    
    @AuraEnabled
    public static Id createResettledLot(Id lotId) {
        return createLot(lotId, 'RS', 'Complete', false, true);
    }
    
    private static Id createLot(Id lotId, String suffix, String status, Boolean reverseAmounts, Boolean isResettle) {
        if (lotId == null) {
            throw new AuraHandledException('Invalid Lot ID');
        }
        try {
            // Fetch original lot record
            Lot__c oldLot = [SELECT Id, Name, Account__c, Contact__c, RecordTypeId, 
                             Total_Acquisition_Cost__c, Buyout_Offer__c, Lot_Services_Total__c,
                             Lot_Status__c, Customer_Expectation__c, Primary_Product_Type__c,Processing_Center__c,Internal_Brand__c,
                             Estimated_No_of_Assets__c, Pickup_Date__c, Pickup_Address__c,isSettled__c, Settled_Datee__c,Parent_Lot__c
                             FROM Lot__c WHERE Id = :lotId LIMIT 1];
            
            // Determine the correct parent lot
            Id parentLotId;
            Lot__c referenceLot;
            if (isResettle) {
                // If resettling Lot B, reference Lot A instead of Lot B
                parentLotId = oldLot.Parent_Lot__c != null ? oldLot.Parent_Lot__c : oldLot.Id;
                referenceLot = [SELECT Id, Name, Buyout_Offer__c, Total_Acquisition_Cost__c, Lot_Services_Total__c 
                                FROM Lot__c WHERE Id = :parentLotId LIMIT 1];
            } else {
                // For unsettlement, the immediate lot becomes the parent
                parentLotId = oldLot.Id;
                referenceLot = oldLot;
            }
            
            Decimal buyoutOffer = referenceLot.Buyout_Offer__c != null ? referenceLot.Buyout_Offer__c : 0;
            Decimal totalAcquisitionCost = referenceLot.Total_Acquisition_Cost__c != null ? referenceLot.Total_Acquisition_Cost__c : 0;
            Decimal lotServicesTotal = referenceLot.Lot_Services_Total__c != null ? referenceLot.Lot_Services_Total__c : 0;
            
            if (reverseAmounts) {
                buyoutOffer *= -1;
                totalAcquisitionCost *= -1;
                lotServicesTotal *= -1;
            }
            
            // Clone the Lot
            Lot__c newLot = referenceLot.clone(false, true, false, false);
            newLot.LotsName__c = referenceLot.Name + suffix;
            newLot.Parent_Lot__c = parentLotId; // Ensure correct parent assignment
            newLot.Lot_Status__c = status;
            newLot.isSettled__c = false;
            newLot.Buyout_Offer__c = buyoutOffer;
            newLot.Total_Acquisition_Cost__c = totalAcquisitionCost;
            newLot.RecordTypeId = oldLot.RecordTypeId;
            newLot.Account__c = oldLot.Account__c;
            newLot.Contact__c = oldLot.Contact__c;
            newLot.Customer_Expectation__c= oldLot.Customer_Expectation__c;
            newLot.Primary_Product_Type__c=oldLot.Primary_Product_Type__c;
            newLot.Processing_Center__c=oldLot.Processing_Center__c;
            newLot.Estimated_No_of_Assets__c=oldLot.Estimated_No_of_Assets__c;
            newLot.Pickup_Date__c=oldLot.Pickup_Date__c;
            newLot.Pickup_Address__c=oldLot.Pickup_Address__c;
            newLot.Buyout_Offer__c = buyoutOffer;
            newLot.Internal_Brand__c = oldLot.Internal_Brand__c;
            
            insert newLot;
            // If it's a Credit Memo (CM) lot, update Settled fields
            if (suffix == 'CM') {
                newLot.isSettled__c = true;
                newLot.Settled_Datee__c = System.now();
                update newLot;
            }
            // Clone related records from Lot A (if resettling) or from the current lot (if unsettling)
            cloneLotServices(referenceLot.Id, newLot.Id, reverseAmounts);
            cloneLotFinancials(referenceLot.Id, newLot.Id, reverseAmounts);
            
            return newLot.Id;
        } catch (Exception e) {
            System.debug('Error in createLot: ' + e.getMessage());            
            throw new AuraHandledException('An error occurred while creating the Lot: ' + e.getMessage());
        }
    }
    private static void cloneLotServices(Id oldLotId, Id newLotId, Boolean reverseAmounts) {
        List<Lot_Service__c> lotServices = [SELECT Id, Unit_Price__c, Quantity__c, Service_Type__c, Lot_Services__c 
                                            FROM Lot_Service__c WHERE Lot_Services__c = :oldLotId];
        if (!lotServices.isEmpty()) {
            List<Lot_Service__c> newServices = new List<Lot_Service__c>();
            for (Lot_Service__c ls : lotServices) {
                Lot_Service__c newLS = ls.clone(false, true, false, false);
                newLS.Lot_Services__c = newLotId;
                if (reverseAmounts) newLS.Unit_Price__c *= -1;
                newServices.add(newLS);
            }
            insert newServices;
        }
    }
    
    private static void cloneLotFinancials(Id oldLotId, Id newLotId, Boolean reverseAmounts) {
        List<Lot_Financial__c> lotFinancials = [SELECT Id, Type__c,Account__c FROM Lot_Financial__c WHERE Lot_No__c = :oldLotId];
        if (!lotFinancials.isEmpty()) {
            List<Lot_Financial__c> newFinancials = new List<Lot_Financial__c>();
            Map<Id, Id> oldToNewFinancialIds = new Map<Id, Id>();
            
            for (Lot_Financial__c lf : lotFinancials) {
                Lot_Financial__c newLF = lf.clone(false, true, false, false);
                newLF.Lot_No__c = newLotId;
                newLF.Account__c = lf.Account__c;
                newFinancials.add(newLF);
            }
            insert newFinancials;
            
            for (Integer i = 0; i < lotFinancials.size(); i++) {
                oldToNewFinancialIds.put(lotFinancials[i].Id, newFinancials[i].Id);
            }
            
            // Clone Financial Items
            List<Lot_Financial_Item__c> lotFinancialItems = [SELECT Id, Lot_Financial__c, Unit_Price__c, Quantity__c, Lot_Services__c
                                                             FROM Lot_Financial_Item__c WHERE Lot_Financial__c IN :lotFinancials];
            if (!lotFinancialItems.isEmpty()) {
                List<Lot_Financial_Item__c> newFinancialItems = new List<Lot_Financial_Item__c>();
                for (Lot_Financial_Item__c lfi : lotFinancialItems) {
                    Lot_Financial_Item__c newLFI = lfi.clone(false, true, false, false);
                    newLFI.Lot_Financial__c = oldToNewFinancialIds.get(lfi.Lot_Financial__c);
                    if (reverseAmounts) newLFI.Unit_Price__c *= -1;
                    newFinancialItems.add(newLFI);
                }
                insert newFinancialItems;
            }
        }
    }
}