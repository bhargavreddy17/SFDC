@RestResource(urlMapping='/Razor2SFDCLot_service/*')
global class razor_to_SFDC_Lot_service {
    
    @HttpPost
    global static string doPost() {
    RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body ;
        try{
            set<string> lot_set = new set<string>();
            map<string,id> lot_servc_map =new map<string,id>();
            map<String,string> map_lotservc_razor_id =new map<String,String>();
            list<sObject> list_sObject = new list<sObject>();
            List<Database.upsertResult> uResults =new List<Database.upsertResult>();
            list<Lot_Service__c> lot_service_list = new list<Lot_Service__c>();
              list<get_Lotservice_details_wrap> torazor_list =new list<get_Lotservice_details_wrap>();
            if (requestString!=null){
                system.debug('requestString '+requestString);
                razor_to_SFDC_Lot_service_parser data_from_razor = razor_to_SFDC_Lot_service_parser.parse(requestString);   
                for(razor_to_SFDC_Lot_service_parser.Lot_Service lotservc_data:data_from_razor.Lot_Service){
                    lot_set.add(lotservc_data.Lot_service_razor_id);
                }
                list<Lot_Service__c> lot_service_list_queried = [select id,name,Razor_Id__c from Lot_Service__c where Razor_Id__c in :lot_set];
                for(Lot_Service__c lot:lot_service_list_queried){
                    lot_servc_map.put(lot.Razor_Id__c,lot.id);
                }
                for(razor_to_SFDC_Lot_service_parser.Lot_Service lotservc_data:data_from_razor.Lot_Service){
                    
                        Lot_Service__c lot_ser_obj = new Lot_Service__c();
                    if(lot_servc_map.containskey(lotservc_data.Lot_service_razor_id)){
                        lot_ser_obj.Lot_Services__c = lotservc_data.Lot_Number;
                        lot_ser_obj.Unit_Price__c = lotservc_data.Unit_Price;
                        lot_ser_obj.Quantity__c = lotservc_data.Quantity;
                        lot_ser_obj.Description__c = lotservc_data.Description;
                        lot_ser_obj.id = lot_servc_map.get(lotservc_data.Lot_service_razor_id);
                        lot_ser_obj.Service_Type__c = lotservc_data.Service_Type;
                        lot_service_list.add(lot_ser_obj);
                    }else{
                        lot_ser_obj.Lot_Services__c = lotservc_data.Lot_Number;
                        lot_ser_obj.Unit_Price__c = lotservc_data.Unit_Price;
                        lot_ser_obj.Quantity__c = lotservc_data.Quantity;
                        lot_ser_obj.Description__c = lotservc_data.Description;
                        lot_ser_obj.Service_Type__c = lotservc_data.Service_Type;
                        lot_ser_obj.Razor_Id__c = lotservc_data.Lot_service_razor_id;
                        lot_service_list.add(lot_ser_obj);
                    }
                        
                    
                }
                set<Id>Set_mast_id =new Set<Id>();
                if(!lot_service_list.isEmpty()){
                    list_sObject.addall(lot_service_list);
   //                List<Database.upsertResult> uResults =new List<Database.upsertResult>();
                    uResults.addAll(Database.upsert(lot_service_list,false));
                    
                    for(Database.upsertResult result: uResults){
                        Set_mast_id.add(result.getId());
                    }
                    for(lot_service__c lotserv:[select id,name,Razor_Id__c from Lot_Service__c where id in :Set_mast_id]){
                        map_lotservc_razor_id.put(lotserv.id,lotserv.Razor_Id__c);
                        
                    }
                }
  //              list<Lot_Service__c> lot_servc_inserted = [select id,name,Razor_Id__c from Lot_Service__c where id in :Set_mast_id];
                integer i =-1; 
                for(Database.upsertResult result:uResults) {
                 i++;       
                       get_Lotservice_details_wrap wrap_obj = new get_Lotservice_details_wrap();
                        if (result.isSuccess() && result.isCreated()){
                            wrap_obj.Record_id= result.Id;
                            wrap_obj.Object_name= 'lotservice';
                            wrap_obj.Status = 'Created';
                            wrap_obj.Razor_id = map_lotservc_razor_id.containskey(result.Id)?
                                                map_lotservc_razor_id.get(result.Id):' ';
                        }else if(result.isSuccess() && !result.isCreated()){
                            wrap_obj.Record_id= result.Id;
                            wrap_obj.Object_name= 'lotservice';
                            wrap_obj.Status = 'Updated';
                            wrap_obj.Razor_id = map_lotservc_razor_id.containskey(result.getId())?
                                                map_lotservc_razor_id.get(result.getId()):' ';
                        }else{
                            sobject obj = list_sObject[i];
                            system.debug('obj.getSObjectType()'+obj.getSObjectType());
                            wrap_obj.Record_id='';
                            wrap_obj.Razor_id=(string)obj.get('Razor_Id__c');
                            wrap_obj.Status ='NA';
                            wrap_obj.Object_name='lotservice';
                            
                            wrap_obj.error=result.errors[0].message;

                        }
                      torazor_list.add(wrap_obj);
                 }
            }
            
             Return JSON.serialize(torazor_list);
        }catch(DmlException e){
             return e.getMessage();
        }    
    }
    
    public class get_Lotservice_details_wrap{
        public string Object_name{get; set;}
            public String Record_id{get; set;}
            public String Razor_id{get; set;}
            public String Status{get; set;}
            public String error{get; set;} 
    }

}