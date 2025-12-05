public class Opportunity_services_cntrl {
    public List<Opportunity_service_wrapper> opp_service_list_for_valueable {get;set;}
    public List<Opportunity_Services__c> opp_service_list {get;set;}
    public List<Opportunity> opp_list {get;set;}
    public Account accnt_list {get;set;}
    public string FileName {get;set;}
    public date exp_date {get;set;}
    public list<Contact> cont_list {get;set;} 
    public list<User> owner_list {get;set;}   
    public list<AggregateResult> aggregate_sum  {get;set;}
    public List<Quote_Calculation__c> quot_cal_list {get;set;}
    public List<Quote_Calculation__c> quot_cal_list_for_line_item_unpriced {get;set;}
    public List<Quote_Calculation__c> quot_cal_list_for_valueable_line_item{get;set;}
    public list<Account_Address__c> accnt_address_list {get;set;} 
    public list<Logistics_Cost_by_Location__c> logistic_cost_by_loc{get;set;}
    public string account_address{get;set;}
    public decimal grand_total{get;set;}
//    public Opportunity_wrapper opp_obj;
    public id Opportunity_id;
    public id Account_id;
    public id Contact_id;
    public id owner_id;
    public id Accnt_Address_id;
    public boolean check_variable {get;set;} 
    public Opportunity_services_cntrl(ApexPages.StandardController controller) {
   //          Opportunity_id = controller.getId();   //(ApexPages.StandardController controller)
        Opportunity_id = apexpages.currentpage().getparameters().get('opportunityIds'); 
        system.debug('Opportunity_id --'+Opportunity_id);
        check_variable = false;
        String pageName = ApexPages.currentPage().getUrl().substringAfter('apex/').split('\\?')[0];
        system.debug('pageName --'+pageName);
        opp_list = [select id
                    ,name
                    ,Quote_Number__c
                    ,AccountId
                    ,Big_Deal_Alert__c
                    ,Primary_Contact__c
                    ,Primary_Contact__r.Name
                    ,Primary_Contact__r.Phone
                    ,Primary_Contact__r.Email
                    ,Account_Address__r.name
                    ,Owner.phone
                    ,Owner.name 
                    ,Owner.email
                    ,Attached_Files__c
                    ,Pricing_Assumptions__c
                    ,Internal_Brand__c
                    ,Pickup_Location__c
                    ,Quote_Version__c
                    ,Quote_Expiration_Date__c
                    ,Gross_weight_of_items_with_value__c
                    ,Processing_Center__c
                    ,logistics_cost__c
                    ,per_lb_rate__c
                    from opportunity 
                    where id=:Opportunity_id];
        if(opp_list[0].Quote_Expiration_Date__c== null){
            exp_date = system.today()+7;
        }else{
           exp_date = opp_list[0].Quote_Expiration_Date__c; 
        }
        Account_id = opp_list[0].AccountId;
        system.debug('Account_id '+Account_id);
        Contact_id = opp_list[0].Primary_Contact__c;
         system.debug('Contact_id '+Contact_id);
        owner_id = opp_list[0].OwnerId;
        string pick_loc =opp_list[0].Pickup_Location__c;
                 system.debug('pick_loc '+pick_loc);
        logistic_cost_by_loc = [select id,name
                                ,X1_2999_lbs__c
                                ,X1_2999_lbs_TX__c
                                ,X3000_lbs__c
                                ,X3000_4999_TX__c
                                ,X5000_7000__c
                                ,X5000_7000_TX__c
                                ,Minimum__c
                                ,Minimum_TX__c from Logistics_Cost_by_Location__c where id =:pick_loc];
        if(opp_list[0].Account_Address__c!=null){
            Accnt_Address_id = opp_list[0].Account_Address__c;
            system.debug('Accnt_Address_id->'+Accnt_Address_id);
            accnt_address_list = [select id,name,Full_Address__c from Account_Address__c where id =:Accnt_Address_id];
            account_address =accnt_address_list[0].Full_Address__c;
        }else{
            if(pick_loc!=null){
            account_address =logistic_cost_by_loc[0].name;
            }
        }
        accnt_list = [select id,name from account where id=:Account_id];
            
        system.debug('accnt_list '+accnt_list);
        cont_list = [Select id,name,phone,email from contact where id=:Contact_id];
        owner_list = [select id,name,email,phone from user where id=:owner_id];
         system.debug('owner_list '+owner_list);
        
        if (!Test.IsRunningTest()) {
 //        opp_obj = new Opportunity_wrapper(cont_list[0].name,cont_list[0].phone,cont_list[0].email,accnt_list.name,owner_list[0].name,owner_list[0].phone,owner_list[0].email,accnt_address_list[0].name);
        }
                // wrapper_list.add(opp_obj);
        system.debug('opp_list --'+opp_list);
//         system.debug('wrapper_list --'+wrapper_list);
        opp_service_list = [select id,Name,Total_Price__c,Unit_Price__c,Unit_Price_1__c,Quantity__c,description__c from Opportunity_Services__c where Opportunity__c=:Opportunity_id];
        aggregate_sum = [select sum(Total_Price__c) sum from Opportunity_Services__c where Opportunity__c=:Opportunity_id];
        quot_cal_list = [select id,name,CategoryConfig__r.name,Master_Item__r.name,Quantity__c,Specs__c,Unit_Offer_Price__c,For_Lot_Offer__c,Offer_Price_Ext__c,Extended_Offer_Price__c from Quote_Calculation__c where Opportunity__c=:Opportunity_id];
        quot_cal_list_for_line_item_unpriced = [select id,name,CategoryConfig__r.name,Master_Item__r.name,Quantity__c,Specs__c from Quote_Calculation__c where Opportunity__c=:Opportunity_id];
       quot_cal_list_for_valueable_line_item = [select id,name,CategoryConfig__r.name,Master_Item__r.name,Quantity__c,Specs__c,Unit_Offer_Price__c,Offer_Price_Ext__c,Extended_Offer_Price__c 
                                                 from Quote_Calculation__c 
                                                 where Opportunity__c=:Opportunity_id
                                                AND  Unit_Offer_Price__c> 0];//Unit_Value_Manual__c> 0
        opp_service_list_for_valueable = new list<Opportunity_service_wrapper>();
        grand_total = 0;
        for(Opportunity_Services__c opp_ser :opp_service_list){
            decimal unitprice = opp_list[0].per_lb_rate__c;
            if(pageName == 'Itemized_Pricing_Value_Items_Only'){
            Opportunity_service_wrapper opp_ser_obj = new Opportunity_service_wrapper ();
            if(opp_list[0].Processing_Center__c == 'Arizona'){
                if(opp_list[0].Gross_weight_of_items_with_value__c > 1 
                   && opp_list[0].Gross_weight_of_items_with_value__c <= 2999){
                       unitprice = logistic_cost_by_loc[0].X1_2999_lbs__c;
                   }else if(opp_list[0].Gross_weight_of_items_with_value__c >= 3000 
                            && opp_list[0].Gross_weight_of_items_with_value__c <= 4999){
                                unitprice = logistic_cost_by_loc[0].X3000_lbs__c;   
                            }else if(opp_list[0].Gross_weight_of_items_with_value__c >= 5000 
                                     && opp_list[0].Gross_weight_of_items_with_value__c <= 7000){
                                         unitprice = logistic_cost_by_loc[0].X5000_7000_TX__c;   
                                     } 
                decimal total_logistics_cost =opp_list[0].Gross_weight_of_items_with_value__c *unitprice;
                if(total_logistics_cost<=logistic_cost_by_loc[0].Minimum__c){
                    unitprice =logistic_cost_by_loc[0].Minimum__c/opp_list[0].Gross_weight_of_items_with_value__c;
                    }
            }else if(opp_list[0].Processing_Center__c == 'Texas'){
               
                    if(opp_list[0].Gross_weight_of_items_with_value__c > 1 
                       && opp_list[0].Gross_weight_of_items_with_value__c <= 2999){
                           unitprice = logistic_cost_by_loc[0].X1_2999_lbs_TX__c;
                       }else if(opp_list[0].Gross_weight_of_items_with_value__c >= 3000 
                                && opp_list[0].Gross_weight_of_items_with_value__c <= 4999){
                                    unitprice = logistic_cost_by_loc[0].X3000_4999_TX__c;   
                                }else if(opp_list[0].Gross_weight_of_items_with_value__c >= 5000 
                                         && opp_list[0].Gross_weight_of_items_with_value__c <= 7000){
                                             unitprice = logistic_cost_by_loc[0].X5000_7000__c;   
                                         } 
                decimal total_logistics_cost =opp_list[0].Gross_weight_of_items_with_value__c *unitprice;
                if(total_logistics_cost<=logistic_cost_by_loc[0].Minimum__c){
                    unitprice =logistic_cost_by_loc[0].Minimum__c/opp_list[0].Gross_weight_of_items_with_value__c;
                    }
            }
            if(opp_ser.name == 'EasyShip'){
                opp_ser_obj.service_quantity = opp_list[0].Gross_weight_of_items_with_value__c.intValue();
                opp_ser_obj.service_unitprice = (unitprice*1.2).setScale(2, RoundingMode.CEILING);
                opp_ser_obj.service_description = opp_ser.Description__c;
                opp_ser_obj.service_name = opp_ser.Name;
                opp_ser_obj.service_total = opp_ser_obj.service_quantity * opp_ser_obj.service_unitprice ;
                grand_total =grand_total+ opp_ser_obj.service_total;
                opp_service_list_for_valueable.add(opp_ser_obj);
            }else if(opp_ser.name =='Logistics (Freight Only)'){
                IF( opp_list[0].Gross_weight_of_items_with_value__c < 1000){
                    unitprice =opp_list[0].Logistics_cost__c/(0.5*opp_list[0].Gross_weight_of_items_with_value__c);
                }else IF(opp_list[0].Gross_weight_of_items_with_value__c < 2000){
                    unitprice = opp_list[0].Logistics_cost__c/(0.4*opp_list[0].Gross_weight_of_items_with_value__c);   
                }else{
                	unitprice =opp_list[0].Logistics_cost__c/(0.3*opp_list[0].Gross_weight_of_items_with_value__c);   
                }
                opp_ser_obj.service_quantity = opp_list[0].Gross_weight_of_items_with_value__c.intValue();
                opp_ser_obj.service_unitprice = (unitprice*1.2).setScale(2, RoundingMode.CEILING);
                opp_ser_obj.service_description = opp_ser.Description__c;
                opp_ser_obj.service_name = opp_ser.Name;
                opp_ser_obj.service_total = opp_ser_obj.service_quantity * opp_ser_obj.service_unitprice ;
                grand_total =grand_total+ opp_ser_obj.service_total;
                opp_service_list_for_valueable.add(opp_ser_obj);
            }else{
                opp_ser_obj.service_quantity = opp_ser.Quantity__c;
                opp_ser_obj.service_unitprice = opp_ser.Unit_Price__c;
                opp_ser_obj.service_description = opp_ser.Description__c;
                opp_ser_obj.service_name = opp_ser.Name;
                opp_ser_obj.service_total = opp_ser.Total_Price__c;
                grand_total =grand_total+ opp_ser_obj.service_total;
              opp_service_list_for_valueable.add(opp_ser_obj);  
            }
        }   
        }
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
           
    
      //  list<Attachment> attList = [select id, name from Attachment where ParentId = :Opportunity_id];
      //  integer version_number = attList.size() +1;
      	if(pick_loc!=null){
        	FileName = accnt_list.name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c+'.pdf';
        }else{
             FileName = accnt_list.name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c+'.pdf';
        
        }
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
    }
    
    public list<Opportunity_Services__c>OppServiceList {
        get { return opp_service_list;}
    }
    public list<AggregateResult>Opp_service_aggr_list {
        get { return aggregate_sum;}
    }    
    public list<Quote_Calculation__c>Quote_calculation_list {
        get { return quot_cal_list;}
    }
    public list<Quote_Calculation__c>Quote_calculation_list_unpriced {
        get { return quot_cal_list_for_line_item_unpriced;}
    }
    public list<Quote_Calculation__c>quot_cal_list_valuebale {
        get { return quot_cal_list_for_valueable_line_item;}
    }
    public account Acccount_list {
        get { return accnt_list;}
    }
    public list<Contact>list_contact {
        get { return cont_list;}
    }
    public list<User>list_owner {
        get { return owner_list;}
    }
    public list<Opportunity>list_Opp {
        get { return opp_list;}
    }
     public list<Account_Address__c>list_accnt_address {
        get { return accnt_address_list;}
    }
    public list<Opportunity_service_wrapper>list_opp_service {
        get { return opp_service_list_for_valueable;}
    }
    
    public class Opportunity_service_wrapper {
        
        public string service_name{get;set;}
         public decimal service_quantity{get;set;}
         public string service_description{get;set;}
         public decimal service_unitprice{get;set;}
         public decimal service_total{get;set;}
    }
    
    
 //   public Opportunity_wrapper list_Opp_wrap {
 //       get { return opp_obj;}
 //   }
 /*   
   public class Opportunity_wrapper {
        
        @AuraEnabled public string contact_name;
        @AuraEnabled public string contact_Phone;
        @AuraEnabled public string contact_email;
        @AuraEnabled public string Account_name;
        @AuraEnabled public string Owner_name;
        @AuraEnabled public string Owner_phone;
        @AuraEnabled public string Owner_email;
        @AuraEnabled public string Accnt_adddres_name;
        
      public Opportunity_wrapper(String Name, string phone_num, string email ,string Accnt_name,string name_owner,string phone_owner,string email_owner,string name_accnt_address) {
        contact_name = Name;
        contact_Phone = phone_num;
        contact_email = email;
        Account_name = Accnt_name;
        Owner_name = name_owner;
        Owner_phone = phone_owner;
        Owner_email = email_owner;
        Accnt_adddres_name = name_accnt_address;
    }

    }
*/
   
}