public class ReletedListformasterItemCntrl {
     @AuraEnabled
    
    public static Cat_Subcat_Config__c FindCatSubobj(Id recordId){
    list<Master_Item__c> MasteritemList = New list<Master_Item__c>();
        Master_Item__c MSrec;
     MSrec=[Select Id , Name , Category_Config__r.Category__c , Category_Config__r.Subcategory__c
                    from Master_Item__c where Id =:recordId]; 
        system.debug('MSrec');
    Cat_Subcat_Config__c Catobj ;
       Catobj =[Select Id , Name , Category__c ,
                        IsCPU_Model__c,IsMemory_Capacity__c ,
                        IsHard_Drive_Capacity__c,IsMemory_Speed__c,
                        IsHard_Drive_Speed__c,IsMemory_Type__c,
                        IsHard_Drive_Type__c,
                        IsScreen_Size__c,IsSODIMM__c,
                        Subcategory__c 
                        from Cat_Subcat_Config__c 
                        where Category__c = :MSrec.Category_Config__r.Category__c
                        AND Subcategory__c = :MSrec.Category_Config__r.Subcategory__c  limit 1];
        return Catobj;
    }
}