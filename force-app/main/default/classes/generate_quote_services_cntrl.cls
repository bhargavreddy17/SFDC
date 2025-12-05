public class generate_quote_services_cntrl {
    @AuraEnabled
    public static list<Opportunity_Services__c> create_opportunity_services(id oppid){
        system.debug('inside my method');
        system.debug('oppid '+oppid);
        map<id,Opportunity_Services__c> opp_servc_map = new map<id,Opportunity_Services__c>();
        list<Opportunity_Services__c> opp_service_list = new list<Opportunity_Services__c>();
        
        list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                   ,name
                                                                   ,Services__c
                                                                   ,Opportunity_RO__c
                                                                   ,Services_RO__c
                                                                   ,Unit_Price__c
                                                                   ,Total_Price__c
                                                                   ,Quantity__c
                                                                   from Opportunity_Services__c 
                                                                   where Opportunity__c =:oppid ];
        if(!opp_service_existing_list.isEmpty()){
            for(Opportunity_Services__c opp_servc :opp_service_existing_list){
                opp_servc_map.put(opp_servc.Services__c,opp_servc);
            }
            return opp_service_existing_list;
        }
        Opportunity oppobj = [select id,name,Lot_Offer__c,LTL_Customer_Price__c
                              ,LTL_Value_Items_Only_Customer_Price__c ,Gross_Weight__c
                              ,WHTGLV_Customer_Price__c,Logistics_Service_Level__c
                              ,WHTGLV_Value_Items_Only_Customer_Price__c,Per_lb_rate__c,Total_Weight__c,Manual_Lot_Weight__c from opportunity where id =:oppid];
        list<Services__c> list_of_services = [select id,name,Description__c from Services__c 
                                              where Default__c = true];
        List<AggregateResult> quote_calc_list = [SELECT  Sum(Quantity__c) sum_of_quantity
                                                 FROM Quote_calculation__c
                                                 WHERE Opportunity__c =:oppid
                                                 AND CategoryConfig__r.Data_Destruction_Required__c =true
                                                 Group By Opportunity__c];
        system.debug('list_of_services -'+list_of_services);
        for(Services__c ser :list_of_services){
            if(ser.Name =='Buyout Price' && !opp_servc_map.containskey(ser.id)){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                opp_ser_obj.Name = 'Buyout Price';
                opp_ser_obj.Opportunity__c = oppid;
                opp_ser_obj.Description__c = ser.Description__c; 
                opp_ser_obj.Services__c = ser.Id;
                opp_ser_obj.Unit_Price__c = oppobj.Lot_Offer__c;
                opp_ser_obj.Quantity__c = 1;
                opp_service_list.add(opp_ser_obj); 
            }
            if(ser.Name =='Certificate of Disposal' && !opp_servc_map.containskey(ser.id)){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                opp_ser_obj.Name = 'Certificate of Disposal';
                opp_ser_obj.Opportunity__c = oppid;
                opp_ser_obj.Description__c = ser.Description__c;
                opp_ser_obj.Services__c = ser.Id;
                opp_ser_obj.Unit_Price__c = 0;
                opp_ser_obj.Quantity__c = 1;
                opp_service_list.add(opp_ser_obj); 
            }
            if(ser.Name =='Asset Reporting' && !opp_servc_map.containskey(ser.id)){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                opp_ser_obj.Name = 'Asset Reporting';
                opp_ser_obj.Description__c = ser.Description__c;
                opp_ser_obj.Opportunity__c = oppid;
                opp_ser_obj.Services__c = ser.Id;
                opp_ser_obj.Unit_Price__c = 0;
                opp_ser_obj.Quantity__c = 1;
                opp_service_list.add(opp_ser_obj); 
            }
            if(ser.Name =='Serialized Certificate of Data Destruction' && !opp_servc_map.containskey(ser.id)){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                opp_ser_obj.Name = 'Serialized Certificate of Data Destruction';
                opp_ser_obj.Opportunity__c = oppid;
                opp_ser_obj.Description__c = ser.Description__c;
                opp_ser_obj.Services__c = ser.Id;
                opp_ser_obj.Unit_Price__c = 5;
                if(!quote_calc_list.isempty()){
                    opp_ser_obj.Quantity__c = (Decimal)quote_calc_list[0].get('sum_of_quantity');   //must see comments
                }else{
                    opp_ser_obj.Quantity__c =0;
                }
                opp_service_list.add(opp_ser_obj); 
            }
            if(oppobj.Logistics_Service_Level__c=='White glove (equipment must be packed/palletized during pickup)')
            {
                if(ser.Name =='EasyShip' && !opp_servc_map.containskey(ser.id)){
                    Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                    opp_ser_obj.Name = 'EasyShip';
                    opp_ser_obj.Opportunity__c = oppid;
                    opp_ser_obj.Description__c = ser.Description__c;
                    opp_ser_obj.Services__c = ser.Id;
                    if(oppobj.Per_lb_rate__c!=null){
                        opp_ser_obj.Unit_Price__c =oppobj.Per_lb_rate__c+oppobj.Per_lb_rate__c*0.2;
                    }else{
                        opp_ser_obj.Unit_Price__c =0;
                    }
                  /*  if(oppobj.Manual_Lot_Weight__c!=null){
                        opp_ser_obj.Quantity__c = oppobj.Manual_Lot_Weight__c;
                    }
                    else if(oppobj.Gross_Weight__c!=null){
                       opp_ser_obj.Quantity__c = oppobj.Gross_Weight__c; 
                    }else{
                         opp_ser_obj.Quantity__c = 1;  
                    } */
                    opp_ser_obj.Quantity__c = oppobj.Gross_Weight__c;
                    opp_service_list.add(opp_ser_obj); 
                }
            }else{
                if(ser.Name =='Logistics (Freight Only)' && !opp_servc_map.containskey(ser.id)){
                    Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                    opp_ser_obj.Name = 'Logistics (Freight Only)';
                    opp_ser_obj.Opportunity__c = oppid;
                    opp_ser_obj.Description__c = ser.Description__c;
                    opp_ser_obj.Services__c = ser.Id;
                    if(oppobj.LTL_Customer_Price__c!=null){
                        opp_ser_obj.Unit_Price__c =oppobj.LTL_Customer_Price__c;
                    }else{
                        opp_ser_obj.Unit_Price__c =0;
                    } 
                    
                    if(oppobj.Gross_Weight__c!=null){
                       opp_ser_obj.Quantity__c = oppobj.Gross_Weight__c; 
                    }else{
                         opp_ser_obj.Quantity__c = 1;  
                    }
                 
                    opp_service_list.add(opp_ser_obj); 
                }
            }
            if(ser.Name =='Custom Quote Services 1' && !opp_servc_map.containskey(ser.id)){
              //  Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
              //  opp_ser_obj.Name = 'Custom Quote Services 1';
              //  opp_ser_obj.Opportunity__c = oppid;
              //  opp_ser_obj.Description__c = ser.Description__c;
              //  opp_ser_obj.Services__c = ser.Id;
              //  opp_ser_obj.Unit_Price__c = 3; // must pick custom quote services value,check document
              //  opp_ser_obj.Quantity__c = 1;
              //  opp_service_list.add(opp_ser_obj); 
            }
            if(ser.Name =='Custom Quote Services 2' && !opp_servc_map.containskey(ser.id)){
              //  Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
              //  opp_ser_obj.Name = 'Custom Quote Services 2';
              //  opp_ser_obj.Opportunity__c = oppid;
              //  opp_ser_obj.Description__c = ser.Description__c;
              //  opp_ser_obj.Services__c = ser.Id;
              //  opp_ser_obj.Unit_Price__c = 2; // must pick custom quote services value,check document
              //  opp_ser_obj.Quantity__c = 1;  
              //  opp_service_list.add(opp_ser_obj); 
            }
        }
        
        list<Opportunity_Services__c> opp_service_empty_list = new list<Opportunity_Services__c>();
        system.debug('opp_service_list -'+opp_service_list);
        system.debug('size '+opp_service_list.size());
        if(!opp_service_list.isEmpty()){
            insert opp_service_list;
        }
        
        return [select id,name,Services__c,Opportunity_RO__c,Services_RO__c,Unit_Price__c
                ,Total_Price__c,Quantity__c
                from Opportunity_Services__c 
                where Opportunity__c =:oppid  ];
        
    }
    
    @AuraEnabled
    public static string update_Opportunity_Services( Object data ) {
        
        List < Opportunity_Services__c > accsForUpdate = ( List < Opportunity_Services__c > ) JSON.deserialize(
            JSON.serialize( data ),
            List < Opportunity_Services__c >.class
        );
        try {
            update accsForUpdate;
            return 'Success: Account(s) updated successfully';
        }
        catch (Exception e) {
            return 'The following exception has occurred: ' + e.getMessage();
        }
        
    }
    @AuraEnabled
    public static list<Opportunity_Services__c> refresh_data_table(id oppid){
        
        list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                   ,name
                                                                   ,Services__c
                                                                   ,Opportunity_RO__c
                                                                   ,Services_RO__c
                                                                   ,Unit_Price__c
                                                                   ,Total_Price__c
                                                                   ,Quantity__c
                                                                   from Opportunity_Services__c 
                                                                   where Opportunity__c =:oppid ];
        return opp_service_existing_list;   
        
    }
    
    @AuraEnabled
    public static list<Opportunity_Services__c> delete_opp_service_from_table(id opp_servc_id,id oppid){
        
        list<Opportunity_Services__c> opp_service_list = [select id
                                                          ,name
                                                          from Opportunity_Services__c 
                                                          where id =:opp_servc_id ];
        delete opp_service_list;
        
        list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                   ,name
                                                                   ,Services__c
                                                                   ,Opportunity_RO__c
                                                                   ,Services_RO__c
                                                                   ,Unit_Price__c
                                                                   ,Total_Price__c
                                                                   ,Quantity__c
                                                                   from Opportunity_Services__c 
                                                                   where Opportunity__c =:oppid ];
        return opp_service_existing_list;   
    }
    
}