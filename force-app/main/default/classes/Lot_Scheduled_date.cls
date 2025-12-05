@RestResource(urlMapping='/Lot_schedule_date/*')
global class Lot_Scheduled_date {
    @HttpPost
    global static string doPost(){
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        system.debug('requestString '+requestString);
        string result ='';
        if(requestString!=null && requestString.length() <10000000){
            Lot_scheduled_date_JSON lot_detail= Lot_scheduled_date_JSON.parse(requestString);
            system.debug('requestString.length()'+requestString.length());
            system.debug('lot_detail '+lot_detail.lots);
            set<String> lot_set =new set<String>();
            map<String,string> lot_date_map =new map<String,string>();
            list<lot__c> updated_lotlist = new list<lot__c>();
            for(Lot_scheduled_date_JSON.lots json_obj :lot_detail.lots){
                lot_set.add(json_obj.lot_Name);
                lot_date_map.put(json_obj.lot_Name,json_obj.Schedule_date);
            }

           list<lot__c> lotlist = [select id,name from Lot__c where name in:lot_set];
           for(lot__c lot:lotlist){
             Lot__c lotobj = new lot__c();
             lotobj.id =  lot.id;
             lotobj.Scheduled_Date__c = Date.parse(lot_date_map.get(lot.name)); 
             updated_lotlist.add(lotobj);  
            }

            if(!updated_lotlist.isEmpty()){
                system.debug('updated_lotlist '+updated_lotlist);
              update updated_lotlist;
              Return JSON.serialize(updated_lotlist);  
            } 
              return '';
        }
          return '';
    }
}