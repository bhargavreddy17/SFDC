public class CreateMasterItem_Controller {

    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';

    @AuraEnabled
    public static Cat_Subcat_Config__c  CheckCatAndSubCatConfgformI (string selectedRecordId){
        system.debug('selectedRecordId'+selectedRecordId);
        Cat_Subcat_Config__c catSubConfg;
        catSubConfg =   [Select Id , Name , Category__c ,
                         IsCPU_Model__c,IsMemory_Capacity__c ,
                         IsHard_Drive_Capacity__c,IsMemory_Speed__c,
                         IsHard_Drive_Speed__c,IsMemory_Type__c,
                         IsHard_Drive_Type__c,
                         IsScreen_Size__c,IsSODIMM__c,
                         Subcategory__c 
                         from Cat_Subcat_Config__c where
                         ID =:selectedRecordId ];
        return catSubConfg;
        
    } 
    
}