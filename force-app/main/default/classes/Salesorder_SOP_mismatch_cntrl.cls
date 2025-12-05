public class Salesorder_SOP_mismatch_cntrl {
    
    @AuraEnabled
    public static wrapped_object_details get_object_name_and_Id(id SoID){
        Id recordId = SoID;
        String sObjName = recordId.getSObjectType().getDescribe().getName();
        System.debug('Object Name: '+ recordId.getsobjecttype());
        if(sObjName == 'SO_Package__c'){
         SO_Package__c Sop_obj = [select id,name,Sales_Order__c,Sales_Order__r.name from SO_Package__c where id=:SoID];
         SoID = Sop_obj.Sales_Order__c;
         wrapped_object_details wrap_obj = new wrapped_object_details();
          wrap_obj.Salesorder_id = Sop_obj.Sales_Order__c;
          wrap_obj.Salesorder_name = Sop_obj.Sales_Order__r.name;
            return wrap_obj;
        }else{
          Sales_Order__c So_obj = [select id,name from Sales_Order__c where id=:SoID];  
          wrapped_object_details wrap_obj = new wrapped_object_details();
          wrap_obj.Salesorder_id = So_obj.id;
          wrap_obj.Salesorder_name = So_obj.name;
          
          return wrap_obj;  
        }
    }
    
    @AuraEnabled
    public static wrapped_so_pkg_details get_pkg_list(id SoID){
        Id Sales_order_id;
        Id recordId = SoID;
        String sObjName = recordId.getSObjectType().getDescribe().getName();
        System.debug('Object Name: '+ recordId.getsobjecttype());
        wrapped_so_pkg_details wrap_pkg_obj = new wrapped_so_pkg_details();
        if(sObjName == 'SO_Package__c'){           
            
            SO_Package__c Sop_obj = [select id,name,Sales_Order__c from SO_Package__c where id=:SoID]; 
            Sales_order_id = Sop_obj.Sales_Order__c;
            list<SO_Package__c> Sop_list = [select id,name from SO_Package__c where Sales_Order__c=:Sales_order_id];
            system.debug('Sales_order_id '+Sales_order_id);
            system.debug('Sop_list '+Sop_list);
            wrap_pkg_obj.SO_pkg_id = SoID;
            wrap_pkg_obj.so_pkg_list = Sop_list;
        }else if(sObjName == 'Sales_order__c'){
             list<SO_Package__c> Sop_list = [select id,name from SO_Package__c where Sales_Order__c=:SoID];
             wrap_pkg_obj.SO_pkg_id = '';
            wrap_pkg_obj.so_pkg_list = Sop_list;
        }     
        return wrap_pkg_obj; 
    }
    
    @AuraEnabled
    public static list<Asset_list> get_asset_sop_so_mismatch(id SoID){
        Id recordId = SoID;
        Id So_pkg_id;
        list<Asset__c> Asset_list = new list<Asset__c>();
        String sObjName = recordId.getSObjectType().getDescribe().getName();
        System.debug('Object Name: '+ recordId.getsobjecttype());
        if(sObjName == 'SO_Package__c'){
         So_pkg_id = SoID;   
         SO_Package__c So_obj = [select id,name,Sales_Order__c from SO_Package__c where id=:SoID];
         SoID = So_obj.Sales_Order__c;   
        }
        list<Asset_list> asset_wrap =new list<Asset_list>();
        list<Asset_list> asset_wrap_secnd_list =new list<Asset_list>();
        list<Asset_list> asset_wrap_combined_list =new list<Asset_list>();
        list<SO_Package__c> so_list =[Select id from SO_Package__c where Sales_Order__c =:SoID];
        map<id,SO_Package__c> sop_map =new map<id,SO_Package__c>(so_list);
        if(So_pkg_id == null){
           Asset_list = [select id,name,Sales_Order_Number__r.Name,SOPackage__r.Name 
                         from Asset__c 
                         where Sales_Order_Number__c =:SoID];  
        }else{
          system.debug('pkg id not null');  
          system.debug('So_pkg_id '+So_pkg_id);
            system.debug('SoID '+SoID);
          Asset_list = [select id,name,Sales_Order_Number__r.Name,SOPackage__r.Name 
                        from Asset__c 
                        where Sales_Order_Number__c =:SoID 
                        And SOPackage__c =:So_pkg_id
                        order by createddate asc];    
        }
        system.debug('Asset_list '+Asset_list);
        for(Asset__c ast:Asset_list){
            if((!sop_map.containskey(ast.SOPackage__c) || ast.Sales_Order_Number__c!=SoID)&& ast.SOPackage__c!=null){
                Asset_list ast_wrap =new Asset_list();
                ast_wrap.Asset_id = ast.id;
                ast_wrap.Name =ast.Name;
                ast_wrap.SO_Number=ast.Sales_Order_Number__r.Name;
                ast_wrap.SOP_name=ast.SOPackage__r.Name;
                ast_wrap.list_format = 'slds-text-color_error';
                asset_wrap.add(ast_wrap);
            }else{
                Asset_list ast_wrap1 =new Asset_list();
                ast_wrap1.Asset_id = ast.id;
                ast_wrap1.Name =ast.Name;
                ast_wrap1.SO_Number=ast.Sales_Order_Number__r.Name;
                ast_wrap1.SOP_name=ast.SOPackage__r.Name;
                ast_wrap1.list_format = '';
                asset_wrap_secnd_list.add(ast_wrap1);  
            }
            
            
        }
        
        asset_wrap_combined_list.addall(asset_wrap);
        asset_wrap_combined_list.addall(asset_wrap_secnd_list);
        system.debug('size '+asset_wrap_combined_list.size());
        return asset_wrap_combined_list;
    }
    public class Asset_list{
        @AuraEnabled public String Asset_id;
        @AuraEnabled public String Name;
        @AuraEnabled public String SO_Number;
        @AuraEnabled public String SOP_name;
        @AuraEnabled public String list_format;
    }
    
    public class wrapped_object_details{
        @AuraEnabled public String Salesorder_id;
        @AuraEnabled public String Salesorder_name;
        
    }
    
    public class wrapped_so_pkg_details{
        @AuraEnabled public String SO_pkg_id;
        @AuraEnabled public list<SO_Package__c> so_pkg_list;
        
    }
    
    @AuraEnabled
    public static string update_Asset(list<string> astids, id salesorder_id,id Sopkg_id){
      set<id> asst_set= new set<id>();
      list<asset__c> updated_asset_list = new list<asset__c>();  
        for(string ast:astids){
            asst_set.add(ast);
        }  
      list<asset__c> astlist = [select id,name from asset__c where id in:asst_set];
        for(asset__c asst:astlist){
            Asset__c astobj = new Asset__c();
            astobj.id = asst.id;
            if(salesorder_id != null){
              astobj.Sales_Order_Number__c = salesorder_id;     
            }
            if(Sopkg_id != null){
              astobj.SOPackage__c = Sopkg_id;     
            }
            updated_asset_list.add(astobj);
        }
        
        if(!updated_asset_list.isEmpty()){
           update updated_asset_list;
             return 'Success';
        }
        return '';
    }
    
    @AuraEnabled
    public static list<asset_lwc_csv> remove_so_and_sopkg(list<string> asstlist , id sales_order_id){
        try{            
            
            sales_order__c soobj = [select id,name,type__c from sales_order__c where id =:sales_order_id];
            
            set<id> asset_set = new set<id>();
            list<asset_lwc_csv> list_return =new list<asset_lwc_csv>();
            list<asset__c> assetlist = new list<asset__c>();
            list<asset__c> updated_asset_list = new list<asset__c>();   
            for(string str:asstlist){
                asset_set.add(str);
            }
            if(!asset_set.isEmpty()){
                assetlist = [select id,name from asset__c where id in:asset_set];    
            }
            
            if(!assetlist.isEmpty()){
                for(asset__c ast:assetlist){
                    asset__c astobj = new asset__c();
                    astobj.id = ast.id;
                    astobj.Sales_Order_Number__c = null;
                    astobj.SOPackage__c = null;
                    astobj.asset_stage__c = soobj.type__c;
                    astobj.Sold_Price__c = null;
                    astobj.Allocated__c = false;
                    updated_asset_list.add(astobj);
                }  
            }
            
            if(!updated_asset_list.isEmpty()){
                update updated_asset_list;
                system.debug('updated_asset_list '+updated_asset_list);
            }
            
            for(Asset__c current_asset:[select id,name,Asset_stage__c from asset__c where id in:updated_asset_list]){
                asset_lwc_csv asst_lwc_obj =new asset_lwc_csv();
                asst_lwc_obj.asset_id =current_asset.id;
          //      asst_lwc_obj.assetlist.add(current_asset.id);
                asst_lwc_obj.asset_status ='Success';
                
                list_return.add(asst_lwc_obj);
            }
            return list_return;
        } catch (Exception e) 
        {
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    @AuraEnabled
    public static string remove_sopkg(list<string> asstlist){
     set<id> asset_set = new set<id>();
     list<asset__c> assetlist = new list<asset__c>();
     list<asset__c> updated_asset_list = new list<asset__c>();   
        for(string str:asstlist){
            asset_set.add(str);
        }
        if(!asset_set.isEmpty()){
         assetlist = [select id,name from asset__c where id in:asset_set];    
        }
        
        if(!assetlist.isEmpty()){
            for(asset__c ast:assetlist){
                asset__c astobj = new asset__c();
                astobj.id = ast.id;
                astobj.SOPackage__c = null;
                updated_asset_list.add(astobj);
            }  
        }
        
        if(!updated_asset_list.isEmpty()){
            update updated_asset_list;
            return 'Success';
        }
        return '';      
        
    }
    
    @AuraEnabled
    public static list<SO_Package__c> get_new_package_list(id new_so_id){
       
         list<SO_Package__c> sop_list =[Select id,name 
                                       from SO_Package__c 
                                       where Sales_Order__c =:new_so_id 
                                       Order by createddate desc];
        
        return sop_list; 
    }
    
    @AuraEnabled
    public static string update_assets_So_and_SOp(list<string> astlist,id new_so_id, id new_sop_id){
        
        set<id> asset_set = new set<id>();
        list<asset__c> assetlist = new list<asset__c>();
     list<asset__c> updated_asset_list = new list<asset__c>();   
        for(string str:astlist){
            asset_set.add(str);
        }
        if(!asset_set.isEmpty()){
         assetlist = [select id,name from asset__c where id in:asset_set];    
        }
        
        if(!assetlist.isEmpty()){
            for(asset__c ast:assetlist){
                asset__c astobj = new asset__c();
                astobj.id = ast.id;
                if(new_sop_id != null){
                   astobj.SOPackage__c = new_sop_id;   
                }
                astobj.Sales_Order_Number__c = new_so_id;
                updated_asset_list.add(astobj);
            }  
        }
        
        if(!updated_asset_list.isEmpty()){
            update updated_asset_list;
            return 'Success';
         
        } 
        return '';
        
    }
    
    @AuraEnabled
    public static string update_assets_Sop(list<string> astlist, id new_sop_id){
        
        set<id> asset_set = new set<id>();
        list<asset__c> assetlist = new list<asset__c>();
     list<asset__c> updated_asset_list = new list<asset__c>();   
        for(string str:astlist){
            asset_set.add(str);
        }
        if(!asset_set.isEmpty()){
         assetlist = [select id,name from asset__c where id in:asset_set];    
        }
        
        if(!assetlist.isEmpty()){
            for(asset__c ast:assetlist){
                asset__c astobj = new asset__c();
                astobj.id = ast.id;
                if(new_sop_id != null){
                   astobj.SOPackage__c = new_sop_id;   
                }              
                updated_asset_list.add(astobj);
            }  
        }
        
        if(!updated_asset_list.isEmpty()){
            update updated_asset_list;
            return 'Success';
         
        } 
        return '';
        
    }
    
    @AuraEnabled
    public static list<asset_csv_return> get_csv(list<string> assetlist){
        list<asset_csv_return> asset_csv_list = new list<asset_csv_return>();
        for(asset__c ast: [select id,name,Asset_stage__c from asset__c where id in:assetlist]){
            asset_csv_return asset_csv_obj = new asset_csv_return();
            asset_csv_obj.asset_id = ast.id;
            asset_csv_obj.asset_name = ast.name;
            asset_csv_obj.asset_stage = ast.Asset_stage__c;
            asset_csv_list.add(asset_csv_obj);            
        }
        system.debug('asset_csv_list '+asset_csv_list);
        return asset_csv_list;
    }
    
    public class asset_lwc_csv{
        @AuraEnabled public String asset_id {get; set;}
         @AuraEnabled public String asset_name {get; set;}
        @AuraEnabled public String asset_stage {get; set;}
        @AuraEnabled public String asset_status {get; set;}
        @AuraEnabled public list<String> assetlist {get; set;}
       
    }
    public class asset_csv_return{
        @AuraEnabled public String asset_id {get; set;}
         @AuraEnabled public String asset_name {get; set;}
        @AuraEnabled public String asset_stage {get; set;}
        @AuraEnabled public list<String> assetlist {get; set;}
       
    }
}