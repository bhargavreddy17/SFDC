@RestResource(urlMapping='/SalesOrderRazor/*')
global class razor_to_sfdc_salesorder {
    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        string result ='';
        if(requestString!=null && requestString.length() <10000000){
            razor_to_sfdc_salesorder_JSON SO_detail= razor_to_sfdc_salesorder_JSON.parse(requestString);
            set<String> set_sales_order =new set<String>();
            set<String> set_contact =new set<String>();
            set<String> set_account =new set<String>();
            map<String,integer> no_package =new map<String,Integer>();
            for(razor_to_sfdc_salesorder_JSON.Salesorder razor_json_obj :SO_detail.Salesorder){
                set_sales_order.add(razor_json_obj.razor_salesorder);
                set_contact.add(razor_json_obj.contact_name);
                set_account.add(razor_json_obj.account_Id);
                no_package.put(razor_json_obj.razor_salesorder,razor_json_obj.sfdc_package.Size());
            }
            list<Database.upsertResult> so_list= createSalesOrder(SO_detail,set_sales_order,set_contact,set_account,no_package);
            result=update_asset(SO_detail,so_list);
            return result;
        }
        return result;
    }
    public static list<Database.upsertResult> createSalesOrder(razor_to_sfdc_salesorder_JSON SO_detail,set<String> set_sales_order,set<String> set_contact,set<String> set_account,map<string,Integer> no_package){
        list<Account> list_account =[select id, name from Account where Id in:set_account];
      //  list<Contact> list_contact =[select id, name from Contact where Name in:set_contact];
        list<Sales_Order__c> list_sales_order =[select id, Razor_Id__c from Sales_Order__c where Razor_Id__c in:set_sales_order];
        list<Sales_Order__c> list_sales_order_create = new list<Sales_Order__c>();
        map<String,Id> map_account =new map<String,Id>();
        map<String,Id> map_contact =new map<String,Id>();
        map<String,Id> map_sales_order =new map<String,Id>();
        List<Database.upsertResult> uResults =new List<Database.upsertResult>();
        for(Account Acc_obj:list_account){
            map_account.put(Acc_obj.Id,Acc_obj.Id);
        }
      //  for(Contact con_obj:list_contact){
         //   map_contact.put(con_obj.Name,con_obj.Id);
      //  }
        if(!list_sales_order.isEmpty()){
            for(Sales_Order__c order_obj:list_sales_order){
                map_sales_order.put(order_obj.Razor_Id__c,order_obj.Id);
            }
        }
        
        for(razor_to_sfdc_salesorder_JSON.Salesorder razor_json_obj :SO_detail.Salesorder){           
            if(!map_sales_order.containskey(razor_json_obj.razor_salesorder)){
                Sales_Order__c so= new Sales_Order__c(Account__c= map_account.get(razor_json_obj.account_Id),
                                                    //  Contact__c= map_contact.get(razor_json_obj.contact_name),
                                                      Type__c = razor_json_obj.salesorder_type,
                                                      SO_Stage__c = razor_json_obj.salesorder_stage,
                                                      Razor_Id__c = razor_json_obj.razor_salesorder,
                                                      SODate__c= Date.today());
                list_sales_order_create.add(so);
            }else{
                Sales_Order__c so= new Sales_Order__c(
                    Razor_Id__c = razor_json_obj.razor_salesorder,
                    SO_Stage__c = razor_json_obj.salesorder_stage,
                    Id = map_sales_order.get(razor_json_obj.razor_salesorder)
                );
                list_sales_order_create.add(so);
                
            }
        }
        if(!list_sales_order_create.isEmpty()){
            //upsert list_sales_order_create;
            uResults.addall(Database.upsert(list_sales_order_create,false));
            set<Id> salesorder_id =new set<Id>();
            map<String,Id> map_so =new map<String,Id>();
            for(Sales_Order__c so_obj:list_sales_order_create){
                salesorder_id.add(so_obj.id);
                map_so.put(so_obj.Razor_Id__c,so_obj.id);
            }
            map<String,String> map_so_package =new map<String,String>();
            List<SO_Package__c> lstSOPackages_old =[Select id,Razor_Id__c from SO_Package__c where Sales_Order__c in:salesorder_id];
            for(SO_Package__c so_package_obj:lstSOPackages_old){
                map_so_package.put(so_package_obj.Razor_Id__c,so_package_obj.Id);
            }
            List<SO_Package__c> lstSOPackages = new  List<SO_Package__c>();
            for(razor_to_sfdc_salesorder_JSON.Salesorder razor_json_obj :SO_detail.Salesorder){
                set<String> set_sopackge =new set<String>();
                for(razor_to_sfdc_salesorder_JSON.Sfdc_package package_obj:razor_json_obj.Sfdc_package){
                    set_sopackge.add(package_obj.package_number);
                }
                for(string package_obj:set_sopackge){
                    SO_Package__c Sopackage =new SO_Package__c();
                    if(!map_so_package.containsKey(package_obj)){
                        
                        Sopackage.Sales_Order__c =map_so.get(razor_json_obj.razor_salesorder);
                        Sopackage.Razor_Id__c =package_obj;
                        lstSOPackages.add(Sopackage);
                    }else{
                        Sopackage.id =map_so_package.get(package_obj);
                        lstSOPackages.add(Sopackage);
                    }
                }
            }
            if(!lstSOPackages.isEmpty()){
               // Database.upsert(lstSOPackages,false);
                uResults.addall(Database.upsert(lstSOPackages,false));
            }
            return uResults;
        }
        return uResults;
    }
    public static string update_asset(razor_to_sfdc_salesorder_JSON SO_detail,list<Database.upsertResult> sales_order_list_result){
        set<String> set_asset_razor_id =new set<String>();
        set<String> set_So_razor =new set<String>();
        set<String> set_stage = new set<String>();
        List<Asset__c> list_asset_razor =new list<Asset__c>();
        list<torazorwrap> torazor_list =new list<torazorwrap>();
        List<Database.upsertResult> uResults =new List<Database.upsertResult>();
        uResults.addall(sales_order_list_result);
        Map<String,Id> map_asset_razor_id =new Map<String,Id>();
        Map<Id,Asset__c> map_asset_razor_id_internal =new Map<Id,Asset__c>();
        for(razor_to_sfdc_salesorder_JSON.Salesorder razor_json_obj :SO_detail.Salesorder){
            set_stage.add(razor_json_obj.salesorder_type);
            for(razor_to_sfdc_salesorder_JSON.Sfdc_asset Asset_obj:razor_json_obj.Sfdc_asset){
                set_asset_razor_id.add(Asset_obj.razor_ID);
                set_So_razor.add(Asset_obj.package_no);
                
            }            
        }
        
        system.debug('set_So_razor'+set_So_razor);
        system.debug('set_asset_razor_id '+set_asset_razor_id);
        list<Asset__c> list_asset =[select id,Razor_Id__c from Asset__c where Razor_Id__c in:set_asset_razor_id];
        for(Asset__c ast_obj:list_asset){
            map_asset_razor_id.put(ast_obj.Razor_Id__c,ast_obj.id);
        }
        system.debug('map_asset_razor_id '+map_asset_razor_id);
        map<String,SO_Package__c> map_so_package =new map<String,SO_Package__c>();
        set<Id> set_salesorder_id =new set<Id>();
        List<SO_Package__c> lstSOPackages_old =[Select id,Razor_Id__c,Sales_Order__c from SO_Package__c where Razor_Id__c in:set_So_razor];
        system.debug('lstSOPackages_old'+lstSOPackages_old);
        for(SO_Package__c so_package_obj:lstSOPackages_old){
            map_so_package.put(so_package_obj.Razor_Id__c,so_package_obj);
            set_salesorder_id.add(so_package_obj.Sales_Order__c);
        }
        system.debug('map_so_package '+map_so_package);
        system.debug('set_salesorder_id '+set_salesorder_id);
        for(razor_to_sfdc_salesorder_JSON.Salesorder razor_json_obj :SO_detail.Salesorder){
            for(razor_to_sfdc_salesorder_JSON.Sfdc_asset Asset_obj:razor_json_obj.Sfdc_asset){
                if(map_asset_razor_id.containskey(Asset_obj.razor_ID)){
                    Asset__c Ast_obj =new Asset__c();
                    Ast_obj.Sales_Order_Number__c=map_so_package.get(Asset_obj.package_no).Sales_Order__c;
                    Ast_obj.SOPackage__c=map_so_package.get(Asset_obj.package_no).Id;
                    Ast_obj.Sold_Price__c =Decimal.valueof(Asset_obj.sold_price);
                    Ast_obj.Asset_Stage__c ='Sold';
                    Ast_obj.Id=map_asset_razor_id.get(Asset_obj.razor_ID);
                    Ast_obj.Razor_Id__c=Asset_obj.razor_ID;
                    list_asset_razor.add(Ast_obj);
                }else{
                     torazorwrap to_razor_obj =new torazorwrap();
                    	to_razor_obj.Record_id=map_asset_razor_id.get(Asset_obj.razor_ID);
                   		to_razor_obj.Razor_id=Asset_obj.razor_ID;
                        to_razor_obj.salesorder_id=map_so_package.get(Asset_obj.package_no).Sales_Order__c;
                        to_razor_obj.salesorder_package_id=map_so_package.get(Asset_obj.package_no).Id;
                        to_razor_obj.Status ='NA';
                    	to_razor_obj.Object_name='Asset';
                        to_razor_obj.error='Asset is Not In Resale/Recycle Stage';
                    torazor_list.add(to_razor_obj);
                }
            }            
        }
        if(!list_asset_razor.isEmpty()){
             for(Asset__C result:list_asset_razor){
                    map_asset_razor_id_internal.put(result.id,result);
                }
           // update list_asset_razor;
            if(list_asset_razor.Size()<2000){
                RecursiveTriggerHandler.skip_all_asset_trigger =true;
                uResults.addAll(Database.upsert(list_asset_razor,false));
                system.debug('uresult '+uResults);
                set<id> set_SoP =new set<id>();
                set<id> set_So =new set<id>();
                SalesOrderAssetsCntrl.update_salesorder_total_sold_value(set_salesorder_id);
        		SalesOrderAssetsCntrl.update_salesorder_pending_package_of_asset(set_salesorder_id);
                for(Database.upsertResult result: uResults){
                    system.debug('result '+result.id);
                    if(result.Id.getSObjectType().getDescribe().getName()=='Sales_Order__c'){
                        set_So.add(result.id);
                    }else if(result.Id.getSObjectType().getDescribe().getName()=='SO_Package__c'){
                        set_SoP.add(result.id);
                    }
                }
                map<Id,Sales_Order__c> map_sales_order =new map<Id,Sales_Order__c>([Select id,Razor_Id__c from Sales_Order__c where id in:set_So]);
                map<Id,SO_Package__c> map_sales_order_package =new map<Id,SO_Package__c>([Select id,Razor_Id__c from SO_Package__c where id in:set_SoP]);
              //  list<Asset__C> LPlist1 =[Select id,Razor_Id__c,SOPackage__c,Sales_Order_Number__c from Asset__C where id in:set_lp];
               integer i =-1;
                for(Database.upsertResult result:uResults) {
                     i++;
                    torazorwrap to_razor_obj =new torazorwrap();
                    if(result.isSuccess() && !result.isCreated()){
                        to_razor_obj.Record_id=result.Id;
                        if(result.Id.getSObjectType().getDescribe().getName()=='Asset__c'){
                        	to_razor_obj.Object_name='asset';
                            to_razor_obj.salesorder_id=map_asset_razor_id_internal.get(result.Id).Sales_Order_Number__c;
                        	to_razor_obj.salesorder_package_id=map_asset_razor_id_internal.get(result.Id).SOPackage__c;
                            to_razor_obj.Razor_id=map_asset_razor_id_internal.containskey(result.Id)?
                                map_asset_razor_id_internal.get(result.getId()).Razor_Id__c:' ';
                        }else if(result.Id.getSObjectType().getDescribe().getName()=='Sales_Order__c'){
                            to_razor_obj.Object_name='salesorder';
                            to_razor_obj.Razor_id=map_sales_order.containskey(result.Id)?
                                map_sales_order.get(result.getId()).Razor_Id__c:' ';
                        }else if(result.Id.getSObjectType().getDescribe().getName()=='SO_Package__c'){
                            to_razor_obj.Object_name='sopackage';
                            to_razor_obj.Razor_id=map_sales_order_package.containskey(result.Id)?
                                map_sales_order_package.get(result.getId()).Razor_Id__c:' ';
                        }                  
                        to_razor_obj.Status ='Updated';
                    }else if(result.isSuccess() && result.isCreated()){
                        to_razor_obj.Record_id=result.Id;
                        if(result.Id.getSObjectType().getDescribe().getName()=='Asset__c'){
                        	to_razor_obj.Object_name='asset';
                            to_razor_obj.salesorder_id=map_asset_razor_id_internal.get(result.Id).Sales_Order_Number__c;
                        	to_razor_obj.salesorder_package_id=map_asset_razor_id_internal.get(result.Id).SOPackage__c;
                            to_razor_obj.Razor_id=map_asset_razor_id_internal.containskey(result.Id)?
                                map_asset_razor_id_internal.get(result.getId()).Razor_Id__c:' ';
                        }else if(result.Id.getSObjectType().getDescribe().getName()=='Sales_Order__c'){
                            to_razor_obj.Object_name='salesorder';
                            to_razor_obj.Razor_id=map_sales_order.containskey(result.Id)?
                                map_sales_order.get(result.getId()).Razor_Id__c:' ';
                        }else if(result.Id.getSObjectType().getDescribe().getName()=='SO_Package__c'){
                            to_razor_obj.Object_name='sopackage';
                            to_razor_obj.Razor_id=map_sales_order_package.containskey(result.Id)?
                                map_sales_order_package.get(result.getId()).Razor_Id__c:' ';
                        }                  
                        to_razor_obj.Status ='Created';
                    }
                    else{
                        sobject obj = list_asset_razor[i];
                        to_razor_obj.Razor_id=(string)obj.get('Razor_Id__c');
                        to_razor_obj.Record_id=result.Id;
                        to_razor_obj.salesorder_id=map_asset_razor_id_internal.get(obj.Id).Sales_Order_Number__c;
                        to_razor_obj.salesorder_package_id=map_asset_razor_id_internal.get(obj.Id).SOPackage__c;
                        to_razor_obj.Status ='NA';
                        to_razor_obj.error=result.errors[0].message;
                    }
                    torazor_list.add(to_razor_obj);
                }
            }else{
                database.executeBatch(new razor_to_sfdc_salesorder_batch(list_asset_razor,map_asset_razor_id_internal,set_salesorder_id),200);
            }
        }
        return Json.serialize(torazor_list);
    }
    public class torazorwrap{
        public string Object_name{get; set;}
        public String Record_id{get; set;}
        public String salesorder_id{get; set;}
        public String salesorder_package_id{get; set;}
        public String Razor_id{get; set;}
        public String Status{get; set;}
        public String error{get; set;}
    }
}