public class MasterItemButtonCntrl {
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    
    
    @AuraEnabled
    public static InitDataWrapper getInitData(){
        InitDataWrapper wrapperObj = new InitDataWrapper();
        try{
            wrapperObj.industryOptions = getIndustry();
            wrapperObj.dispositionOptions = getDisposition();
            wrapperObj.hardDriveTypeOptions = getHarddriveType();
            wrapperObj.memoryTypeOptions = getMemoryType();
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return wrapperObj;
    }
   
    @AuraEnabled 
    public static Map<String, String> getIndustry(){
        Map<String, String> options = new Map<String, String>();
        //get Account Industry Field Describe
        Schema.DescribeFieldResult fieldResult = Master_Item__c.Manufacturers__c.getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            //Put Picklist Value & Label in Map
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    
    @AuraEnabled 
    public static Map<String, String> getMemoryType(){
        Map<String, String> options = new Map<String, String>();
        //get Account Industry Field Describe
        Schema.DescribeFieldResult fieldResult = Master_Item__c.Memory_Type__c.getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            //Put Picklist Value & Label in Map
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
   
    @AuraEnabled 
    public static Map<String, String> getDisposition(){
        Map<String, String> options = new Map<String, String>();
        //get Account Industry Field Describe
        Schema.DescribeFieldResult fieldResult = Master_Item__c.Default_Disposition__c .getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            //Put Picklist Value & Label in Map
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    
    @AuraEnabled 
    public static Map<String, String> getHarddriveType(){
        Map<String, String> options = new Map<String, String>();
        //get Account Industry Field Describe
        Schema.DescribeFieldResult fieldResult = Master_Item__c.Hard_Drive_Typee__c.getDescribe();
        //get Account Industry Picklist Values
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            //Put Picklist Value & Label in Map
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    
    @AuraEnabled 
    public static PicklistWrapper getDependentPicklist(String ObjectName, string parentField, string childField) {
        Map<String,List<String>> pickListMap = new Map<String,List<String>>();
        PicklistWrapper pw = new PicklistWrapper();
        pw.pickListMap = pickListMap;
        
        if (Schema.getGlobalDescribe().get(ObjectName) ==null || String.isBlank(parentField) || String.isBlank(ChildField)){
            return pw;
        }
        
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(ObjectName).newSObject().getSObjectType();
        Map<String, Schema.SObjectField> objFieldMap = objType.getDescribe().fields.getMap();
        
        if (!objFieldMap.containsKey(parentField) || !objFieldMap.containsKey(childField)){
            return pw;     
        }
        
        List<PicklistEntryWrapper> depEntries = (List<PicklistEntryWrapper>)JSON.deserialize(JSON.serialize(objFieldMap.get(ChildField).getDescribe().getPicklistValues()), List<PicklistEntryWrapper>.class);
        List<String> controllingValues = new List<String>();
        
        for (Schema.PicklistEntry ple : objFieldMap.get(parentField).getDescribe().getPicklistValues()) {
            pickListMap.put(ple.getLabel(), new List<String>());
            controllingValues.add(ple.getLabel());
        }
        
        for (PicklistEntryWrapper plew : depEntries) {
            String validForBits = base64ToBits(plew.validFor);
            for (Integer i = 0; i < validForBits.length(); i++) {
                String bit = validForBits.mid(i, 1);
                if (bit == '1') {
                    pickListMap.get(controllingValues.get(i)).add(plew.label);
                }
            }
        }
        
        pw.pickListMap = pickListMap;
        pw.parentFieldLabel = objFieldMap.get(parentField).getDescribe().getLabel();
        pw.childFieldLabel = objFieldMap.get(childField).getDescribe().getLabel();
        return pw;
    }
    
    @AuraEnabled
    Public static ID saveMasterItem( Master_Item__c masterObj, 
                                    Cat_Subcat_Config__c categoryObj,
                                   Id cpuModel){
        try{
            //Master_Item__c MastItem = New Master_Item__c();
            //MastItem = MasterItem.clone();
            //System.debug('categoryObj ' + categoryObj);
            //System.debug(categoryObj.Subcategory__c);
            masterObj.Category__c = categoryObj.Category__c;
            masterObj.Sub_Category__c = categoryObj.Subcategory__c;
            masterObj.Category_Config__c = categoryObj.Id;
            masterObj.Name = masterObj.Manufacturers__r.Name + ' ' +masterObj.Part_Number_Manufacturer__c;
            masterObj.CPU_Modellookup__c= cpuModel;
            insert masterObj;
            return masterObj.ID;
        }
        catch(DmlException e) {
            //System.debug('exception :: ' + e.getMessage() + ' at line :: ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
        
        catch(Exception e){
            //System.debug('exception :: ' + e.getMessage() + ' at line :: ' + e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
        
    } 
   
    @AuraEnabled
    public static Cat_Subcat_Config__c  CheckCatAndSubCatConfg (string subcategoryVal , string categoryVal ){
        Cat_Subcat_Config__c catSubConfg;
        catSubConfg =   [Select Id , Name , Category__c ,
                         IsCPU_Model__c,IsMemory_Capacity__c ,
                         IsHard_Drive_Capacity__c,IsMemory_Speed__c,
                         IsHard_Drive_Speed__c,IsMemory_Type__c,
                         IsHard_Drive_Type__c,
                         IsScreen_Size__c,IsSODIMM__c,
                         Subcategory__c 
                         from Cat_Subcat_Config__c 
                         where Category__c =:categoryVal
                         AND Subcategory__c =:subcategoryVal limit 1];
        return catSubConfg;
        
    }  
  
    @AuraEnabled
    public static Cat_Subcat_Config__c  CheckCatAndSubCatConfgformI (string selectedRecordId){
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
    
    @AuraEnabled
    public static List<sObject> searchRecord(String objectAPIName, String fieldAPIName, 
                                             List<String> moreFields, String searchText,
                                             Integer recordLimit, string RecordIDSO)
    {
        List<sObject> objectList =  new List<sObject>();
        try{
            searchText='\'%' + String.escapeSingleQuotes(searchText.trim()) + '%\'';
            String soqlQuery = 'SELECT Id, Name';
            if(!moreFields.isEmpty()){
                soqlQuery = soqlQuery + ',' + String.join(moreFields, ',') ;
            }
            
            soqlQuery = soqlQuery + ' FROM ' + objectAPIName + ' WHERE ' + 
                + fieldAPIName +' LIKE '+ searchText + 
                ' OR Category__c LIKE ' + searchText + 
                ' OR Subcategory__c  LIKE ' + searchText +
                ' LIMIT '+ recordLimit;
            
            objectList = Database.query(soqlQuery);
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        return objectList;
    }
    
     public static String decimalToBinary(Integer val) {
        String bits = '';
        while (val > 0) {
            Integer remainder = Math.mod(val, 2);
            val = Integer.valueOf(Math.floor(val / 2));
            bits = String.valueOf(remainder) + bits;
        }
        return bits;
    }
    
    public static String base64ToBits(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    
    public class InitDataWrapper{
        @AuraEnabled public Map<String, String> industryOptions{get; set;}
        @AuraEnabled public Map<String, String> dispositionOptions{get; set;}
        @AuraEnabled public Map<String, String> hardDriveTypeOptions{get; set;}
        @AuraEnabled public Map<String, String> memoryTypeOptions{get; set;}
    }
    
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;      
    }
   
    public class PicklistEntryWrapper{
        public String active;
        public String defaultValue;
        public String label;
        public String value;
        public String validFor;
        
    }
    
}