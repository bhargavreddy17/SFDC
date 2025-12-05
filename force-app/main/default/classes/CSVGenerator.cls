/*
*********************************************************
Apex Class Name    : CSVGenerator
Created Date       : May 28, 2025
@description       : This class used for CSVGenerator of Account "Core and Main" 
@author            : Pradeep Barla

Version   Date         Author                               Modification
V1.0   28-05-2025  	Pradeep Barla		                    Initial Version
V2.0   04-09-2025   Pradeep Barla                           Modified Version
*******************************************************************************
*/
global class CSVGenerator implements Database.Batchable<SObject>, Database.Stateful, Schedulable { 
   /* Date today;
    Date endDate;
    Date startDate;
    private Datetime startDateTime;
    private Datetime endDateTime;*/
    private String csvBody = '';
    String csvHeader = 'Lot Number,PO Number, Shipping Reference, Serial Number, Data Destuction No, ERASURE Date, HDD Serial No.,Erasure Method, Tested By: Full Name\n';     
    private List<String> toAddresses = Label.Core_and_Main_AccountEmail.split(',\\s*');
    
   /* global CSVGenerator() {
        this.today = Date.today();
        this.endDate = this.today.addDays(-1);
        this.startDate = this.endDate.addDays(-6);
        
        this.startDateTime = Datetime.newInstance(this.startDate, Time.newInstance(0, 0, 0, 0)); 
        this.endDateTime = Datetime.newInstance(this.endDate, Time.newInstance(23, 59, 59, 999));
    }*/
    
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 200);
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([
            SELECT Id, Name, PO_No__c, Shipping_Reference__c, Settled_Datee__c, Lot_Status__c
            FROM Lot__c
            WHERE Lot_Status__c = 'Settled'
            AND PO_No__c != null
            AND Shipping_Reference_Not_Empty__c = true
            // AND Settled_Datee__c >= :startDateTime 
            // AND Settled_Datee__c <= :endDateTime 
            AND Date_Settled__c >= LAST_N_DAYS:7 //V2.0
            AND Date_Settled__c < TODAY //V2.0
            AND Account_Name__c = 'Core and Main'
        ]);
        
    } 
    global void execute(Database.BatchableContext BC, List<Lot__c> scope) {
        Map<Id, Lot__c> lotMap = new Map<Id, Lot__c>(scope);
        List<Asset__c> assets = [
            SELECT Id, Name, Lot_No__c, Serial_Number__c 
            FROM Asset__c 
            WHERE Lot_No__c IN :lotMap.keySet()
        ];
        
        List<Asset_Data_Destruction__c> ddsList = [
            SELECT Id, Asset__c, Name, Lot_No__c, Erasure_Date__c, Erasure_Method__c, HDDSerialNo__c, Tested_By__r.Name
            FROM Asset_Data_Destruction__c 
            WHERE Asset__c IN :assets
        ];
        
        Map<Id, Asset_Data_Destruction__c> DDSMap = new Map<Id, Asset_Data_Destruction__c>();
        for (Asset_Data_Destruction__c dds : ddsList) {
            DDSMap.put(dds.Asset__c, dds);
        }
        for (Lot__c lot : scope) {
            Boolean isAssetPresent = false;
            
            for (Asset__c asset : assets) {
                if (asset.Lot_No__c == lot.Id) {
                    isAssetPresent = true;
                    Asset_Data_Destruction__c dds = DDSMap.get(asset.Id);
                    csvBody += lot.Name + ',' +
                        lot.PO_No__c + ',' +
                        lot.Shipping_Reference__c + ',' +
                        '\t' + String.valueOf(asset.Serial_Number__c) + ',' +
                        (dds == null ? '' : dds.Name) + ',' + 
                        (dds == null || dds.Erasure_Date__c == null ? '' : String.valueOf(dds.Erasure_Date__c)) + ',' +
                        (dds == null ? '' : '\t' + String.valueOf(dds.HDDSerialNo__c)) + ',' +
                        (dds == null ? '' : dds.Erasure_Method__c) + ',' +
                        (dds == null ? '' : dds.Tested_By__r.Name) + '\n';
                }
            }
            
            if (!isAssetPresent) {
                csvBody += lot.Name + ',' +
                    lot.PO_No__c + ',' +
                    lot.Shipping_Reference__c + ',' +
                    ',' + ',' + ',' + ',' + ',' + ',' + '\n';
            }
        }}
    global void finish(Database.BatchableContext BC) {
        if (!String.isBlank(csvBody)) {
            String csvContent = csvHeader + csvBody;
            Blob fileBlob = Blob.valueOf(csvContent);
            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            String dateTimeString = DateTime.now().format('yyyy-MM-dd'); 
            attachment.setFileName('Settled_Lots_' + dateTimeString + '.csv');
            attachment.setBody(fileBlob);
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(toAddresses);
            email.setSubject('Weekly Core and Main Report');
            email.setPlainTextBody('Email from Avail Recovery');
            email.setFileAttachments(new List<Messaging.EmailFileAttachment>{attachment});
            try {
                Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
                System.debug('Email sent to: ' + toAddresses);
            } catch (Exception e) {
                System.debug('Error sending email: ' + e.getMessage());
            }
        } else {
            System.debug('No CSV data to send.');
        }
    }
}