public class create_opp_quote_ser_cntrl {
    @AuraEnabled
    public static void craete_new_service(string opp_id, string Services, string Description, integer Quantity,
                                          decimal unit_price, string name){
                                              system.debug(opp_id);
                                              system.debug(Services);
                                              system.debug(Description);
                                              system.debug(Quantity);
                                              system.debug(unit_price);
                                              system.debug(name);
                                              Opportunity_Services__c oppo_serv =new Opportunity_Services__c();
                                              oppo_serv.Name =name;
                                              oppo_serv.Description__c=Description;
                                              oppo_serv.Opportunity__c=opp_id;
                                              oppo_serv.Services__c=Services;
                                              oppo_serv.Unit_Price__c=unit_price;
                                              oppo_serv.Quantity__c=Quantity;
                                              insert oppo_serv;
                                          }
    @AuraEnabled
    public static  list<services__c> get_services(){
      
        list<services__c> list_of_service = [select id,name,description__c,default__c from services__c];
        system.debug('list_of_service '+list_of_service);
        return list_of_service;
     }
    
    @AuraEnabled
    public static  list<services__c> get_description(id service_id){
         list<services__c> list_of_service = [select id,name,description__c,default__c from services__c where id =:service_id];
        system.debug('list_of_service '+list_of_service);
        return list_of_service;
        
    }
}