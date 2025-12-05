@RestResource(urlMapping='/Razor2SFDC/*')
global class razor_to_SFDC {
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body ;
        try{ 
            string lot_no ='';
            string lot_id ='';
            string lot_status ='';
            string lp_number ='';
            integer items_in_list=0;
            list<torazorwrap> torazor_list =new list<torazorwrap>();
            list<Asset__c> asset_list =new list<Asset__c>();
            List<Lot_Package__c> LPlist = new List<Lot_Package__c>();
            list<sObject> list_sObject = new list<sObject>();
            List<Database.upsertResult> uResults =new List<Database.upsertResult>();
            map<string,string> map_Lot_error =new map<string,string>();
            map<string,string> map_Lot_p_error =new map<string,string>();
            map<string,string> map_Asset_error =new map<string,string>();
            list<Lot__c> lot_list =new list<Lot__c>();
            map<String,string> map_asset_razor_id =new map<String,String>();
            if (requestString!=null && requestString.length() <10000000) {  
                system.debug('requestString.length()'+requestString.length());
                razor_to_SFDC_Parser data_from_razor = razor_to_SFDC_Parser.parse(requestString);
                system.debug('data_from_razor'+data_from_razor);
                for(razor_to_SFDC_Parser.Lots lot_data:data_from_razor.Lots){
                    list<Lot__c> lot_list_ins =new list<Lot__c>();
                    map_Lot_error.put(lot_data.Razor_inbound_order,lot_data.Razor_inbound_order);
                    lot__c lot =new lot__c();
                    if(lot_data.sfdc_lot_number!=''){
                        lot_no =lot_data.sfdc_lot_number;
                    }
                    if(lot_data.sfdc_lot_id!=''){
                        lot_id =lot_data.sfdc_lot_id;
                        lot.id = lot_data.sfdc_lot_id;
                    }
                    if(lot_data.lot_status!=''){
                        if(lot_data.lot_status=='Pending' || lot_data.lot_status=='Scheduled'){
                            lot_status ='Pending';
                            lot.Lot_Status__c ='Pending';
                        }else if(lot_data.lot_status=='Delivered' || lot_data.lot_status=='Partially Received' || lot_data.lot_status=='Received'){
                            lot_status ='Received';
                            lot.Lot_Status__c ='Received';  
                        }else if(lot_data.lot_status=='Settlement Complete'){
                            lot_status ='Complete';
                            lot.Lot_Status__c ='Complete'; 
                        }else if(lot_data.lot_status=='Canceled'){
                            lot_status ='Only Applicable';
                            lot.Lot_Status__c ='Only Applicable'; 
                        }
                    }
                    if(lot_data.Razor_inbound_order!=''){
                        lot.Razor_Id__c = lot_data.Razor_inbound_order;
                    }
                    lot.Quantity__c=1;
                    lot.Processing_Center__c='Texas';
                    system.debug('----------------------------------------------------------------------------');
                    system.debug(lot);
                    lot_list.add(lot);
                    lot_list_ins.add(lot);
                    list_sObject.add(lot);
                    if(!lot_list.isEmpty()){
                        uResults.addAll(Database.upsert(lot_list_ins,false));
                        set<id> set_lp =new set<id>();
                        for(Database.upsertResult result: uResults){
                            set_lp.add(result.getId());
                        }
                        list<lot__C> LPlist1 =[Select id,Razor_Id__c from lot__C where id in:set_lp];
                        for(lot__C result:lot_list){
                            map_asset_razor_id.put(result.id,result.Razor_Id__c);
                        }
                    }
                    set<String> set_lp_id =new set<String>();
                    if(!lot_data.sfdc_lot_package.isEmpty() || !lot_data.Sfdc_asset.isEmpty()){
                        For(razor_to_SFDC_Parser.Sfdc_lot_package  lp:lot_data.sfdc_lot_package){
                            map_Lot_p_error.put(lp.razor_lot_ID,lp.razor_lot_ID);
                            if(lp.razor_lot_ID!=''){
                                set_lp_id.add(lp.razor_lot_ID);
                            }                            }
                        
                        list<Lot_package__c> lot_package_list =[Select id,Razor_Id__c From lot_package__c 
                                                                where Razor_Id__c in :set_lp_id];
                        map<String,String> map_lp_id =new map<String,String>();
                        for(Lot_package__c lp_obj:lot_package_list){
                            map_lp_id.put(lp_obj.Razor_Id__c,lp_obj.id);
                        }
                        if(!lot_data.sfdc_lot_package.isEmpty()){
                            List<Lot_Package__c> LPlist_ins = new List<Lot_Package__c>();
                            For(razor_to_SFDC_Parser.Sfdc_lot_package  lp:lot_data.sfdc_lot_package){
                                if(lp.razor_lot_ID!=''){
                                    lp_number =lp.razor_lot_ID;
                                    if(map_lp_id.containskey(lp_number)){
                                        Lot_Package__c  Lot_P = new Lot_Package__c();
                                        Lot_P.id =map_lp_id.get(lp_number);
                                        Lot_P.Status__c =lp.lp_status;
                                        Lot_p.Razor_Id__c =lp_number;
                                        Lot_p.Razor_Weight__c =decimal.valueOf(lp.razor_weight);
                                        LPlist.add(Lot_P);
                                        LPlist_ins.add(Lot_P);
                                        list_sObject.add(Lot_P);
                                    }
                                    else if(lot_status =='Received' && !map_lp_id.containskey(lp_number)){
                                        Lot_Package__c  Lot_P = new Lot_Package__c(); 
                                        Lot_P.Lot__c  =lot_id;
                                        Lot_p.Razor_Id__c =lp_number;
                                        Lot_P.Status__c =lp.lp_status;
                                        LPlist.add(Lot_P);
                                        LPlist_ins.add(Lot_P);
                                        list_sObject.add(Lot_P);
                                    }
                                    
                                }
                            }
                            if(!LPlist.isEmpty()){
                                items_in_list =LPlist.size()+lot_list.size()-2;
                                uResults.addAll(Database.upsert(LPlist_ins,false));
                                set<id> set_lp =new set<id>();
                                for(Database.upsertResult result: uResults){
                                    set_lp.add(result.getId());
                                }
                                list<Lot_Package__c> LPlist1 =[Select id,Razor_Id__c from Lot_Package__c where id in:set_lp];
                                for(Lot_Package__c result:LPlist){
                                    map_asset_razor_id.put(result.id,result.Razor_Id__c);
                                }
                            }
                        }
                        For(razor_to_SFDC_Parser.Sfdc_asset  asset:lot_data.Sfdc_asset){
                            set_lp_id.add(asset.razor_lot_ID);
                        }
                        list<Lot_package__c> lot_package_list_razor =[Select id,Lot__c,Razor_Id__c From lot_package__c 
                                                                      where Razor_Id__c in :set_lp_id];
                        map<String,Lot_package__c> map_lp_id_razor =new map<String,Lot_package__c>();
                        for(Lot_package__c lp_obj:lot_package_list_razor){
                            map_lp_id_razor.put(lp_obj.Razor_Id__c,lp_obj);
                        }
                        if(!lot_data.Sfdc_asset.isEmpty()){
                            set<String> set_of_master_item =new set<String>();
                            set<String> Set_asset_razor_id =new set<String>();
                            set<String> Set_master_item_id =new set<String>();
                            For(razor_to_SFDC_Parser.Sfdc_asset  asset:lot_data.Sfdc_asset){
                                if(asset.part_number!= null && asset.part_number.contains(asset.manufacturer)){
                                    set_of_master_item.add(asset.part_number);
                                }else{
                                    set_of_master_item.add(asset.manufacturer+' '+asset.part_number);
                                }
                                Set_asset_razor_id.add(asset.razor_ID);
                                Set_master_item_id.add(asset.sfdc_itemid);
                            }
                            list<asset__c> asset_list_razor =[select id,Razor_Id__c 
                                                              from Asset__c where Razor_Id__c in :Set_asset_razor_id];
                            Map<String,Asset__c> map_asset =new Map<String,Asset__c>();
                            for(Asset__c Ast:asset_list_razor){
                                map_asset.put(Ast.Razor_Id__c,Ast);
                            }
                          //  list<Master_item__c> master_list =[Select id,name,Part_Number_Manufacturer__c,Category_Config__c from Master_Item__c 
                          //                                     where Part_Number_Manufacturer__c in:set_of_master_item or Name in:set_of_master_item];
                            list<Master_item__c> master_list =[Select id,name,Part_Number_Manufacturer__c,Category_Config__c from Master_Item__c 
                                                               where Id in:Set_master_item_id];
                            List<Category_Defects__c> defects =[select id,name,Category_Config__c 
                                                                from Category_Defects__c];
                            Map<String,Category_Defects__c> map_of_defects =new map<String,Category_Defects__c>();
                            for(Category_Defects__c defect:defects){
                                map_of_defects.put(defect.Category_Config__c+defect.name,defect);
                            }
                            map<String,Master_item__c> map_master_item =new map<String,Master_item__c>();
                            for(Master_item__c master_item:master_list){
                                //  map_master_item.put(master_item.Part_Number_Manufacturer__c,master_item);
                              //  map_master_item.put(master_item.Name,master_item);
                                map_master_item.put(master_item.Id,master_item);
                            }
                            set<String> defects_to_create =new set<String>();
                            For(razor_to_SFDC_Parser.Sfdc_asset  asset:lot_data.Sfdc_asset){
                                if(asset.defects!='' && asset.defects!=null){
                                    List<String> defect_list = asset.defects.split(',');
                                    if(map_master_item.Containskey(asset.manufacturer+' '+asset.part_number)){
                                        string category_name =map_master_item.get(asset.manufacturer+' '+asset.part_number).Category_Config__c;
                                        for(string defct:defect_list){
                                            if(!map_of_defects.containskey(category_name+defct)){
                                                defects_to_create.add(category_name+','+defct);
                                            }
                                        }
                                    }else{
                                        string category_name =map_master_item.get(asset.sfdc_itemid).Category_Config__c;
                                        for(string defct:defect_list){
                                            if(!map_of_defects.containskey(category_name+defct)){
                                                defects_to_create.add(category_name+','+defct);
                                            }
                                        }
                                    }
                                }
                            }
                            list<Category_Defects__c> cat_defects_list= new list<Category_Defects__c>();
                            if(!defects_to_create.isEmpty()){
                                for(String dft:defects_to_create){
                                    List<String> defect_list = dft.split(',');
                                    Category_Defects__c cat_defects= new Category_Defects__c();
                                    cat_defects.name = defect_list[1];
                                    cat_defects.Category_Config__c= defect_list[0];
                                    cat_defects_list.add(cat_defects);
                                } 
                            }
                            if(!cat_defects_list.isEmpty()){
                                insert cat_defects_list;
                            }
                            For(razor_to_SFDC_Parser.Sfdc_asset  asset:lot_data.Sfdc_asset){
                                string asset_stage ='';
                                if(asset.stage=='Data Collection' || asset.stage=='Data Destruction' 
                                   || asset.stage=='Detag' || asset.stage=='Grading'
                                   || asset.stage=='Part Harvest' || asset.stage=='Repair'
                                   || asset.stage=='Need Review' || asset.stage=='eXp Deployment Non Imaged'
                                   || asset.stage=='eXp Deployment Imaged' || asset.stage=='Phones Awaiting Unlock'
                                   || asset.stage=='Awaiting Unlock' || asset.stage=='Pending Test' || asset.stage=='Testing and Data Destruction'){
                                       asset_stage ='Testing and Data Destruction';
                                   }else if(asset.stage=='Resale'){
                                       asset_stage ='Resale';
                                   }else if(asset.stage=='Scrap' || asset.stage=='Recycle'){
                                       asset_stage ='Recycle';
                                   }else if(asset.stage=='Not Found'){
                                       asset_stage ='Not Found';
                                   }else if(asset.stage=='Quality Check' || asset.stage=='QC'){
                                       asset_stage ='QC';
                                   }
                                map_Asset_error.put(asset.razor_ID,asset.razor_ID);
                                if(!map_asset.containskey(asset.razor_ID)){
                                    Asset__c asset_obj =new Asset__c();
                                    asset_obj.Lot_No__c =map_lp_id_razor.Containskey(asset.razor_lot_ID) ? map_lp_id_razor.get(asset.razor_lot_ID).Lot__c:null;
                                    asset_obj.Lot_Package__c =map_lp_id_razor.Containskey(asset.razor_lot_ID) ? map_lp_id_razor.get(asset.razor_lot_ID).Id : null;
                                  //  if(!asset.part_number.contains(asset.manufacturer)){
                                  //      asset_obj.Model__c =map_master_item.Containskey(asset.manufacturer+' '+asset.part_number) ? map_master_item.get(asset.manufacturer+' '+asset.part_number).Id:null;
                                  //      asset_obj.Category_Config__c =map_master_item.Containskey(asset.manufacturer+' '+asset.part_number)?map_master_item.get(asset.manufacturer+' '+asset.part_number).Category_Config__c:null;
                                  //  }else{
                                        asset_obj.Model__c =map_master_item.Containskey(asset.sfdc_itemid) ? map_master_item.get(asset.sfdc_itemid).Id:null;
                                        asset_obj.Category_Config__c =map_master_item.Containskey(asset.sfdc_itemid)?map_master_item.get(asset.sfdc_itemid).Category_Config__c:null;
                                  //  }
                                    asset_obj.Asset_Stage__c =asset_stage;
                                    asset_obj.Razor_Id__c =asset.razor_ID;
                                    asset_obj.Serial_Number__c =asset.serial_number;
                                    if(asset.defects!='' && asset.defects!=null){
                                    asset_obj.Defects__c =asset.defects.replaceAll(',', ';');
                                    }
                                    asset_list.add(asset_obj);
                                    list_sObject.add(asset_obj);
                                }else{
                                    Asset__c asset_obj =new Asset__c();
                                    asset_obj.Asset_Stage__c =asset_stage;
                                    asset_obj.id =map_asset.get(asset.razor_ID).id;
                                    asset_obj.Razor_Id__c =asset.razor_ID;
                                    asset_list.add(asset_obj);
                                    list_sObject.add(asset_obj);
                                }
                            }
                            
                        }
                    }
                }
                if(!asset_list.isEmpty()){
                    system.debug('asset_list--'+asset_list.size());
                    if(asset_list.Size()<5){
                        uResults.addAll(Database.upsert(asset_list,false));
                        /*   for(Asset__c ast:asset_list){
list<Asset__c> ast_list =new list<Asset__c>();
ast_list.add(ast);
uResults.addAll(Database.upsert(ast_list,false));
} */
                        set<id> set_lp =new set<id>();
                        for(Database.upsertResult result: uResults){
                            set_lp.add(result.getId());
                        }
                        list<Asset__C> LPlist1 =[Select id,Razor_Id__c from Asset__C where id in:set_lp];
                        for(Asset__C result:asset_list){
                            map_asset_razor_id.put(result.id,result.Razor_Id__c);
                        }
                    }else if(asset_list.Size()>4){
                        database.executeBatch(new batch_asset_update(asset_list,items_in_list,list_sObject,map_asset_razor_id),10);
                    }
                }
                if(!lot_list.isEmpty()){
                    integer i =-1;
                    for(Database.upsertResult result:uResults) {
                        i++;
                        torazorwrap to_razor_obj =new torazorwrap();
                        if (result.isSuccess() && result.isCreated()){
                            to_razor_obj.Record_id=result.Id;
                            if(result.Id.getSObjectType().getDescribe().getName() =='Asset__c'){
                                to_razor_obj.Object_name='asset';
                            }else if(result.Id.getSObjectType().getDescribe().getName() =='Lot_Package__c'){
                                to_razor_obj.Object_name='lotpackage';
                            }else if(result.Id.getSObjectType().getDescribe().getName() =='Lot__c'){
                                to_razor_obj.Object_name='lot';
                            }
                            to_razor_obj.Razor_id=map_asset_razor_id.containskey(result.Id)?
                                map_asset_razor_id.get(result.getId()):' ';
                            to_razor_obj.Status ='Created';
                        }
                        else if(result.isSuccess() && !result.isCreated()){
                            to_razor_obj.Record_id=result.Id;
                            if(result.Id.getSObjectType().getDescribe().getName() =='Asset__c'){
                                to_razor_obj.Object_name='asset';
                            }else if(result.Id.getSObjectType().getDescribe().getName() =='Lot_Package__c'){
                                to_razor_obj.Object_name='lotpackage';
                            }else if(result.Id.getSObjectType().getDescribe().getName() =='Lot__c'){
                                to_razor_obj.Object_name='lot';
                            }
                            to_razor_obj.Razor_id=map_asset_razor_id.containskey(result.Id)?
                                map_asset_razor_id.get(result.getId()):' ';
                            to_razor_obj.Status ='Updated';
                        }else{
                            system.debug('list_sObject -- '+list_sObject.size()+'--  i--' + i);
                            
                            sobject obj = list_sObject[i];
                            system.debug('obj.getSObjectType()'+obj.getSObjectType());
                            to_razor_obj.Record_id='';
                            to_razor_obj.Razor_id=(string)obj.get('Razor_Id__c');
                            to_razor_obj.Status ='NA';
                            if(obj.getSObjectType() ==Schema.Asset__c.getSObjectType()){
                                to_razor_obj.Object_name='asset';
                            }else if(obj.getSObjectType() ==Schema.Lot_Package__c.getSObjectType()){
                                to_razor_obj.Object_name='lotpackage';
                            }else if(obj.getSObjectType() ==Schema.Lot__c.getSObjectType()){
                                to_razor_obj.Object_name='lot';
                            }
                            to_razor_obj.error=result.errors[0].message;
                            system.debug('result.errors[0] ---------------------------------------------'+result);
                        }
                        torazor_list.add(to_razor_obj);
                    }
                    if(!LPlist.isEmpty() && asset_list.isEmpty()){
                        torazorwrap to_razor_obj =new torazorwrap();
                        to_razor_obj.error ='No Asset in the list';
                        torazor_list.add(to_razor_obj);
                        return Json.serialize(torazor_list);
                    }
                    if(LPlist.isEmpty()){
                        torazorwrap to_razor_obj =new torazorwrap();
                        to_razor_obj.error ='Associated Lot Package is not defined in lot package section';
                        torazor_list.add(to_razor_obj);
                        return Json.serialize(torazor_list);
                    }
                }
            }
            return Json.serialize(torazor_list);
        }
        catch(DmlException e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            return Json.serialize(e);
        }
    }
    public class torazorwrap{
        public string Object_name{get; set;}
        public String Record_id{get; set;}
        public String Razor_id{get; set;}
        public String Status{get; set;}
        public String error{get; set;}
    }
    @HttpGet
    global static String getItem(){
        RestRequest req = RestContext.request;
        List<Lot__c> lotList;
        list<lot_list> list_for_return =new list<lot_list>();
        RestResponse res = new RestResponse();
        RestContext.response = res;
        String dt = req.requestURI.substring(req.requestURI.lastIndexOf('_')+1).replaceAll('T',' ');
        system.debug('dt----'+dt);
        DateTime Start_date_rzr;
        if(!dt.contains('Razor2SFDC')){
            Start_date_rzr = DateTime.valueOf(dt);
        }
        String dt1 = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1).replaceAll('T',' ');
        DateTime End_date_rzr = DateTime.valueOf(dt1);
        try{
            if(Start_date_rzr!=null){
                lotList = [SELECT Id,Name,Account__r.name,Account__c,contact__c,contact__r.name,OwnerId,Sales_Rep__r.Name,Pickup_Address__r.name,Ship_Address__r.name
                           ,Weight__c, Estimated_Weight_lbs__c,Shipping_Vendor__c,Actual_Shipping_Charges__c,Work_Instruction__c
                           ,Pickup_Date__c, lastmodifieddate,Customer_Expectation__c,Razor_Id__c,Calculate_Settlement_By__c,
                           Internal_brand__c,Opportunity__c,Opportunity__r.Logistics_Service_Level__c,Razor_Last_Updated__c FROM Lot__c where Processing_Center__c ='Texas' and Razor_Last_Updated__c >:End_date_rzr And Razor_Last_Updated__c<=:Start_date_rzr];
            }else{
                lotList = [SELECT Id,Name,Account__r.name,Account__c,contact__c,contact__r.name,OwnerId,Sales_Rep__r.Name,Pickup_Address__r.name,Ship_Address__r.name
                           ,Weight__c, Estimated_Weight_lbs__c,Shipping_Vendor__c,Actual_Shipping_Charges__c,Work_Instruction__c
                           ,Pickup_Date__c, lastmodifieddate,Customer_Expectation__c,Razor_Id__c,Calculate_Settlement_By__c,
                           Internal_brand__c,Opportunity__c,Opportunity__r.Logistics_Service_Level__c,Razor_Last_Updated__c FROM Lot__c where Processing_Center__c ='Texas' and Razor_Last_Updated__c >:End_date_rzr];
            }
            system.debug('lotList.size()'+lotList.size());
            system.debug('lotList '+lotList);
            set<Id> Set_user_id =new set<Id>();
            set<Id> Set_opp_id = new set<Id>();
            map<Id,list<Quote_Calculation__c>> map_quote_calc = new map<Id,list<Quote_Calculation__c>>();
            for(Lot__c lot:lotList){
                Set_user_id.add(lot.OwnerId);
                Set_opp_id.add(lot.Opportunity__c); 
            }
            system.debug('Set_opp_id'+Set_opp_id);
          //  map<id,user> map_user =new map<id,user>([select id,name,Razor_User_Id__c from user]);
            string opportunity = '';
            list<Quote_Calculation__c> quote_temp_list = new list<Quote_Calculation__c>();
            list<Quote_Calculation__c> quote_calc_list = [SELECT Master_Item__c,CategoryConfig__r.name,
                                                          Specs__c,Quantity__c,Offer_Price__c,Extended_Offer_Price__c,
                                                          Unit_Offer_Price__c,Opportunity__c,Unit_Value_Manual__c FROM Quote_Calculation__c where Opportunity__c in:Set_opp_id order by Opportunity__c];
            system.debug('quote_calc_list'+quote_calc_list);
            for(Quote_Calculation__c qot:quote_calc_list){
                if(opportunity!=''){
                    if(opportunity != qot.Opportunity__c){
                        quote_temp_list.clear();
                    }
                }
                quote_temp_list.add(qot);  
                map_quote_calc.put(qot.Opportunity__c,new list<Quote_Calculation__c>(quote_temp_list));
                opportunity = qot.Opportunity__c;
            }
            system.debug('map_quote_calc - '+map_quote_calc);
            for(Lot__c lot:lotList){
                lot_list lot_obj =new lot_list();
                lot_obj.lot_name =lot.Name;
                lot_obj.lot_id =lot.Id;
                lot_obj.Account_id =lot.Account__c;
                lot_obj.Account_name =lot.Account__r.name;
                lot_obj.contact_id =lot.contact__c;
                lot_obj.contact_name =lot.contact__r.name;
                lot_obj.logistic_service_level =lot.Opportunity__r.Logistics_Service_Level__c;
                lot_obj.Pickup_Address_Name =lot.Pickup_Address__r.Name;
               // lot_obj.owner_name =map_user.get(lot.OwnerId).Razor_User_Id__c;
                lot_obj.owner_name =label.razor_sales_rep;
               // lot_obj.sales_rep_name =map_user.get(lot.Sales_Rep__c).Razor_User_Id__c;
                lot_obj.sales_rep_name =label.razor_sales_rep;
                lot_obj.Ship_Address_Name =lot.Ship_Address__r.Name;
                if(lot.Weight__c!=null && lot.Weight__c!=0){
                    lot_obj.Estimated_Weight_lbs =lot.Weight__c;
                }else if(lot.Estimated_Weight_lbs__c!=null && lot.Estimated_Weight_lbs__c!=0){
                    lot_obj.Estimated_Weight_lbs =lot.Estimated_Weight_lbs__c;
                }else{
                    lot_obj.Estimated_Weight_lbs =1;
                }                
                lot_obj.Shipping_Vendor =lot.Shipping_Vendor__c;
                //  lot_obj.Actual_Shipping_Charges =lot.Actual_Shipping_Charges__c;
                lot_obj.Work_Instruction =lot.Work_Instruction__c;
                lot_obj.lastmodifieddate =lot.LastModifiedDate;
                lot_obj.razor_last_updated=lot.Razor_Last_Updated__c;
                lot_obj.Customer_Expectation =lot.Customer_Expectation__c;
                lot_obj.Inbound_Order_Number_RZR =lot.Razor_Id__c;
                lot_obj.Pickup_Date =lot.Pickup_Date__c;
                lot_obj.Calculate_settlement_by =lot.Calculate_Settlement_By__c;
                list<quote> quote_list = new list<quote>(); 
                if(map_quote_calc.containskey(lot.Opportunity__c)){
                    system.debug('map_quote_calc.get(lot.Opportunity__c)'+map_quote_calc.get(lot.Opportunity__c));
                    for(Quote_Calculation__c qot_calc:map_quote_calc.get(lot.Opportunity__c)){
                        quote quote_calc_obj = new quote();
                        quote_calc_obj.quote_id = qot_calc.id; 
                        quote_calc_obj.quote_category = qot_calc.CategoryConfig__r.name; 
                        quote_calc_obj.quote_master_item = qot_calc.Master_Item__c; 
                        quote_calc_obj.quote_specs = qot_calc.Specs__c; 
                        quote_calc_obj.quote_quantity = qot_calc.Quantity__c;
                        quote_calc_obj.quote_unit_offer_price = qot_calc.Unit_Offer_Price__c;
                        quote_calc_obj.quote_extended_value = qot_calc.Extended_Offer_Price__c;
                        quote_calc_obj.quote_unit_value =qot_calc.Unit_Value_Manual__c;
                        quote_list.add(quote_calc_obj);
                    }                    
                }
                lot_obj.quote = quote_list;
                if(lot.Internal_brand__c=='Avail Recovery'){
                    lot_obj.warehouse_location_Id =label.Avail_recovery_warehouse;
                }
                if(lot.Internal_brand__c=='Teladvance'){
                    lot_obj.warehouse_location_Id =label.teladvance_warehouse;
                }
                list_for_return.add(lot_obj);
            }
            res.responseBody = Blob.valueOf(JSON.serialize(list_for_return));
        } catch(Exception e){
            System.debug('Error:  ' + e.getMessage());
        }
        return JSON.serialize(list_for_return);
    }
    public class lot_list{
        public string lot_name{get; set;}
        public String lot_id{get; set;}
        public String Account_id{get; set;}
        public String Account_name{get; set;}
        public String owner_name{get; set;}
        public String sales_rep_name{get; set;}
        public String Pickup_Address_Name{get; set;}
        public string Ship_Address_Name{get; set;}
        public Decimal Estimated_Weight_lbs{get; set;}
        public String Shipping_Vendor{get; set;}
        // public Decimal Actual_Shipping_Charges{get; set;}
        public Datetime Pickup_Date{get; set;}
        public String Work_Instruction{get; set;}
        public Datetime lastmodifieddate{get; set;}
        public Datetime razor_last_updated{get; set;}
        public String Customer_Expectation{get; set;}
        public String Calculate_settlement_by{get; set;}
        public String Inbound_Order_Number_RZR{get; set;}
        public String warehouse_location_Id{get; set;}
        public String contact_id{get; set;}
        public String contact_name{get; set;}
        public String logistic_service_level{get; set;}
        public list<quote> quote;
     }
        public class quote{
            public String quote_id{get; set;}
            public String quote_category{get; set;}
            public String quote_master_item{get; set;}
            public String quote_specs{get; set;}
            public decimal quote_quantity{get; set;}
            public decimal quote_unit_offer_price{get; set;}
            public decimal quote_extended_value{get; set;}
            public decimal quote_unit_value{get; set;}
        }
}