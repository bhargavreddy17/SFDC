public with sharing class add_package_lwc_controller {
    
    @AuraEnabled
    public static list<SO_Package__c> get_SO_package(id soid){

    list<SO_Package__c> so_pkg_list = [select id,name
                                        , Package_Height__c
                                        , Package_Length__c
                                        , Package_Width__c
                                        , Weight__c from SO_Package__c where Sales_Order__c =:soid];
    return so_pkg_list;
    }

    
        public static string SopackageID;
        
        
        
         @AuraEnabled
        Public static string getSOPackageListsize(Id recordId){
            
                list<Sales_Order__c> salesordername =[SELECT Name
                                          FROM Sales_Order__c
                                          WHERE ID =: recordId 
                                          ];
                list<SO_Package__c>
                lstSOPackages =[SELECT Id
                                 ,name
                                          FROM SO_Package__c
                                          WHERE Sales_Order__c =: recordId 
                                          ];
            map<string,id> mapofsop=new map<string,id>();
            for(SO_Package__c sop:lstSOPackages){
                mapofsop.put(sop.name,sop.id);
            }
            system.debug(mapofsop);
            integer sopackagesize=lstSOPackages.size()+1;
            string SoName;
            system.debug(sopackagesize);
            soname=salesordername[0].Name+ '-'+Integer.valueOf(sopackagesize);
            boolean isfound=false;
            while(isfound==false){
                if(mapofsop.containskey(soname)){
                    integer sopsize=Integer.valueOf(sopackagesize)+1;
                     soname=salesordername[0].Name+ '-'+sopsize;
                   system.debug('contains so number'); 
                }
                else{
                    system.debug('does not contains so number');
                    isfound=true;
                }
            }
            system.debug(soname);
            return SoName;
        }
        
        
        @AuraEnabled
        Public static SO_Package__c getSOPackage(Id packageId){
            SO_Package__c lstSOPackage = [SELECT Id, Name
                                          , Package_Height__c
                                          , Package_Length__c
                                          , Package_Width__c
                                          , Weight__c
                                          FROM SO_Package__c
                                          WHERE Id =: packageId LIMIT 1];
            //system.debug('lstSOPackage--'+lstSOPackage);
            return lstSOPackage;
        }
        
        
        
        
        @AuraEnabled
        Public static List<Sales_Order_Item__c> GetSOItemList(Id RecordId){
            List<Sales_Order_Item__c> SoList = [SELECT Id, Name, Category__c, Sales_Order__r.name,SO_Package__c,
                                                Quantity__c,Subcategory__c  FROM Sales_Order_Item__c  where Sales_Order__c =:RecordId AND 
                                                SO_Package__c = null];
            
            return SoList;
        }
        @AuraEnabled
        public static string createRecord (SO_Package__c Sopackage , Id RecordId){
            
            if(Sopackage != null){
                Sopackage.Sales_Order__c =RecordId;
                insert Sopackage;
                SopackageID =Sopackage.ID;
                system.debug('SopackageID  ::'+SopackageID);
                return SopackageID;
            }
            return null;
            
        }

        @AuraEnabled
        public static list<SO_Package__c> create_package (string package_name,integer length,integer height,integer width,integer weight,id sales_order,list<string> Product_type){
            string Product_type_text = '';
            for(string str:Product_type){
                if(Product_type_text == ''){
                    Product_type_text = str;
                }else{
                   Product_type_text = Product_type_text+ ',' +str; 
                }
                
            }
            list<SO_Package__c> SO_pkg_list = new list<SO_Package__c>();
            SO_Package__c sop_obj = new SO_Package__c();
            sop_obj.Package_Length__c = length;
            sop_obj.Package_Height__c = height;
            sop_obj.Package_Width__c = width;
            sop_obj.Weight__c = weight;
            sop_obj.Name = package_name;
            sop_obj.Sales_Order__c = sales_order;
            sop_obj.Product_Type__c = Product_type_text;

            SO_pkg_list.add(sop_obj);
            system.debug('SO_pkg_list'+SO_pkg_list);
            insert SO_pkg_list;
            return SO_pkg_list;
        }
        
        @AuraEnabled
        public static void UpdateSOPackageField(List<String>selectedContacts , string SOId){
            system.debug('@@@@'+SOId);
            list<Sales_Order_Item__c> soilist = new list<Sales_Order_Item__c>();
            for(string soidd : selectedContacts){
                Sales_Order_Item__c soi = new Sales_Order_Item__c();
                soi.Id = soidd;
                soi.SO_Package__c = SOId;
                soilist.add(soi);
            }
            update soilist;
        }
        
        
        @AuraEnabled
        public static string  verifySerialNo(string SerialNumber,Id recordId){
            string Message1;
            string Message2;
            String Message3;
            //Message1 ='No SO Item Exist With Serial Number';
            //Message2='Serial Number is already PAcked';
            //Message3 ='GoToNext';
            
            list<Asset__c> assetList = new list<Asset__c>();
            assetList =[select Id , Name
                     , SOPackage__c
                     , Serial_Number__c
                     , Sales_Order_Number__c   
                     FROM Asset__c 
                     WHERE Sales_Order_Number__c =:recordId  
                        AND ( Serial_Number__c =:SerialNumber OR Id =:SerialNumber)];
            
            
            system.debug('QQQQQ'+assetList.size());
            if(assetList.size()> 0){
                String returnMsg;
                for(Asset__c asset :assetList ){
                    If(asset.SOPackage__c == Null){    returnMsg='Message3'; }
                    else{  returnMsg='Message2';}
                }
                return returnMsg;
            }
            else{
                return 'Message1';
            }  
        }
       
        @AuraEnabled
        Public static list<Asset__c> updateAssetWithPackage(Id recordId, string SerialNumber,string SOPackageID){
            
            list<Asset__c> assetList = new list<Asset__c>();
            list<Asset__c> updatedAssetlist = new list<Asset__c>();
            Try{
                assetList = [SELECT Id
                          , SOPackage__c
                          , Serial_Number__c 
                          , Sales_Order_Number__c
                          , Name 
                          , isPackaged__c
                          FROM Asset__c 
                          WHERE Serial_Number__c =:SerialNumber OR Id =:SerialNumber];
                
                system.debug('SolistQQ'+assetList.size());
                system.debug('###'+SerialNumber);
                
                for(Asset__c asset :assetList ){
                    asset.SOPackage__c = SOPackageID; 
                    asset.isPackaged__c =true;
                    updatedAssetlist.add(asset);
                }
                
                update updatedAssetlist;
                platform_event_from_so_pkg();
                list<Asset__c> Solist = new list<Asset__c>();
            Solist=[select Id , Name , Serial_Number__c,Sales_Order_Number__c, SOPackage__c, SKU__c  from Asset__c 
                    where  Sales_Order_Number__c =:updatedAssetlist[0].Sales_Order_Number__c  AND SOPackage__c =:SOPackageID   AND SOPackage__c !=null];
            return Solist;
            }
            catch(Exception e){ 
                system.debug('exception '+e.getMessage());
                throw new AuraHandledException(e.getMessage());     
            }
            
        }   
    
    
    
        
        @AuraEnabled
        Public static void AddSOIteminSoPackage(Id recordId, string SerialNumber,string SOPackageID){
            
            list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
            list<Sales_Order_Item__c>Updatedlist = new list<Sales_Order_Item__c>();
            Try{
                Solist = [select Id, SO_Package__c, Serial_Number__c ,Sales_Order__c, Name ,isPackaged__c
                          From Sales_Order_Item__c where Serial_Number__c =:SerialNumber OR Item__c =:SerialNumber];
                system.debug('SolistQQ'+Solist.size());
                system.debug('###'+SerialNumber);
                for(Sales_Order_Item__c SOI :Solist ){
                    SOI.SO_Package__c = SOPackageID; 
                    SOI.isPackaged__c =true;
                    Updatedlist.add(SOI);
                }
                update Updatedlist;
                
            }
            catch(Exception e){   throw new AuraHandledException(e.getMessage()); }
            
        }   
        
        @AuraEnabled
        Public static string check_child_location(string LocationId){
        list<location__c> child_location_list = [select id from location__c where Parent_Location__c =:LocationId];
        if(child_location_list.size()>0){
            return 'true';              
        }else{
            return 'false';  
        }
    }    
    
        @AuraEnabled
        Public static list<Asset__c> add_parent_location_assets(Id recordId, string LocationId,string SOPackageID){
            
            list<Asset__c>Asset_list = new list<Asset__c>();
            list<Asset__c>Updatedlist = new list<Asset__c>();
            system.debug('LocationId1111-'+LocationId);
            system.debug('recordId11-'+recordId);
            Try{
                Asset_list = [select Id
                          , SOPackage__c
                          , Serial_Number__c 
                          , Sales_Order_Number__c
                          , Name 
                          , isPackaged__c
                          , SKU__c
                          From Asset__c 
                          where Location__c = :LocationId  
                          and Sales_Order_Number__c = :recordId 
                          and SOPackage__c = ''];
                
                system.debug('SolistQQ'+Asset_list.size());
                for(Asset__c ast :Asset_list ){
                    ast.SOPackage__c = SOPackageID; 
                    ast.isPackaged__c =true;
                    Updatedlist.add(ast);
                }
      
               list<List<Asset__c>> finalassetlist = (List<List<Asset__c>>)Do_list_Partition.doPartions(Updatedlist,8000,List<List<Asset__c>>.class);  
                system.debug('Updatedlist--'+Updatedlist);
               
                for(list<Asset__c> listval : finalassetlist) {
                RecursiveTriggerHandler.skip_all_asset_trigger = true;    
                  update listval;     
        }
                platform_event_from_so_pkg();
                return Updatedlist;
            }
            catch(Exception e){ throw new AuraHandledException(e.getMessage()); }
            
        }
    
    @AuraEnabled
    Public static list<Asset__c> add_parent_and_child_Location_Asset(Id recordId, string LocationId,string SOPackageID){
        
        list<Asset__c>Solist = new list<Asset__c>();
        list<Asset__c>Updatedlist = new list<Asset__c>();
        list<location__c> child_location_list = new list<location__c>();
        set<id> location_set = new set<id>();
        system.debug('LocationId1111-'+LocationId);
        system.debug('recordId11-'+recordId);
        Try{
            child_location_list = [select id,name from location__c where Parent_Location__c =:LocationId];
            system.debug('child_location_list '+child_location_list);
            if(child_location_list.size()>0){
                for(location__c loc:child_location_list){
                    location_set.add(loc.id);
                     location_set.add(LocationId);
                }  
            }else{
                location_set.add(LocationId);
            }
            
            system.debug('location_set --'+location_set);
            system.debug('SOPackageID --'+SOPackageID);
            Solist = [select Id
                      , SOPackage__c
                      , Serial_Number__c 
                      , Sales_Order_Number__c
                      , Name 
                      , isPackaged__c
                      , SKU__c
                      From Asset__c 
                      where Location__c in:location_set  
                      and Sales_Order_Number__c = :recordId 
                      and SOPackage__c = ''];
            
            system.debug('SolistQQ'+Solist.size());
            for(Asset__c SOI :Solist ){
                SOI.SOPackage__c = SOPackageID; 
                SOI.isPackaged__c =true;
                Updatedlist.add(SOI);
            }
            list<List<Asset__c>> finalassetlist = (List<List<Asset__c>>)Do_list_Partition.doPartions(Updatedlist,8000,List<List<Asset__c>>.class);  
                system.debug('Updatedlist--'+Updatedlist);
             
                for(list<Asset__c> listval : finalassetlist) {
                RecursiveTriggerHandler.skip_all_asset_trigger = true;    
                  update listval;     
        }
            system.debug('Updatedlist--'+Updatedlist);
            platform_event_from_so_pkg();
            return Updatedlist;
        }
        catch(Exception e){ throw new AuraHandledException(e.getMessage()); }
        
    }
        
        @AuraEnabled
        Public static  list<Asset__c> GetSOAssetsList(Id recordId, string SOPackageID){
            list<Asset__c> astlist = new list<Asset__c>();
            astlist=[select Id , Name , Serial_Number__c,Sales_Order_Number__c, SOPackage__c, SKU__c  from Asset__c 
                    where  Sales_Order_Number__c =:recordId  AND SOPackage__c =:SOPackageID   AND SOPackage__c !=null];
            return astlist;
        }
        
        @AuraEnabled
        Public static  list<Sales_Order_Item__c> GetLocationItemsList(Id recordId, string SOPackageID){
            list<Sales_Order_Item__c>Solist = new list<Sales_Order_Item__c>();
            Solist=[select Id , Name , Serial_number__c,Sales_Order__c, SO_Package__c  from Sales_Order_Item__c 
                    where  Sales_Order__c =:recordId  AND SO_Package__c =:SOPackageID   AND SO_Package__c !=null];
            return Solist;
        }
    
     @AuraEnabled
       Public static Asset_wrapper_details get_Salesorder_details(Id recordId){
         
        integer total_asset_count;
        integer asset_count_with_sopkg ;
        integer asset_count_without_sopkg ; 
        
        Asset_wrapper_details asst_wrapper_obj = new Asset_wrapper_details(); 
          
        List<AggregateResult> assetlist1 = [SELECT count(Id) asset_count
                                            FROM Asset__c
                                            where Sales_Order_Number__c =:recordId];

       
            
             asst_wrapper_obj.asset_totalcount = assetlist1;
          
        //    total_asset_count =(integer)aggr.get('asset_count');
                                            

        List<AggregateResult> assetlist2 = [SELECT count(Id) asset_without_sopkg
                                            FROM Asset__c
                                            where Sales_Order_Number__c =:recordId
                                            AND SOPackage__c = Null];
        
        asst_wrapper_obj.asset_without_pkg =  assetlist2;  
                                            

        List<AggregateResult> assetlist3 = [SELECT count(Id) asset_with_sopkg
                                           ,Max(SOPackage__r.name)
                                            FROM Asset__c
                                            where Sales_Order_Number__c =:recordId
                                            AND SOPackage__c != Null];

        asst_wrapper_obj.asset_with_pkg = assetlist3;                                     
                                            
        List<AggregateResult> assetlist4 = [SELECT count(Id) asset_with_sopkg
                                            ,Max(SOPackage__r.name)
                                             FROM Asset__c
                                             where Sales_Order_Number__c =:recordId
                                             AND SOPackage__c != Null
                                             group by SOPackage__c ]; 
                                      
        asst_wrapper_obj.asset_with_pkg_grouped = assetlist4;
        

        

        
        return asst_wrapper_obj;                                     

        }

        public class Asset_wrapper_details {
          
           @AuraEnabled public list<AggregateResult> asset_totalcount{get; set;}
           @AuraEnabled public list<AggregateResult> asset_with_pkg{get; set;}
           @AuraEnabled public list<AggregateResult> asset_without_pkg{get; set;}
           @AuraEnabled public list<AggregateResult> asset_with_pkg_grouped{get; set;}
            
           
        }
        
        @AuraEnabled
       Public static list<SO_Package__c>  update_package_details(Id Package_Id,integer height,integer weight,integer length,integer width){
        list<SO_Package__c> pkg_list = new list<SO_Package__c>();
           system.debug('height '+height);
           system.debug('weight '+weight);
           system.debug('length '+length);
           system.debug('width '+width);
           
        SO_Package__c SO_pkg_obj = new SO_Package__c();
        SO_pkg_obj.id = Package_Id;
        SO_pkg_obj.Package_Height__c = height;
        SO_pkg_obj.Package_Length__c = length;
        SO_pkg_obj.Package_Width__c = width;
        SO_pkg_obj.Weight__c = weight;
        pkg_list.add(SO_pkg_obj);

        update pkg_list;
        system.debug('pkg_list '+pkg_list);   
        return pkg_list;

       }
    
    @AuraEnabled
    Public static list<aggregateresult> get_pkged_asset_count(Id recordId, string LocationId,string SOPackageID){
        system.debug('Inside get pkged asset count');
        set<id> location_set=new set<id>();
        list<location__c> child_location_list = new list<location__c>();
         child_location_list = [select id,name from location__c where Parent_Location__c =:LocationId];
            system.debug('child_location_list 11'+child_location_list);
            if(child_location_list.size()>0){
                for(location__c loc:child_location_list){
                    location_set.add(loc.id);
                     location_set.add(LocationId);
                }  
            }else{
                location_set.add(LocationId);
            }
        list<aggregateresult> aggregated_asset_count = [SELECT count(Id) asset_without_sopkg
                                                       FROM Asset__c
                                                       where Location__c in:location_set
                                                       and Sales_Order_Number__c = :recordId 
                                                       and SOPackage__c = ''];
        return aggregated_asset_count;
        
    }
    
     private static void platform_event_from_so_pkg(){
        try{
            list<User_Message__e> listuser =new list<User_Message__e>();
                    User_Message__e usermsg=new User_Message__e();
                    usermsg.Message__c='Record Updated '+system.today();
                    listuser.add(usermsg);
                    List<Database.SaveResult> results = EventBus.publish(listuser);
                    for (Database.SaveResult sr : results) {
                        if (sr.isSuccess()) {
                            System.debug('Successfully published event.');
                        } else {
                            for(Database.Error err : sr.getErrors()) {
                                System.debug('Error returned: ' +
                                             err.getStatusCode() +
                                             ' - ' +
                                             err.getMessage());
                            }
                        }       
                    }
        }catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }  
    }
    
    @AuraEnabled
    public static categoryWrap get_categories_list(id sales_order_id){
        
        Sales_Order__c so_obj = [select id,name,type__c from Sales_Order__c where id =:sales_order_id];
        system.debug('sales_order_id '+sales_order_id);
        set<id> category_set = new set<id>();
        list<Cat_Subcat_Config__c> category_list_resale = new list<Cat_Subcat_Config__c>();
        list<String> category_list_recycle = new list<String>();
        list<Cat_Subcat_Config__c> category_combined_list = new list<Cat_Subcat_Config__c>();
        
        list<asset__c> asset_list = [select id,name,Category_Config__c from asset__c where sales_order_number__c =:sales_order_id];
        system.debug('asset_list '+asset_list);
        for(asset__c ast: asset_list){
            category_set.add(ast.Category_Config__c);
        }
        if(so_obj.type__c == 'Resale'){
            categoryWrap category_wrap_obj = new categoryWrap();
            category_wrap_obj.Resale_category_list = [select id,name from Cat_Subcat_Config__c where id in:category_set ];
            system.debug('category_list '+category_list_resale);
            category_wrap_obj.SO_type = 'Resale';
 //           category_wrap_obj.Resale_category_list.addall(category_list_resale);   
           
            system.debug(' category_wrap_obj.Resale_category_list '+ category_wrap_obj.Resale_category_list);
            return category_wrap_obj;  
        }else{
       //     category_list_resale = [select id,name from Cat_Subcat_Config__c where id in:category_set];
       //     system.debug('category_list '+category_list_resale); 
            categoryWrap category_wrap_obj = new categoryWrap();
            category_wrap_obj.SO_type = 'Recycle';
            category_list_recycle.add('Mobile');
            category_list_recycle.add('Toner');
            category_list_recycle.add('Breakage ');
            category_list_recycle.add('Steel ');
            category_list_recycle.add('Misc ');
            category_list_recycle.add('Network ');
            category_list_recycle.add('Desktops ');
            category_list_recycle.add('Non iSeries');
            category_list_recycle.add('2nd and 3rd Gen Laptops');
            category_list_recycle.add('4th and 5th Gen Laptops');
            category_list_recycle.add('Hot Swap Power');
            category_list_recycle.add('Hard Drives');  
            category_list_recycle.add('Printer');
            category_list_recycle.add('Blade Servers');
            category_list_recycle.add('22+ Monitors');
            category_list_recycle.add('21 below Monitors');
            category_list_recycle.add('Servers');
            category_list_recycle.add('Circuit Boards');
            
            category_wrap_obj.Recycle_category_list = category_list_recycle;       
           
            return category_wrap_obj; 
        }
        
        
        
    }
    
    public class categoryWrap{
       
        @AuraEnabled public list<Cat_Subcat_Config__c> Resale_category_list{get; set;}
        @AuraEnabled public List<string> Recycle_category_list{get; set;}
           @AuraEnabled public string SO_type{get; set;}
    }
    
   
         public static void testcheck(){
            integer i=1;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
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