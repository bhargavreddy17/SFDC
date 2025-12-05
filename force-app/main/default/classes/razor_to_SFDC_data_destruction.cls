@RestResource(urlMapping='/Razor2SFDCdatadestruction/*')
global class razor_to_SFDC_data_destruction {
    @HttpPost
    global static string doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body ;
        try{
            if (requestString!=null) {
                razor_to_SFDC_data_destruction_parsor razor_to_sfdc_destruction = razor_to_SFDC_data_destruction_parsor.parse(requestString);
                system.debug('razor_to_sfdc_destruction'+razor_to_sfdc_destruction);
                List<Asset_Data_Destruction__c> List_Asdd = new List<Asset_Data_Destruction__c>();
                for(razor_to_SFDC_data_destruction_parsor.Data_Destruction asdd:razor_to_sfdc_destruction.Data_Destruction){
                    Asset_Data_Destruction__c Asdd_obj = new Asset_Data_Destruction__c();
                    Asdd_obj.Asset__c=asdd.Asset;
                    Asdd_obj.Erasure_Status__c=asdd.Erasure_Status;
                    Asdd_obj.HDDSerialNo__c=asdd.HDDSerialNo;
                    Asdd_obj.Erasure_Date__c=system.now();
                    Asdd_obj.Erasure_Method__c=asdd.Erasure_Method;
                    Asdd_obj.Lot_No__c=asdd.Lot_No;
                    Asdd_obj.Erasure_Source__c=asdd.Erasure_Source;
                    Asdd_obj.Tested_By__c = asdd.Tested_By;
                    
                    List_Asdd.add(Asdd_obj);
                }
                if(!List_Asdd.isEmpty()){
                    system.debug('List_Asdd '+List_Asdd);  
                    insert List_Asdd;
                    return Json.serialize(' Data destruction - '+List_Asdd);
                }               
            }  
            return null;
        }catch(DmlException e){
            System.debug('The following exception has occurred: ' + e.getMessage());
            return Json.serialize(e);
        }
    }
}