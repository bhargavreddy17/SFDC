public class CategoryConfigTriggerHandler {
    
   
    public static void checkForDuplicates(List<Cat_Subcat_Config__c> categoryList, 
                                          Map<Id, Cat_Subcat_Config__c> oldMap)
    {
        try{
            Set<String> oldCategories = getOldCategories();
            
            for(Cat_Subcat_Config__c categoryObj : categoryList){
                if(String.isNotEmpty(categoryObj.Category__c)
                   && String.isNotEmpty(categoryObj.Subcategory__c)){
                       String newCategory;
                       if(oldMap != null){
                           if(oldMap.get(categoryObj.Id).Category__c != categoryObj.Category__c){
                               newCategory = categoryObj.Category__c + categoryObj.Subcategory__c;
                           }
                           if(oldMap.get(categoryObj.Id).Subcategory__c != categoryObj.Subcategory__c){
                               newCategory = categoryObj.Category__c + categoryObj.Subcategory__c;
                           }
                       } else {
                           newCategory = categoryObj.Category__c + categoryObj.Subcategory__c;
                       }
                       if(String.isNotEmpty(newCategory)){
                           if(oldCategories.contains(newCategory)){
                               categoryObj.addError('Records already exist with same category and subcategory');
                           }
                       }
                   }
            }
            
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    public static void verifyRelatedMasterItems(List<Cat_Subcat_Config__c> categoryList, 
                                                Map<Id, Cat_Subcat_Config__c> oldMap)
    {
        try{
            Set<Id> changedConfigIds = new Set<Id>();
            
            for(Cat_Subcat_Config__c categoryObj : categoryList){
                if(categoryObj.Category__c != oldMap.get(categoryObj.Id).Category__c
                   || categoryObj.Subcategory__c != oldMap.get(categoryObj.Id).Subcategory__c){
                       changedConfigIds.add(categoryObj.Id);
                   }
            }
            
            if(! changedConfigIds.isEmpty()){
                Set<Id> assignedCategoryIds = getAssignedCategories(changedConfigIds);
                
                for(Cat_Subcat_Config__c categoryObj : categoryList){
                    if(assignedCategoryIds.contains(categoryObj.Id)){
                        categoryObj.addError('Master items are associated with it. Cannot change the category or subcategory.');
                    }
                }
            }
            
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    public static Set<Id> getAssignedCategories(Set<Id> categoryIds){
        Set<Id> assignedCategoryIds = new Set<Id>();
        List<Master_Item__c> masterItemList = [SELECT Id, Category_Config__c
                                               FROM Master_Item__c
                                               WHERE Category_Config__c IN: categoryIds
                                               LIMIT 50000];        
        
        for(Master_Item__c masterObj : masterItemList){
            assignedCategoryIds.add(masterObj.Category_Config__c);
        }
        return assignedCategoryIds;
    }
    
    public static Set<String> getOldCategories(){
        Set<String> oldCategories = new Set<String>();
        
        List<Cat_Subcat_Config__c> categoryRecords = [SELECT ID, Category__c, Subcategory__c
                                                      FROM Cat_Subcat_Config__c
                                                      WHERE Category__c != null
                                                      AND Subcategory__c != null
                                                      LIMIT 50000];
        
        for(Cat_Subcat_Config__c categoryObj : categoryRecords){
            oldCategories.add(categoryObj.Category__c + categoryObj.Subcategory__c);
        }
        return oldCategories;
    }
    
    public static void sendConfigToMagento(list<Cat_Subcat_Config__c> newconfig, Map<Id, Cat_Subcat_Config__c> oldMap){
        list<Integration_Fields__mdt> magentoFields= quoteFieldsMetadata();
        
        String quoteJSON;
        
        for(Cat_Subcat_Config__c qq: newconfig ){
            if(qq.Config_id_in_Magento__c == oldMap.get(qq.id).Config_id_in_Magento__c)
            {
            quoteJSON = '{';
            for(Integration_Fields__mdt field: magentoFields ) {
                String fieldName = '\"'+ field.DeveloperName + '\"';
                String fieldValue;
                if(field.FieldValue__c.contains('.')){
                    list<String> fieldval=new  list<String>();
                    fieldval=field.FieldValue__c.split('\\.');
                    system.debug('fieldval' + fieldval + ' ' + field.FieldValue__c);
                    fieldValue = '\"'+ qq.getSobject(fieldval[0]).get(fieldval[1]) + '\"';
                }else{
                    fieldValue = '\"'+ qq.get(field.FieldValue__c) + '\"';
                }
                quoteJSON += fieldName + ' : ' + fieldValue + ',';
            }
            String isActive= 'isActive';
            String trueval='true';
            
            String fieldName= '\"'+ isActive + '\"';
            String fieldValue= '\"'+ trueval + '\"';
            quoteJSON += fieldName + ' : ' + fieldValue ;         
            quoteJSON += '}'; 
            }
        }
        if(quoteJSON != null)
        {
            sendconfigToMagento(quoteJSON,newconfig[0].Id);
        }
        
    }
    
        //Rest method
    @future(Callout=true)
    private static void sendconfigToMagento(String jsonforQouteRecords,Id configId){
        
        system.debug(jsonforQouteRecords);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(label.Config_link_for_Magento);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {   System.debug(response.getBody());

        } else { System.debug('Failing');   }
        
    }
    
    
    
    public static void sendConfigToMagentoonCreate(list<Cat_Subcat_Config__c> newconfig){
        list<Integration_Fields__mdt> magentoFields= quoteFieldsMetadata();
        
        String quoteJSON;
        for(Cat_Subcat_Config__c qq: newconfig ){
            quoteJSON = '{';
            for(Integration_Fields__mdt field: magentoFields ) {
                if(field.DeveloperName=='category_name' || field.DeveloperName=='salesforce_id'){
                String fieldName = '\"'+ field.DeveloperName + '\"';
                String fieldValue;
                if(field.FieldValue__c.contains('.')){
                    list<String> fieldval=new  list<String>();
                    fieldval=field.FieldValue__c.split('\\.');
                    system.debug('fieldval' + fieldval + ' ' + field.FieldValue__c);
                    fieldValue = '\"'+ qq.getSobject(fieldval[0]).get(fieldval[1]) + '\"';
                }else{
                    fieldValue = '\"'+ qq.get(field.FieldValue__c) + '\"';
                }
                quoteJSON += fieldName + ' : ' + fieldValue + ',';
                }}
   			quoteJSON = quoteJSON.removeEnd(',');
            quoteJSON += '}'; 
        }
        if(!Test.isRunningTest()){
            sendconfigToMagentoonCreate(quoteJSON,newconfig[0].Id);
        }
        
    }
    
        //Rest method
    @future(Callout=true)
    private static void sendconfigToMagentoonCreate(String jsonforQouteRecords,Id configId){
        
        system.debug(jsonforQouteRecords);
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://demo.availrecovery.com/createcategory.php');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        // Set the body as a JSON object
        request.setBody(jsonforQouteRecords);
        HttpResponse response = http.send(request);
        // Parse the JSON response
        if (response.getStatusCode() == 200) {
            System.debug(response.getBody());
            categoryresponce cr= new categoryresponce();
            cr = (categoryresponce)json.deserialize(response.getbody(),categoryresponce.class);
            System.debug(cr);
            Cat_Subcat_Config__c cs= new Cat_Subcat_Config__c(Id= configId ,Config_id_in_Magento__c= cr.config_id );
            System.debug(configId);
            System.debug(cs); 
            update cs;
        } else {
            System.debug('Failing');
        }
        
    }
    
       //To query all fields to send to different system
    private static list<Integration_Fields__mdt> quoteFieldsMetadata(){
        
        return [Select Label,DeveloperName,Object_Name__c,FieldValue__c  from Integration_Fields__mdt
                where Object_Name__c= : 'Cat_Subcat_Config__c' and Label= : 'MagentoIntegrationConfig'];
    }
    
    public Class categoryresponce{
        public String status {get;set;}
        public String msg {get;set;}
        public String config_id {get;set;}
    }
}