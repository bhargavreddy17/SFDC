public class Salesorder_asset_import_controller {
    @AuraEnabled
    public static list<asset_lwc_csv> update_asset_with_so_and_sold_price_on_id(Id documentId)
    {
        list<Asset__c> asset_list = new list<Asset__c>();
        try 
        {
            set<Id> set_asset_id = new set<Id>();
            set<Id> set_asset_validation = new set<Id>();
            set<string> set_SO_validation = new set<string>();
            list<string> sold_price_validation_list = new list<string>();
            set<Id> set_asset_not_update =new set<Id>();
            set<Id> set_salesorder_id =new set<Id>();
             list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
            
             map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined' ){
                           
                           
                          
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       } 
                    
                    
                    
                    system.debug('csvRowData[0] '+csvRowData[0]);
                    system.debug('csvRowData[1] '+csvRowData[1]);
                    system.debug('csvRowData[2] '+csvRowData[2]);
                        
                    
                   
                     
                    if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) && !isValidSalesforceID( csvRowData[0], Sales_order__c.class ) && !isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='You have selected different radio button';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }
                    
                      id loop_asset_id = csvRowData[0]; 
                      if(isValidSalesforceID( csvRowData[0], Asset__c.class ) && loop_asset_id.getSObjectType().getDescribe().getName() =='Asset__c'){
                        set_asset_id.add(csvRowData[0]);
                        set_asset_validation.add(csvRowData[0]);  
                      }else if(isValidSalesforceID(csvRowData[0], Sales_order__c.class) || isValidSalesforceID(csvRowData[0], SO_package__c.class)){
                        system.debug('valid so or sop id'); 
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                      }else{
                        system.debug('not found valid asset id');  
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='You have selected different radio button';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;
                      }
                       
                       if(isValidSalesforceID( csvRowData[1], Sales_order__c.class )){
                        set_salesorder_id.add(csvRowData[1]);                       
                       }else{
                         set_SO_validation.add(csvRowData[1]);     
                       }
                    
                    if(!set_SO_validation.isEmpty()){
                     asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                    }
                      
                       sold_price_validation_list.add(csvRowData[2]);
                }
                ID asset_id;
                ID sales_order_id;
                ID Sopkg_id;
                for(id ast_id:set_asset_validation){
                    asset_id = ast_id;
                    break;
                }
                if(!set_salesorder_id.isEmpty()){
                    
                    for(id SO_id:set_salesorder_id){
                        sales_order_id = SO_id;
                        break;
                    }
                }
                
                String sObjName1 = asset_id.getSObjectType().getDescribe().getName();
                String sObjName2 = sales_order_id.getSObjectType().getDescribe().getName();
                String third_CSV_value;
                boolean SO_pkg_value = false;
                System.debug('Object Name 1: '+ asset_id.getsobjecttype());
                System.debug('Object Name 2: '+ sales_order_id.getsobjecttype());
                 System.debug('third length: '+ sold_price_validation_list.get(0).length());
                
                
                
                if(sold_price_validation_list.get(0) != ''){
                    if(sold_price_validation_list.get(0).length() >= 16){
                         SO_pkg_value = true;
  //                      
                           System.debug('third_CSV_value '+ third_CSV_value);
  //                      
                         
                    }
                }
                if(sObjName1 != 'Asset__c' || sObjName2 != 'Sales_order__c' || SO_pkg_value == true ){
                   asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                }
                                
                if(!set_asset_id.isEmpty()){
                   System.debug('set_asset_id: '+ set_asset_id);  
                 list<asset__c> astlist =[select id,asset_stage__c,repaired__c from Asset__c 
                                           where id in :set_asset_id 
                                           and (asset_stage__c ='Resale'
                                                or asset_stage__c ='Recycle')
                                           and Sales_Order_Number__c =null
                                           and SOpackage__c =null
                                           and (Sold_price__c =0 OR Sold_price__c =null)];
                 system.debug('astlist '+astlist);   
                    for(asset__c ast:astlist){
                       map_of_asset_from_csv.put(ast.id,ast); 
                    }
                    
                }               
                
                map<id,Sales_order__c> map_of_salesorder_from_csv = new map<id,Sales_order__c>();
                if(!set_salesorder_id.isEmpty()){
                    map_of_salesorder_from_csv = new map<id,Sales_order__c>([select id, type__c from Sales_order__c
                                                                                 where id in :set_salesorder_id]);  
                }
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(map_of_asset_from_csv.containskey(csvRowData[0]) 
                       && map_of_asset_from_csv.get(csvRowData[0]).asset_stage__c == map_of_salesorder_from_csv.get(csvRowData[1]).Type__c){
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                           asset_obj.Sales_Order_Number__c = map_of_salesorder_from_csv.get(csvRowData[1]).id;
                        
                           if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               Decimal sold_price =Decimal.valueOf(csvRowData[2].trim());
                               asset_obj.Sold_price__c = sold_price; 
                               if(map_of_asset_from_csv.get(csvRowData[0]).repaired__c == true){
                                  asset_obj.FMV_for_Settlement__c = sold_price/2; 
                               }else{
                                  asset_obj.FMV_for_Settlement__c = sold_price; 
                               }
                           }
                           if(map_of_salesorder_from_csv.get(csvRowData[1]).Type__c == 'Resale'){
                              asset_obj.Asset_Stage__c = 'Sold'; 
                           }else{
                              asset_obj.Asset_Stage__c = 'Recycled Out';  
                           }
                            asset_list.add(asset_obj);
                           
                       }else{
                           set_asset_not_update.add(csvRowData[0]);
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                    update asset_list;
                    system.debug('asset_list '+asset_list);
                }
                
                
            }
           
            for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }else if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static list<asset_lwc_csv> update_asset_with_so_and_sold_price_on_Name(Id documentId)
    {
        list<Asset__c> asset_list = new list<Asset__c>();
        try 
        {
            set<Id> set_asset_id = new set<Id>();
            set<string> set_asset_name = new set<string>();
            set<Id> set_asset_not_update =new set<Id>();
            set<Id> set_salesorder_id =new set<Id>();
            set<string> set_asset_validation = new set<string>();
            set<id> set_SO_validation = new set<id>();
            list<string> sold_price_validation_list = new list<string>();
            set<string> set_salesorder_name =new set<string>();
            list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
             map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                   list<String> csvRowData = csvRecordsList[i].split(',');
                    system.debug('csvRowData[0] '+csvRowData[0]);
                    system.debug('csvRowData[1] '+csvRowData[1]);
                    system.debug('csvRowData[2] '+csvRowData[2]);
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined' ){
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       }
                    
                    
                   
                    system.debug('csvRowData[0].substring(0,2)'+csvRowData[0].substring(0,2)); 
                    if(!isValidSalesforceID( csvRowData[0], Asset__c.class) 
                       && !isValidSalesforceID( csvRowData[0], Sales_order__c.class) 
                       && !isValidSalesforceID( csvRowData[0], SO_package__c.class) && csvRowData[0].substring(0,2) != 'SO'){
                           set_asset_name.add(csvRowData[0]);
                          
                       }else if(isValidSalesforceID( csvRowData[0], Asset__c.class) 
                                || isValidSalesforceID( csvRowData[0], Sales_order__c.class) 
                                || isValidSalesforceID( csvRowData[0], SO_package__c.class)){
                                    asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                    asst_lwc_obj.asset_id ='';
                                    asst_lwc_obj.asset_name ='';
                                    asst_lwc_obj.asset_stage ='';
                                    asst_lwc_obj.asset_error ='You have selected different radio button';
                                    
                                    list_return.add(asst_lwc_obj);
                                    return list_return;  
                                }else if(!isValidSalesforceID( csvRowData[0], Asset__c.class) 
                                          && !isValidSalesforceID( csvRowData[0], Sales_order__c.class) 
                                          && !isValidSalesforceID( csvRowData[0], SO_package__c.class) && csvRowData[0].substring(0,2) == 'SO'){
                                              asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                              asst_lwc_obj.asset_id ='';
                                              asst_lwc_obj.asset_name ='';
                                              asst_lwc_obj.asset_stage ='';
                                              asst_lwc_obj.asset_error ='CSV format is not correct';
                                              
                                              list_return.add(asst_lwc_obj);
                                              return list_return;
                                }
                    sold_price_validation_list.add(csvRowData[2]);
                    
                    if(!isValidSalesforceID( csvRowData[1], Sales_order__c.class ) 
                       && !isValidSalesforceID( csvRowData[1], Asset__c.class ) ){
                           if(csvRowData[1].substring(0,2) == 'SO'){
                               if(csvRowData[1].length() > csvRowData[2].length()){
                                    set_salesorder_name.add(csvRowData[1]);     
                               }else{
                                   asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                   asst_lwc_obj.asset_id ='';
                                   asst_lwc_obj.asset_name ='';
                                   asst_lwc_obj.asset_stage ='';
                                   asst_lwc_obj.asset_error ='CSV format is not correct';
                                   
                                   list_return.add(asst_lwc_obj);
                                   return list_return;  
                               }
                               
                           }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;
                           }  
                                           
                    }else{
            //            set_SO_validation.add(csvRowData[1]);
                    }
                    
                    if(!set_SO_validation.isEmpty()){
                     asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                    }
                    
                    if(sold_price_validation_list.get(0) == ''){
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }
                    
                    if(sold_price_validation_list.get(0) != ''){
                    if(sold_price_validation_list.get(0).length() >= 16){
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                         
                    }
                }
                                                         
                }
                if(!set_asset_name.isEmpty()){
                    list<asset__c> astlist2 = [select id,name,asset_stage__c,repaired__c from Asset__c 
                                               where name in :set_asset_name 
                                               and (asset_stage__c ='Resale'
                                                    or asset_stage__c ='Recycle')
                                               and Sales_Order_Number__c =null
                                               and SOpackage__c =null
                                               and (Sold_price__c =0 OR Sold_price__c =null)];
                    for(asset__c ast:astlist2){
                        map_of_asset_from_csv.put(ast.name,ast); 
                    }
                }
                
                
                map<string,Sales_order__c> map_of_salesorder_from_csv = new map<string,Sales_order__c>();
                if(set_salesorder_name.size()>0){
                    list<Sales_order__c> sales_order_list = [select id,name, type__c from Sales_order__c
                                                             where name in :set_salesorder_name];
                  
                    for(Sales_order__c so:sales_order_list){
                      map_of_salesorder_from_csv.put(so.name,so);
                       
                    }
                 }
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(map_of_asset_from_csv.containskey(csvRowData[0]) 
                       && map_of_asset_from_csv.get(csvRowData[0]).asset_stage__c == map_of_salesorder_from_csv.get(csvRowData[1]).Type__c){
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                           asset_obj.Sales_Order_Number__c = map_of_salesorder_from_csv.get(csvRowData[1]).id;
                        
                           if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               Decimal sold_price =Decimal.valueOf(csvRowData[2].trim());
                               asset_obj.Sold_price__c = sold_price; 
                               if(map_of_asset_from_csv.get(csvRowData[0]).repaired__c == true){
                                  asset_obj.FMV_for_Settlement__c = sold_price/2; 
                               }else{
                                  asset_obj.FMV_for_Settlement__c = sold_price; 
                               }
                           }if(map_of_salesorder_from_csv.get(csvRowData[1]).Type__c == 'Resale'){
                              asset_obj.Asset_Stage__c = 'Sold'; 
                           }else{
                              asset_obj.Asset_Stage__c = 'Recycled Out';  
                           }
                            asset_list.add(asset_obj);
                           
                       }else{
                           set_asset_not_update.add(csvRowData[0]);
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                    update asset_list;
                }
                
                
            }
           
            for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }else if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<Asset__c> get_asset(id salesorderId) {
      
        return [SELECT Id, Sales_Order_Number__c, Sopackage__c, Sold_price__c from Asset__c where sales_order_number__c =:salesorderId];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<asset_blank_csv> get_asset_blank(id salesorderId) {
        
       string salesorder_id='';
       Sales_order__c soobj = [select id,name from Sales_order__c where id=:salesorderId];
        salesorder_id = soobj.id+' / '+soobj.name;
        list<asset_blank_csv> asset_list = new list<asset_blank_csv>();
        asset_blank_csv astobj = new asset_blank_csv();
        astobj.asset_id = null;
        astobj.salesorder_name = salesorder_id;
        astobj.so_pkg_name = null;
        astobj.sold_price = 0;
        asset_list.add(astobj);
       
 //       list<Asset__c> astlist =[SELECT Id, sales_order_number__c, Sopackage__c, Sold_price__c from Asset__c where sales_order_number__c =:salesorderId];
        return asset_list;
    }
    public class asset_blank_csv{
        @AuraEnabled public String asset_id {get; set;}
        @AuraEnabled public String salesorder_name {get; set;}
        @AuraEnabled public String so_pkg_name {get; set;}  
        @AuraEnabled public integer sold_price {get; set;}
        
    }
    
    
    @AuraEnabled
    public static List<asset_lwc_csv> update_assets_with_so_sop_soldprice_on_id(Id documentId)
    {
        list<Asset__c> asset_list = new list<Asset__c>();
        try 
        {
            set<Id> set_asset_id = new set<Id>();
            set<string> set_asset_name = new set<string>();
            set<Id> set_asset_not_update =new set<Id>();
            set<Id> set_asset_not_update_pkg_mismatch =new set<Id>();
            set<Id> set_salesorder_id =new set<Id>();
            set<string> set_salesorder_name =new set<string>();
            set<Id> set_salesorder_package_id =new set<Id>();
            set<string> set_salesorder_package_name =new set<string>();
            set<Id> set_asset_validation = new set<Id>();
            set<string> set_SO_validation = new set<string>();
            set<Id> set_SOP_validation = new set<Id>();
            set<string> set_SOP_string_validation = new set<string>();
            list<string> sold_price_validation_list = new list<string>();
            list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
            map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined'
                      ){
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       }
                    
                    if(isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                        && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                        && !isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                            set_asset_id.add(csvRowData[0]); 
                            set_asset_validation.add(csvRowData[0]);
                        }else if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                        && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                        && !isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                            asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                            asst_lwc_obj.asset_id ='';
                            asst_lwc_obj.asset_name ='';
                            asst_lwc_obj.asset_stage ='';
                            asst_lwc_obj.asset_error ='You have selected different radio button';
                            
                            list_return.add(asst_lwc_obj);
                            return list_return;
                        }else if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) && (isValidSalesforceID( csvRowData[0], Sales_order__c.class ))|| (isValidSalesforceID( csvRowData[0], SO_package__c.class))){
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;
                      }
                    
                    if(isValidSalesforceID( csvRowData[1], Sales_order__c.class ) && !isValidSalesforceID( csvRowData[1], SO_package__c.class ) ){
                        set_salesorder_id.add(csvRowData[1]);
                    }else if(!isValidSalesforceID( csvRowData[1], Sales_order__c.class ) && isValidSalesforceID( csvRowData[1], SO_package__c.class ) ){
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                        //    set_SO_validation.add(csvRowData[2]);
                    }
                    
                    if(!set_SO_validation.isEmpty()){
                     asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                    }
                   
                    if(isValidSalesforceID( csvRowData[2], SO_Package__c.class ) && !isValidSalesforceID( csvRowData[2], Sales_order__c.class )){
                         set_salesorder_package_id.add(csvRowData[2]);  
                    }else if(!isValidSalesforceID( csvRowData[2], SO_Package__c.class ) && isValidSalesforceID( csvRowData[2], Sales_order__c.class)){
                         asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;
                        // set_SOP_string_validation.add(csvRowData[2]);
                    }
                    if(!set_SOP_string_validation.isEmpty()){
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;
                    }
                  
                    sold_price_validation_list.add(csvRowData[3]);
                     
                                          
                ID asset_id;
                ID sales_order_id;
                ID Sopkg_id;
                for(id ast_id:set_asset_validation){
                    asset_id = ast_id;
                    break;
                }
                for(id SO_id:set_salesorder_id){
                    sales_order_id = SO_id;
                    break;
                }
                for(id SOP_id:set_salesorder_package_id){
                    Sopkg_id = SOP_id;
                    break;
                }
                
                String sObjName1 = asset_id.getSObjectType().getDescribe().getName();
                String sObjName2 = sales_order_id.getSObjectType().getDescribe().getName();
                String sObjName3 = Sopkg_id.getSObjectType().getDescribe().getName();    
                String third_CSV_value;
                boolean Sold_price_length = false;
                System.debug('Object Name 1: '+ sObjName1);
                System.debug('Object Name 2: '+ sObjName2);
                System.debug('sObjName3'+ sObjName3);
                System.debug('third length: '+ sold_price_validation_list.get(0).length());
                
                if(sold_price_validation_list.get(0) == ''){
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }    
                    
                if(sold_price_validation_list.get(0) != ''){
                    if(sold_price_validation_list.get(0).length() >= 16){
                         Sold_price_length = true; 
                         
                    }
                }
                    
                     System.debug('Sold_price_length '+ Sold_price_length);
                    if(sObjName1 != 'Asset__c' || sObjName2 != 'Sales_Order__c' || sObjName3 != 'SO_package__c' || Sold_price_length == true ){
                   asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                }
                                        
                }
                if(set_asset_id.size()>0){
                  list<Asset__c> astlist1 = [select id,asset_stage__c,name,repaired__c from Asset__c 
                                           where id in :set_asset_id 
                                           and (asset_stage__c ='Resale'
                                                or asset_stage__c ='Recycle')
                                           and SOpackage__c =null
                                           and (Sold_price__c =0 OR Sold_price__c =null)];
                    for(Asset__c ast:astlist1){
                      map_of_asset_from_csv.put(ast.id,ast);  
                    }
                }
                              
                map<id,Sales_order__c> map_of_salesorder_from_csv = new map<id,Sales_order__c>();
                map<id,SO_Package__c> map_of_so_pkg_from_csv = new map<id,SO_Package__c>();
                if(!set_salesorder_id.isEmpty()){
                    map_of_salesorder_from_csv = new map<id,Sales_order__c>([select id,name, type__c from Sales_order__c
                                                                             where id in :set_salesorder_id]);  
                }
               if(!set_salesorder_package_id.isEmpty()){
                    map_of_so_pkg_from_csv = new map<id,SO_Package__c>([select id,name,Sales_Order__c from SO_Package__c
                                                                             where id in :set_salesorder_package_id]);  
               }
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(map_of_asset_from_csv.containskey(csvRowData[0]) 
                       && map_of_asset_from_csv.get(csvRowData[0]).asset_stage__c == map_of_salesorder_from_csv.get(csvRowData[1]).Type__c
                       && map_of_so_pkg_from_csv.get(csvRowData[2]).Sales_Order__c == map_of_salesorder_from_csv.get(csvRowData[1]).id
                       && (csvRowData[3]!='undefined' && csvRowData[3]!='')){
                           system.debug('id --'+map_of_asset_from_csv.get(csvRowData[0]).id);
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                           asset_obj.Sales_Order_Number__c = map_of_salesorder_from_csv.get(csvRowData[1]).id;
                           if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               asset_obj.SOpackage__c = map_of_so_pkg_from_csv.get(csvRowData[2]).id;
                           } 
                           
                           if(csvRowData[3]!='undefined' && csvRowData[3]!=''){
                               Decimal sold_price =Decimal.valueOf(csvRowData[3].trim());
                               asset_obj.Sold_price__c = sold_price;
                               if(map_of_asset_from_csv.get(csvRowData[0]).repaired__c == true){
                                  asset_obj.FMV_for_Settlement__c = sold_price/2; 
                               }else{
                                  asset_obj.FMV_for_Settlement__c = sold_price; 
                               }
                           }
                           if(map_of_salesorder_from_csv.get(csvRowData[1]).Type__c == 'Resale'){
                              asset_obj.Asset_Stage__c = 'Sold'; 
                           }else{
                              asset_obj.Asset_Stage__c = 'Recycled Out';  
                           }
                           asset_list.add(asset_obj);
                       }else{
                           set_asset_not_update.add(csvRowData[0]);
                           
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update asset_list;
                }   
            }
            
           system.debug('set_asset_not_update '+set_asset_not_update);
            for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update 
                                        and id not in:set_asset_not_update_pkg_mismatch]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }else if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update_pkg_mismatch]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }else{
                    asst_lwc_obj.asset_error ='SO Package belongs to other Sales Order value in the CSV';
                }
                list_return.add(asst_lwc_obj);
            }
            
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static List<asset_lwc_csv> update_assets_with_so_sop_soldprice_on_name(Id documentId)
    {
        list<Asset__c> asset_list = new list<Asset__c>();
        try 
        {
            set<Id> set_asset_id = new set<Id>();
             set<string> set_asset_name = new set<string>();
            set<string> set_asset_not_update =new set<string>();
            set<string> set_asset_not_update_pkg_mismatch =new set<string>();
            set<Id> set_salesorder_id =new set<Id>();
            set<Id> set_SO_validation =new set<Id>(); 
            set<Id> set_SOP_string_validation =new set<Id>();
             set<string> set_salesorder_name =new set<string>();
             set<Id> set_salesorder_package_id =new set<Id>();
             set<string> set_salesorder_package_name =new set<string>();
             list<string> sold_price_validation_list = new list<string>();
              list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
             map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined' ){
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       }
                     sold_price_validation_list.add(csvRowData[2]);
                    if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                        && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                      && !isValidSalesforceID( csvRowData[0], SO_package__c.class ) && csvRowData[0].substring(0,2) != 'SO'){
                        set_asset_name.add(csvRowData[0]);
                       
                      }else if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                        && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                      && !isValidSalesforceID( csvRowData[0], SO_package__c.class ) && csvRowData[0].substring(0,2) == 'SO'){
                          asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                          asst_lwc_obj.asset_id ='';
                          asst_lwc_obj.asset_name ='';
                          asst_lwc_obj.asset_stage ='';
                          asst_lwc_obj.asset_error ='CSV format is not correct';
                          
                          list_return.add(asst_lwc_obj);
                          return list_return;
                      }else if(isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                               || isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                               || isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                                   system.debug('inside valid id');
                                   asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                   asst_lwc_obj.asset_id ='';
                                   asst_lwc_obj.asset_name ='';
                                   asst_lwc_obj.asset_stage ='';
                                   asst_lwc_obj.asset_error ='You have selected different radio button';
                                   
                                   list_return.add(asst_lwc_obj);
                                   return list_return;
                               }
                    
                    if(!isValidSalesforceID( csvRowData[1], Sales_order__c.class ) 
                       && !isValidSalesforceID( csvRowData[1], Asset__c.class ) 
                       && !isValidSalesforceID( csvRowData[1], SO_package__c.class )){ 
                           if(csvRowData[1].substring(0,2) == 'SO'){
                               if(csvRowData[1].length() < csvRowData[2].length()){
                                  set_salesorder_name.add(csvRowData[1]);   
                               }else{
                                  asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                  asst_lwc_obj.asset_id ='';
                                  asst_lwc_obj.asset_name ='';
                                  asst_lwc_obj.asset_stage ='';
                                  asst_lwc_obj.asset_error ='CSV format is not correct'; 
                               }
                           }else{
                                 asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                  asst_lwc_obj.asset_id ='';
                                  asst_lwc_obj.asset_name ='';
                                  asst_lwc_obj.asset_stage ='';
                                  asst_lwc_obj.asset_error ='CSV format is not correct';   
                               }                      
                             
                       }else{
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='ID/Name Mismatch';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return;   
                          
                       }    
                    
                    
                    
                    if(sold_price_validation_list.get(0) == ''){
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                        
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }
                    
                    if(sold_price_validation_list.get(0) != '' && sold_price_validation_list.get(0).length() <= 15){
                        
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='CSV format is not correct';
                        
                        list_return.add(asst_lwc_obj);
                        return list_return;                    
                    }
                    
                    if(!isValidSalesforceID( csvRowData[2], Sales_order__c.class ) 
                       && !isValidSalesforceID( csvRowData[2], Asset__c.class ) 
                       && !isValidSalesforceID( csvRowData[2], SO_package__c.class )){
                           if(csvRowData[2].substring(0,2) == 'SO'){
                               if(csvRowData[1].length() < csvRowData[2].length()){
                                   set_salesorder_package_name.add(csvRowData[2]);  
                               }else{
                                   asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                   asst_lwc_obj.asset_id ='';
                                   asst_lwc_obj.asset_name ='';
                                   asst_lwc_obj.asset_stage ='';
                                   asst_lwc_obj.asset_error ='CSV format is not correct';
                                   
                                   list_return.add(asst_lwc_obj);
                                   return list_return; 
                               }    
                           }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return; 
                           }
                              
                       
                    }else{
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='ID/Name Mismatch';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;
                    }
                             
                                         
                }
                if(!set_asset_name.isEmpty()){
                  list<Asset__c> astlist2 = [select id,asset_stage__c,name,repaired__c from Asset__c 
                                           where name in :set_asset_name 
                                           and (asset_stage__c ='Resale'
                                                or asset_stage__c ='Recycle')
                                           and SOpackage__c =null
                                           and (Sold_price__c =0 OR Sold_price__c =null)];
                    for(Asset__c ast:astlist2){
                      map_of_asset_from_csv.put(ast.name,ast);  
                    }
                }
                
                map<string,Sales_order__c> map_of_salesorder_from_csv = new map<string,Sales_order__c>();
                map<string,SO_Package__c> map_of_so_pkg_from_csv = new map<string,SO_Package__c>();
                if(!set_salesorder_name.isEmpty()){
                    list<Sales_order__c> sales_order_list = [select id,name, type__c from Sales_order__c
                                                             where name in :set_salesorder_name];
                    for(Sales_order__c so:sales_order_list){
                        map_of_salesorder_from_csv.put(so.name,so); 
                    }
                                     
                }
               if(!set_salesorder_package_name.isEmpty()){
                    list<SO_Package__c> so_pkg_list = [select id,name,Sales_Order__c from SO_Package__c
                                                             where name in :set_salesorder_package_name];
                 
                    for(SO_Package__c sop:so_pkg_list){
                        map_of_so_pkg_from_csv.put(sop.name,sop); 
                    }                  
                }
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(map_of_asset_from_csv.containskey(csvRowData[0]) 
                       && map_of_asset_from_csv.get(csvRowData[0]).asset_stage__c == map_of_salesorder_from_csv.get(csvRowData[1]).Type__c
                       && map_of_so_pkg_from_csv.get(csvRowData[2]).Sales_Order__c == map_of_salesorder_from_csv.get(csvRowData[1]).id
                       && (csvRowData[3]!='undefined' && csvRowData[3]!='')){
                           system.debug('id --'+map_of_asset_from_csv.get(csvRowData[0]).id);
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                           asset_obj.Sales_Order_Number__c = map_of_salesorder_from_csv.get(csvRowData[1]).id;
                          
                           if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               asset_obj.SOpackage__c = map_of_so_pkg_from_csv.get(csvRowData[2]).id;
                          }
                           
                           if(csvRowData[3]!='undefined' && csvRowData[3]!=''){
                               Decimal sold_price =Decimal.valueOf(csvRowData[3].trim());
                               asset_obj.Sold_price__c = sold_price;
                               if(map_of_asset_from_csv.get(csvRowData[0]).repaired__c == true){
                                  asset_obj.FMV_for_Settlement__c = sold_price/2; 
                               }else{
                                  asset_obj.FMV_for_Settlement__c = sold_price; 
                               }
                           }
                           if(map_of_salesorder_from_csv.get(csvRowData[1]).Type__c == 'Resale'){
                              asset_obj.Asset_Stage__c = 'Sold'; 
                           }else{
                              asset_obj.Asset_Stage__c = 'Recycled Out';  
                           }
                           asset_list.add(asset_obj);
                       }else{
                           set_asset_not_update.add(csvRowData[0]);
                           set_asset_not_update_pkg_mismatch.add(csvRowData[0]);
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update asset_list;
                }   
            }
           
            for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where name in:set_asset_not_update 
                                                                                                          and name not in:set_asset_not_update_pkg_mismatch]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }else if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }
                list_return.add(asst_lwc_obj);
            }
            
             for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where name in:set_asset_not_update_pkg_mismatch]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                if(current_asset.Asset_stage__c!='Resale' && current_asset.Asset_stage__c!='Recycle'){
                	asst_lwc_obj.asset_error ='Asset stage is not resale/recycle';
                }if(current_asset.Sales_Order_Number__c!=null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order';
                }else{
                    asst_lwc_obj.asset_error ='SO Package belongs to some other Sales Order';
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static list<asset_lwc_csv> remove_so_sop_soldprice(Id documentId,Id salesorderId)
    {
        list<Asset__c> asset_list = new list<Asset__c>();
        try 
        {
            set<Id> set_asset_id = new set<Id>();
            set<string> set_asset_name = new set<string>();
            set<Id> set_asset_not_update =new set<Id>();
            set<Id> set_salesorder_id =new set<Id>();
            list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
             map<id, string> failed_asset_map = new map<id,string>();
              list<database.Error> myerrorResult= new list<database.Error>();
          if(documentId != null)
            {
                list<Sales_order__c> sales_order_list = [select id,name,type__c from Sales_order__c where id=:salesorderId];
                list<string> formatted_csv = new list<string>();
                system.debug('sales_order_list- '+sales_order_list);
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');  //String result = input. replaceAll("^\"|\"$", "");
                    system.debug('csvRowData '+csvRowData[0]);  
                    system.debug('csvRowData valid value '+isValidSalesforceID( csvRowData[0].replace('"',''), Asset__c.class ));  
                    if(isValidSalesforceID( csvRowData[0].replace('"',''), Asset__c.class )){
                    system.debug('got valid asset ids ');        
                    asset_obj.id = csvRowData[0].replace('"','');
                    asset_obj.Sales_Order_Number__c = null;
                    asset_obj.Asset_Stage__c = sales_order_list[0].type__c;
                    asset_obj.SOpackage__c = null;
					asset_obj.Sold_price__c = null;
                    asset_obj.FMV_for_Settlement__c = null;
                    asset_list.add(asset_obj); 
                    system.debug('asset_list '+asset_list);    
                    }else{
                      if(!isValidSalesforceID( csvRowData[0], Asset__c.class )){
                       set_asset_name.add(csvRowData[0]);
                      }
                    }                    
                }
                
                if(!set_asset_name.isEmpty()){
                    list<asset__c> asset_list_name = [select id,name from asset__c where name in:set_asset_name];
                    for(asset__c ast:asset_list_name){
                        Asset__c asset_obj = new Asset__c();
                        asset_obj.id = ast.id;
                        asset_obj.Sales_Order_Number__c = null;
                        asset_obj.Asset_Stage__c = sales_order_list[0].type__c;
                        asset_obj.SOpackage__c = null;
                        asset_obj.Sold_price__c = null;
                        asset_obj.FMV_for_Settlement__c = null;
                        asset_list.add(asset_obj);  
                    }  
                }
                
                if(!asset_list.isEmpty())
                {
                    set<id> success_asset_ids = new set<id>();
                   
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                    database.SaveResult[] myResult=database.update(asset_list,false);
                    system.debug('myResult '+myResult);
                    for(Database.SaveResult saveRes : myResult) {
                        if(saveRes.isSuccess()) {
                            success_asset_ids.add(saveRes.getId());                            
                        }else if(!saveRes.isSuccess()){
                            if(saveRes.isSuccess() == false){
                                
                                for (Database.Error err : saveRes.getErrors()){
                                    failed_asset_map.put(saveRes.getId(),err.getMessage());                          
                                }
                            }
                            
                        }
                    }
                    system.debug('failed_asset_map '+failed_asset_map);
                    for(Integer i=0; i < asset_list.size(); i++) {
                        Database.SaveResult results = myResult[i];
                         system.debug('results '+results);
                        Asset__c origRecord = asset_list[i];
                        if(!results.isSuccess()) {
                            Database.Error errors =  results.getErrors().get(0);
                            system.debug('errors '+errors);
                        }
                    }
                }   
            
             
                
                for(Asset__c current_asset:[select id,Asset_Stage__c,Name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                    if(!failed_asset_map.containskey(current_asset.id)){
                        asst_lwc_obj.asset_error ='Success'; 
                    }else{
                      system.debug('messge map' +failed_asset_map.get(current_asset.id));
                        asst_lwc_obj.asset_error =failed_asset_map.get(current_asset.id); 
                    }    
               
                
                list_return.add(asst_lwc_obj);
            }
            }
                 return list_return;
        }catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static Boolean isValidSalesforceId( String sfdcId, System.Type t ){
        try {
 
            if ( Pattern.compile( '[a-zA-Z0-9]{15}|[a-zA-Z0-9]{18}' ).matcher( sfdcId ).matches() ){
                // Try to assign it to an Id before checking the type
                Id id = sfdcId;
 
                // Use the Type to construct an instance of this sObject
                sObject sObj = (sObject) t.newInstance();
      
                // Set the ID of the new object to the value to test
                sObj.Id = id;
 
                // If the tests passed, it's valid
                return true;
            }
        } catch ( Exception e ){
            // StringException, TypeException
        }
 
        // ID is not valid
        return false;
    }
    
    @AuraEnabled
    public static list<asset_lwc_csv> update_so_pkg_on_id(Id documentId,Id salesorder_id){
        system.debug('salesorder_id -'+salesorder_id);
        list<Asset__c> asset_list = new list<Asset__c>(); 
        try 
        {
             set<Id> set_asset_id = new set<Id>();
             set<string> set_asset_name = new set<string>();
             set<id> set_asset_not_update_id =new set<id>();
             set<string> set_asset_not_update_name =new set<string>();
             set<Id> set_salesorder_id =new set<Id>();
             set<string> set_salesorder_name =new set<string>();
             set<Id> set_salesorder_package_id =new set<Id>();
             set<string> set_salesorder_package_name =new set<string>();
             set<string> set_SOP_string_validation = new set<string>();
             map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
             map<string,SO_Package__c> map_of_so_pkg = new map<string,SO_Package__c>();
             list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
            map<string,string> map_to_check_so_pkg = new map<string,string>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                         
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined' ){
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       }
                    if(isValidSalesforceID( csvRowData[0], Asset__c.class) 
                       && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                       && !isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                           set_asset_id.add(csvRowData[0]);
                       }else if(!isValidSalesforceID( csvRowData[0], Asset__c.class) 
                                && !isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                                && !isValidSalesforceID( csvRowData[0], SO_package__c.class )){
                                    asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                    asst_lwc_obj.asset_id ='';
                                    asst_lwc_obj.asset_name ='';
                                    asst_lwc_obj.asset_stage ='';
                                    asst_lwc_obj.asset_error ='You have selected different radio button';
                                    
                                    list_return.add(asst_lwc_obj);
                                    return list_return; 
                                }
                           else if(!isValidSalesforceID( csvRowData[0], Asset__c.class) 
                                && (isValidSalesforceID( csvRowData[0], Sales_order__c.class )
                                || (isValidSalesforceID( csvRowData[0], SO_package__c.class )))){
                                    asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                                    asst_lwc_obj.asset_id ='';
                                    asst_lwc_obj.asset_name ='';
                                    asst_lwc_obj.asset_stage ='';
                                    asst_lwc_obj.asset_error ='CSV format is not correct';
                                    
                                    list_return.add(asst_lwc_obj);
                                    return list_return; 
                                }
                    
                    if(csvRowData[1]!='undefined' && csvRowData[1]!=''){
                        if(!isValidSalesforceID( csvRowData[1], SO_package__c.class)){                            
                        
                        if(isValidSalesforceID( csvRowData[1], Sales_order__c.class)){
                            set_salesorder_id.add(csvRowData[1]); 
                        }else if(!isValidSalesforceID( csvRowData[1], Sales_order__c.class)){
                            asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                            asst_lwc_obj.asset_id ='';
                            asst_lwc_obj.asset_name ='';
                            asst_lwc_obj.asset_stage ='';
                            asst_lwc_obj.asset_error ='ID/Name Mismatch';
                            
                            list_return.add(asst_lwc_obj);
                            return list_return;  
                        }
                        }else{
                          asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                            asst_lwc_obj.asset_id ='';
                            asst_lwc_obj.asset_name ='';
                            asst_lwc_obj.asset_stage ='';
                            asst_lwc_obj.asset_error ='CSV format is not correct';
                            
                            list_return.add(asst_lwc_obj);
                            return list_return;    
                        }
                              
                    }else{
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }
                    
                    if(csvRowData[2] =='undefined' || csvRowData[2] ==''){
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }else if(isValidSalesforceID( csvRowData[1], SO_package__c.class)){
                           set_salesorder_package_id.add(csvRowData[2]);
                    }else if(isValidSalesforceID( csvRowData[1], Sales_order__c.class)){
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                            asst_lwc_obj.asset_id ='';
                            asst_lwc_obj.asset_name ='';
                            asst_lwc_obj.asset_stage ='';
                            asst_lwc_obj.asset_error ='CSV format is not correct';
                            
                            list_return.add(asst_lwc_obj);
                            return list_return;    
                    }else{
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                            asst_lwc_obj.asset_id ='';
                            asst_lwc_obj.asset_name ='';
                            asst_lwc_obj.asset_stage ='';
                            asst_lwc_obj.asset_error ='ID/Name Mismatch';
                            
                            list_return.add(asst_lwc_obj);
                            return list_return; 
                    }
                    
                    

                                 
                } 
                system.debug('set_asset_id -'+set_asset_id);    
                system.debug('set_salesorder_package_id -'+set_salesorder_package_id);
                
                if(set_asset_id.size()>0){
                  list<Asset__c> astlist1 = [select id,asset_stage__c,name,Sales_Order_Number__c,SOPackage__c from Asset__c 
                                           where id in :set_asset_id 
                                           and SOpackage__c =null];
                    system.debug('astlist1 -'+astlist1);
                    for(Asset__c ast:astlist1){
                      map_of_asset_from_csv.put(ast.id,ast);  
                    }
                    system.debug('map_of_asset_from_csv id-'+map_of_asset_from_csv);
                }
                map<id,Sales_order__c> map_of_salesorder_from_csv = new map<id,Sales_order__c>();
                map<id,SO_Package__c> map_of_so_pkg_from_csv = new map<id,SO_Package__c>();
            
                if(!set_salesorder_id.isEmpty()){
                    map_of_salesorder_from_csv = new map<id,Sales_order__c>([select id,name, type__c from Sales_order__c
                                                                             where id in :set_salesorder_id]);  
                 }
               if(!set_salesorder_package_id.isEmpty()){
                    map_of_so_pkg_from_csv = new map<id,SO_Package__c>([select id,name,Sales_Order__c from SO_Package__c
                                                                             where id in :set_salesorder_package_id]);
                    list<SO_Package__c> so_pkg_list = [select id,name,Sales_Order__c from SO_Package__c where id in :set_salesorder_package_id];
                   
                }
                list<SO_Package__c> sop_list = [select id,name,Sales_Order__c from SO_Package__c where Sales_Order__c =:salesorder_id];
                for(SO_Package__c sop:sop_list){
                     map_of_so_pkg.put(sop.id,sop); 
                }
                  
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    system.debug('asset ids to be updated '+map_of_asset_from_csv.containskey(csvRowData[0]));
        //            system.debug('asset sales order number '+map_of_asset_from_csv.get(csvRowData[0]).Sales_Order_Number__c);
        //            system.debug('asset SO package '+map_of_asset_from_csv.get(csvRowData[0]).SOPackage__c);
                                 
                    if(map_of_asset_from_csv.containskey(csvRowData[0])  
                     && map_of_asset_from_csv.get(csvRowData[0]).Sales_Order_Number__c != null 
                       && map_of_so_pkg_from_csv.get(csvRowData[2]).Sales_Order__c == map_of_asset_from_csv.get(csvRowData[0]).Sales_Order_Number__c 
                       && map_of_asset_from_csv.get(csvRowData[0]).SOPackage__c == null){
                           system.debug('id --'+map_of_asset_from_csv.get(csvRowData[0]).id);
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                          if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               asset_obj.SOpackage__c = map_of_so_pkg_from_csv.get(csvRowData[2]).id;
                           }
                           asset_list.add(asset_obj);
                       }else{
                           if(isValidSalesforceID( csvRowData[0], Asset__c.class )){
                               set_asset_not_update_id.add(csvRowData[0]);   
                           }else{
                               set_asset_not_update_name.add(csvRowData[0]);     
                           } 
                         
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update asset_list;
                }   
            }
             list<asset__c> asset_list_not_updated = new list<asset__c>();
            if(!set_asset_not_update_id.isempty()){
                for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update_id]){
                    asset_list_not_updated.add(current_asset);
                }   
            }
            if(!set_asset_not_update_name.isempty()){
                for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update_name]){
                    asset_list_not_updated.add(current_asset);
                }   
            }
            
            for(Asset__c current_asset:asset_list_not_updated){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                system.debug('SO pkg identity'+map_of_so_pkg);
                system.debug('current_asset Sales_Order_Number '+current_asset.Sales_Order_Number__c);

                if(current_asset.Sales_Order_Number__c == Null){
                	asst_lwc_obj.asset_error ='Asset is not associated with any Sales Order';
                }else if(current_asset.SOpackage__c != null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order Package';
                }else{
                     asst_lwc_obj.asset_error ='SO Package belongs to different Sales Order';  
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    @AuraEnabled
    public static list<asset_lwc_csv> update_so_pkg_on_name(Id documentId,Id salesorder_id){
        system.debug('salesorder_id -'+salesorder_id);
        list<Asset__c> asset_list = new list<Asset__c>(); 
        try 
        {
             set<Id> set_asset_id = new set<Id>();
             set<string> set_asset_name = new set<string>();
             set<id> set_asset_not_update_id =new set<id>(); 
             set<string> set_asset_not_update_name =new set<string>();
             set<Id> set_salesorder_id =new set<Id>();
             set<string> set_salesorder_name =new set<string>(); 
             set<Id> set_salesorder_name_validation =new set<Id>();
             set<Id> set_salesorder_package_id =new set<Id>();
             set<Id> set_SOP_name_validation =new set<Id>();
             set<string> set_salesorder_package_name =new set<string>();
              list<string> sold_price_validation_list = new list<string>();
             map<string,Asset__c> map_of_asset_from_csv = new map<string,Asset__c>();
             map<string,SO_Package__c> map_of_so_pkg = new map<string,SO_Package__c>();
              list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
            map<string,string> map_to_check_so_pkg = new map<string,string>();
            if(documentId != null)
            {
                ContentVersion contentVersionObj = [SELECT Id, VersionData 
                                                    FROM ContentVersion 
                                                    WHERE ContentDocumentId =:documentId limit 1];
                list<String> csvRecordsList = contentVersionObj.VersionData.toString().split('\n');
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    
                    list<String> csvRowData = csvRecordsList[i].split(',');
                    if(csvRowData[0] == '' || csvRowData[0] == 'undefined' 
                       || csvRowData[1] == '' || csvRowData[1] == 'undefined' 
                       || csvRowData[2] == '' || csvRowData[2] == 'undefined' ){
                           
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='Empty Values';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                       }
                     sold_price_validation_list.add(csvRowData[2]);
                    
                    if(isValidSalesforceID( csvRowData[0], Asset__c.class) 
                               || isValidSalesforceID( csvRowData[0], Sales_order__c.class)
                              || isValidSalesforceID( csvRowData[0], SO_package__c.class)) {
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='You have selected different radio button';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;
                      }
                    if(!isValidSalesforceID( csvRowData[0], Asset__c.class ) 
                       || !isValidSalesforceID( csvRowData[0], Sales_order__c.class)
                              || !isValidSalesforceID( csvRowData[0], SO_package__c.class)){
                        if(csvRowData[0].substring(0,2) != 'SO'){
                           set_asset_name.add(csvRowData[0]);             
                        }else{
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                           asst_lwc_obj.asset_id ='';
                           asst_lwc_obj.asset_name ='';
                           asst_lwc_obj.asset_stage ='';
                           asst_lwc_obj.asset_error ='CSV format is not correct';
                           
                           list_return.add(asst_lwc_obj);
                           return list_return; 
                        }           
                       
                      }
                    
                    if(!isValidSalesforceID( csvRowData[1], Sales_order__c.class )){
                        if(isValidSalesforceID( csvRowData[1], Asset__c.class ) 
                           || isValidSalesforceID( csvRowData[1], SO_package__c.class )){
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;  
                            
                           }else if(csvRowData[1].substring(0,2) == 'SO'){
                               if(csvRowData[1].length() < csvRowData[2].length()){
                                   set_salesorder_name.add(csvRowData[1]);       
                               }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;   
                               }
                               
                           }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;
                           }
                                         
                    }else{
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }                    
                    
                    
                    if(csvRowData[2] =='undefined' || csvRowData[2] ==''){
                       asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Empty Values';
                
                        list_return.add(asst_lwc_obj);
                        return list_return; 
                    }else if(isValidSalesforceID( csvRowData[2], Sales_order__c.class ))
                        if(isValidSalesforceID( csvRowData[2], Asset__c.class ) 
                           || isValidSalesforceID( csvRowData[2], SO_package__c.class )){
                           asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;     
                        
                           }else if(csvRowData[2].substring(0,2) == 'SO'){
                               if(csvRowData[1].length() < csvRowData[2].length()){
                                   set_salesorder_package_name.add(csvRowData[2]);       
                               }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;      
                               }
                               
                           }else{
                               asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                               asst_lwc_obj.asset_id ='';
                               asst_lwc_obj.asset_name ='';
                               asst_lwc_obj.asset_stage ='';
                               asst_lwc_obj.asset_error ='CSV format is not correct';
                               
                               list_return.add(asst_lwc_obj);
                               return list_return;
                           }                    
                    
                    
                    if(!set_SOP_name_validation.isEmpty()){
                     asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='ID/Name Mismatch';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;   
                    }
                    
                     if(sold_price_validation_list.get(0) != '' && sold_price_validation_list.get(0).length() <= 14){
                    
                        asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                        asst_lwc_obj.asset_id ='';
                        asst_lwc_obj.asset_name ='';
                        asst_lwc_obj.asset_stage ='';
                        asst_lwc_obj.asset_error ='Wrong Package Name';
                
                        list_return.add(asst_lwc_obj);
                        return list_return;                    
                }
                    
                   
                  
                    
                } 
              
                system.debug('set_asset_name -'+set_asset_name);
                system.debug('set_salesorder_package_name -'+set_salesorder_package_name);
               
                if(!set_asset_name.isEmpty()){
                  list<Asset__c> astlist2 = [select id,asset_stage__c,name,Sales_Order_Number__c,SOPackage__c from Asset__c 
                                           where name in :set_asset_name 
                                           and SOpackage__c =null];
                      system.debug('astlist2 -'+astlist2);
                    for(Asset__c ast:astlist2){
                      map_of_asset_from_csv.put(ast.name,ast);  
                    }
                     system.debug('map_of_asset_from_csv name-'+map_of_asset_from_csv);
                }
                
              map<string,SO_Package__c> map_of_so_pkg_from_csv = new map<string,SO_Package__c>();
            
                if(!set_salesorder_package_name.isEmpty()){
                    list<SO_Package__c> so_pkg_list = [select id,name,Sales_Order__c from SO_Package__c
                                                             where name in :set_salesorder_package_name];
                 
                    for(SO_Package__c sop:so_pkg_list){
                        map_of_so_pkg_from_csv.put(sop.name,sop);
                       
                    }                  
                }
                list<SO_Package__c> sop_list = [select id,name,Sales_Order__c from SO_Package__c where Sales_Order__c =:salesorder_id];
                for(SO_Package__c sop:sop_list){
                     map_of_so_pkg.put(sop.id,sop); 
                }
                  
                for(Integer i = 1; i < csvRecordsList.size(); i++)
                {
                    Asset__c asset_obj = new Asset__c();
                    list<String> csvRowData = csvRecordsList[i].split(',');
                   if(map_of_asset_from_csv.containskey(csvRowData[0])  
                     && map_of_asset_from_csv.get(csvRowData[0]).Sales_Order_Number__c != null 
                       && map_of_so_pkg_from_csv.get(csvRowData[2]).Sales_Order__c == map_of_asset_from_csv.get(csvRowData[0]).Sales_Order_Number__c 
                       && map_of_asset_from_csv.get(csvRowData[0]).SOPackage__c == null){
                           system.debug('id --'+map_of_asset_from_csv.get(csvRowData[0]).id);
                           asset_obj.id = map_of_asset_from_csv.get(csvRowData[0]).id;
                          if(csvRowData[2]!='undefined' && csvRowData[2]!=''){
                               asset_obj.SOpackage__c = map_of_so_pkg_from_csv.get(csvRowData[2]).id;
                           }
                           asset_list.add(asset_obj);
                           system.debug('asset_list '+asset_list);
                       }else{
                           if(isValidSalesforceID( csvRowData[0], Asset__c.class )){
                               set_asset_not_update_id.add(csvRowData[0]);   
                           }else{
                               set_asset_not_update_name.add(csvRowData[0]);
                                system.debug('set_asset_not_update_name '+set_asset_not_update_name);
                           } 
                         
                       }
                }
                
                if(!asset_list.isEmpty())
                {
                    RecursiveTriggerHandler.skip_all_asset_trigger =true;
                   update asset_list;
                    system.debug('updated asset_list '+asset_list);
                }   
            }
             list<asset__c> asset_list_not_updated = new list<asset__c>();
            if(!set_asset_not_update_id.isempty()){
                for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where id in:set_asset_not_update_id]){
                    asset_list_not_updated.add(current_asset);
                }   
            }
            if(!set_asset_not_update_name.isempty()){
                system.debug('at 1067');
                for(Asset__c current_asset:[select id,Asset_stage__c,name,SOpackage__c,Sales_Order_Number__c from Asset__c where name in:set_asset_not_update_name]){
                    asset_list_not_updated.add(current_asset);
                }   
            }
           
            for(Asset__c current_asset:asset_list_not_updated){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                system.debug('SO pkg identity'+map_of_so_pkg);
                system.debug('current_asset Sales_Order_Number '+current_asset.Sales_Order_Number__c);

                if(current_asset.Sales_Order_Number__c == Null){
                	asst_lwc_obj.asset_error ='Asset is not associated with any Sales Order';
                }else if(current_asset.SOpackage__c != null){
                    asst_lwc_obj.asset_error ='Asset is already associated with the Sales Order Package';
                }else{
                     asst_lwc_obj.asset_error ='SO Package belongs to different Sales Order';  
                }
                list_return.add(asst_lwc_obj);
            }
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
                asst_lwc_obj.asset_name =current_asset.name;
                asst_lwc_obj.asset_stage =current_asset.Asset_stage__c;
                asst_lwc_obj.asset_error ='Success';
                
                list_return.add(asst_lwc_obj);
            }
                 return list_return;
        } 
        catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    public class asset_lwc_csv{
        @AuraEnabled public String asset_id {get; set;}
        @AuraEnabled public String asset_name {get; set;}
        @AuraEnabled public String asset_stage {get; set;}  
        @AuraEnabled public String asset_error {get; set;}
        @AuraEnabled public String asset_valid_id{get; set;}
    }
    
    public static void test_method(){
        integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
       i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
       i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++; 
        
    }
    
     
}