@RestResource(urlMapping='/Razor2SFDC_quote/*')
global class razor_to_SFDC_quote {
    @HttpGet
    global static String getItem(){
        RestRequest req = RestContext.request;
        List<Quote_Calculation__c> quote_cal_List;
        list<quote_cal_list> list_for_return =new list<quote_cal_list>();
        RestResponse res = new RestResponse();
        RestContext.response = res;
        String dt = req.requestURI.substring(req.requestURI.lastIndexOf('_')+1).replaceAll('T',' ');
        system.debug('dt----'+dt);
        DateTime Start_date_rzr;
        if(!dt.contains('Razor2SFDC_quote')){
            Start_date_rzr = DateTime.valueOf(dt);
        }
        String dt1 = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1).replaceAll('T',' ');
        DateTime End_date_rzr = DateTime.valueOf(dt1);
        try{
            if(Start_date_rzr!=null){
                quote_cal_List = [SELECT Master_Item__c,Quantity__c,Offer_Price__c,Opportunity__c FROM Quote_Calculation__c where createddate  >:End_date_rzr And createddate <=:Start_date_rzr ]; //where createddate  >:End_date_rzr And createddate <=:Start_date_rzr
            }
            system.debug('Quote_Calculation__c.size()'+quote_cal_List.size());
            set<Id> Set_opp_id =new set<Id>();
            for(Quote_Calculation__c qot:quote_cal_List){
                Set_opp_id.add(qot.Opportunity__c);
            }
            map<id,lot__c> lot_map = new map<id,lot__c>();
            list<lot__c> lot_list =[select id,name,opportunity__c from lot__c where opportunity__c in:Set_opp_id];
            for(lot__c lot:lot_list){
                lot_map.put(lot.opportunity__c,lot);
            }
           
            for(Quote_Calculation__c qot:quote_cal_List){
              quote_cal_list quote_obj = new quote_cal_list();
               if(lot_map.containskey(qot.Opportunity__c)){
                quote_obj.quote_id = qot.id; 
                quote_obj.quote_quantity = qot.Quantity__c;
                quote_obj.quote_offer_price = qot.Offer_Price__c;
                quote_obj.lot_name = lot_map.get(qot.Opportunity__c).name;    
                
                list_for_return.add(quote_obj);
            }
            }     
            res.responseBody = Blob.valueOf(JSON.serialize(list_for_return));
        } catch(Exception e){
            System.debug('Error:  ' + e.getMessage());
        }
        return JSON.serialize(list_for_return);
    }
    public class quote_cal_list{
        public string lot_name{get; set;}
        public String quote_id{get; set;}
        public decimal quote_quantity{get; set;}
        public decimal quote_offer_price{get; set;}
        
    }

}