public without sharing class uploadthirdPartyCodController 
{

    @AuraEnabled
    public static void insertCodToLot(Date destructiveDate , String ensureMethod, String ensureStatus,
                                        Integer hddCount , Integer tapeMediaCount ,
                                        Id documentId, Id lotId)
    {
        list<Third_Party_COD__c> thirdPartyList = new list<Third_Party_COD__c>();
        try 
        {
            system.debug('documentId'+documentId);
            if(documentId != null)
            {
                system.debug('documentId'+documentId);
                ContentVersion contentVersionObj = [SELECT Id, VersionData FROM ContentVersion WHERE ContentDocumentId =:documentId limit 1];
               system.debug('contentVersionObj'+contentVersionObj);
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Third_Party_COD__c codData = new Third_Party_COD__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    System.debug('csvRowData====> '+csvRowData);
                    codData.Name = csvRowData[0];
                    codData.Destruction_Date__c = destructiveDate;
                    codData.Lot_No__c = lotId;
                    codData.Tape_Media_Count__c = tapeMediaCount;
                    codData.HDD_Count__c = hddCount;
                    codData.Erasure_Method__c = ensureMethod;
                    codData.Erasure_Status__c = ensureStatus;
                    thirdPartyList.add(codData);
                }

                if(!thirdPartyList.isEmpty())
                {
                    insert thirdPartyList;
                }
            
            
            }
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
}