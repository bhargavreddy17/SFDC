public class sales_order_package_controller {
    
    public static void update_asset_location(list<SO_Package__c> SOlist,map<id,SO_Package__c>oldmap_of_sopackage){
        set<id> soIds = new set<id>();
        set<id> sopackgids = new set<id>();
        list<asset__c> updatedassetlist = new list<asset__c>();
        map<id,SO_Package__c> sopackagemap =new map<id,SO_Package__c>();
        for(SO_Package__c so:SOlist){ 
            if(so.Package_Stage__c=='Shipped' && so.Package_Stage__c!=oldmap_of_sopackage.get(so.id).Package_Stage__c ){
                soIds.add(so.Sales_Order__c);
                sopackgids.add(so.id);
                sopackagemap.put(so.Sales_Order__c,so);
            }
        }
        System.debug('soIds'+soIds);
        System.debug('sopackgids'+sopackgids);
        System.debug('sopackagemap'+sopackagemap);
        map<id,Sales_Order__c> somap;
        if(!soIds.isEmpty()){
            somap =new map<id,Sales_Order__c>([select id,type__c from Sales_Order__c where id in:soIds]);
        }
        list<Location__c> loc_list=[Select id, Name from Location__c where Name='Sold' or Name ='Recycled Out'];
        map<String,Id> map_loc = new map<String,Id>();
        for(Location__c loc:loc_list){
            map_loc.put(loc.name,loc.id);
        }
        list<asset__c> asstlist=new list<asset__c>();
        if(!sopackgids.isEmpty()){   
            for(asset__c ast: [select id,SOPackage__c,Sales_Order_Number__c from asset__c where SOPackage__c in:sopackgids]){
                asset__c astobj = new asset__c();
                System.debug('ast.Sales_Order_Number__c'+ast.Sales_Order_Number__c);
                System.debug('ast.Sales_Order_Number__c'+ast.SOPackage__c);
                System.debug('somap.get(ast.Sales_Order_Number__c).Type__c'+somap.get(ast.Sales_Order_Number__c).Type__c);
                System.debug('sopackagemap.get(ast.Sales_Order_Number__c).Package_Stage__c'+sopackagemap.get(ast.Sales_Order_Number__c).Package_Stage__c);
                if(sopackagemap.get(ast.Sales_Order_Number__c).Package_Stage__c == 'Shipped' && somap.get(ast.Sales_Order_Number__c).Type__c == 'Resale'){
                    astobj.Location__c = map_loc.get('Sold');
                    astobj.Asset_Stage__c = 'Sold';
                    astobj.id = ast.id;
                    updatedassetlist.add(astobj);
                }else if(sopackagemap.get(ast.Sales_Order_Number__c).Package_Stage__c == 'Shipped' && somap.get(ast.Sales_Order_Number__c).Type__c == 'Recycle'){
                    astobj.Location__c = map_loc.get('Recycled Out');
                    astobj.Asset_Stage__c = 'Sold';
                    astobj.id = ast.id;
                    updatedassetlist.add(astobj);
                } 
            }
        }
        if(updatedassetlist.size()<5000)
        {
            RecursiveTriggerHandler.skip_all_asset_trigger =true;
            update updatedassetlist;
        }
        else{
            Database.executebatch(new batch_asset_update_by_sopackage(sopackgids,true,soIds), 200);
        }
    }
   /* 
    public static void update_package_name(list<SO_Package__c> SOlist){
        string SoName;
        set<id> salesorder_set = new set<id>();
        map<string,id> map_of_sopkg=new map<string,id>();
        for(SO_Package__c sop:SOlist){
            salesorder_set.add(sop.Sales_Order__c);
        }
        list<SO_Package__c>lst_so_packages =[SELECT Id,name
                                             FROM SO_Package__c
                                             WHERE Sales_Order__c in:salesorder_set 
                                            ];
        list<Sales_Order__c> list_of_salesorder =[SELECT Name
                                                  FROM Sales_Order__c
                                                  WHERE ID in: salesorder_set 
                                                 ];
        
        for(SO_Package__c sop:lst_so_packages){
            map_of_sopkg.put(sop.name,sop.id);
        }
        system.debug('map_of_sopkg '+map_of_sopkg);
        integer sopackagesize=lst_so_packages.size()+1;
        SoName = list_of_salesorder[0].name+ '-'+Integer.valueOf(sopackagesize);
        system.debug('SoName '+SoName);
        boolean isfound=false;
        while(isfound==false){
            if(map_of_sopkg.containskey(SoName)){
                integer sopsize=Integer.valueOf(sopackagesize)+1;
                SoName=list_of_salesorder[0].Name+ '-'+sopsize;
                system.debug('contains so number');
                system.debug('package name '+soname); 
                
            }
            else{
                system.debug('does not contains so number');
                isfound=true;
            }
        }
        for(SO_Package__c sop:SOlist){
            system.debug('inside final loop');
            system.debug('SoName 1 '+SoName);
            sop.Name = SoName;
        }
    } */
    public static void update_package_name_New(list<SO_Package__c> SOlist){
        set<id> salesorder_set = new set<id>();
        map<id,Integer> map_of_sopkg=new map<id,Integer>();
        map<Id,String> map_of_soName=new map<Id,String>();
        for(SO_Package__c sop:SOlist){
            salesorder_set.add(sop.Sales_Order__c);
        }
        list<Sales_Order__c> list_of_salesorder =[SELECT Id, Name
                                                  FROM Sales_Order__c
                                                  WHERE ID in: salesorder_set 
                                                 ];
        list<AggregateResult>lst_so_packages =[SELECT Count(Id) count_id,Sales_Order__c
                                             FROM SO_Package__c
                                             WHERE Sales_Order__c in:salesorder_set 
                                               group by Sales_Order__c
                                            ];
        For(AggregateResult Agg_obj:lst_so_packages){
            map_of_sopkg.put((Id)Agg_obj.get('Sales_Order__c'),(Integer)Agg_obj.get('count_id'));
		}
        For(Sales_Order__c so:list_of_salesorder){
            map_of_soName.put(so.Id,so.Name);
        }
        For(SO_Package__c sop:SOlist){
            integer packagecount =0;
            if(map_of_sopkg.get(sop.Sales_Order__c)==null){
                packagecount=0;
                    }else{
                        packagecount=map_of_sopkg.get(sop.Sales_Order__c);
                    }
            sop.Name=map_of_soName.get(sop.Sales_Order__c)+'-'+(packagecount+1);
            map_of_sopkg.put(sop.Sales_Order__c,(packagecount+1));
        }
    }
}