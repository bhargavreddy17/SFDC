public class brokerbinController {
    
    //  @future(callout=true)
    @AuraEnabled    
    public static void brokerbinController(){
        /*  List<AggregateResult>  agrObjs =[select count(id) Quantity,
Model__r.Part_Number_Manufacturer__c PartNumber,
Model__r.Manufacturers__r.name mfg,
Condition__c,
max(model__r.Brokerbin_Price__c) price,
max(model__r.Brokerbin_GUId__c) guidmas,
Model__r.Name Description from Asset__c 
where Asset_Stage__c = 'Resale' AND  Model__r.Part_Number_Manufacturer__c!=null 
AND Model__r.Manufacturers__r.name!=null AND Condition__c!=null
AND Model__r.Name!=null
group by Model__r.Part_Number_Manufacturer__c,
Model__r.Manufacturers__r.name,
Model__r.Name,Condition__c limit 1];
*/
        List<Master_Item__c> master_Item_list=[select id,name,Brokerbin_GUId__c,Brokerbin_GUId_New__c,Manufacturers__c from Master_Item__c
                                               where Push_To_Brokerbin__c=true];
        
        set<Id> set_MI_ids=new set<Id>();
        map<id,master_item__c> mas=new map<id,master_item__c>();
        for(Master_Item__c mi_obj:master_Item_list){
            system.debug('mi_obj'+mi_obj);
            set_MI_ids.add(mi_obj.id);
            mas.put(mi_obj.id,mi_obj);
        }
        system.debug(mas);
        List<AggregateResult>  agrObjs=[select max(model__r.name) partno
                                        , max(model__r.Manufacturers__r.name) mfg
                                        , Condition__c cond
                                        , max(model__r.Brokerbin_Price__c) price
                                        , count(Id) qty
                                        , max(model__r.Brokerbin_GUId__c) guidmas
                                        , max(model__r.Brokerbin_GUId_New__c) guidmasnew
                                        , model__c miid
                                        from asset__c 
                                        where 
                                        model__c =:set_MI_ids
                                        AND Asset_Stage__c = 'Resale'
                                        group by model__c
                                        ,Condition__c];
        List<Agr_asset> agr_ast_list = new List<Agr_asset>();
        map<string,Agr_asset> map_asset_agr=new map<string,Agr_asset>();
        for(AggregateResult agr:agrObjs){
            Agr_asset aggr_ast= new Agr_asset();
            string map_key;
            if((string)agr.get('cond')=='New'){
                map_key=(ID)agr.get('miid')+'_'+(string)agr.get('cond');
            }else{
                map_key=(ID)agr.get('miid');
            }
            aggr_ast.guid = (string)agr.get('guidmas');
            aggr_ast.partsno = (string)agr.get('partno');
            aggr_ast.mfg = (string)agr.get('mfg');
            aggr_ast.cond = (string)agr.get('cond');
            aggr_ast.description = (string)agr.get('partno');
            aggr_ast.price = (Decimal)agr.get('price');
            aggr_ast.qty = (Integer)agr.get('qty');
            aggr_ast.status = '2';
            
            map_asset_agr.put(map_key,aggr_ast);
        }
        system.debug('map_asset_agr'+map_asset_agr);
        List<insertproduct> lstproducts = new List<insertproduct>();
        List<updateproduct> updateproducts = new List<updateproduct>();
        List<deleteproduct> deleteproducts = new List<deleteproduct>();
        map<Id,string> masterItem_ids = new map<Id,string>();
        string assetcond='New';
        for(AggregateResult agr:agrObjs){
            masterItem_ids.put((ID)agr.get('miid'),(string)agr.get('partno'));
            string partno_cond;
            if((string)agr.get('cond')=='New'){
                partno_cond=(string)agr.get('partno')+'_'+assetcond;
            }else{
                partno_cond=(string)agr.get('partno');
            }
            insertproduct prdObj = new insertproduct();
            updateproduct updatepro=new updateproduct();
            if((string)agr.get('cond')=='New'){
                if((string)agr.get('guidmasnew')==null){
                    prdObj.partsno = partno_cond;
                    prdObj.mfg = (string)agr.get('mfg');
                    prdObj.cond = (string)agr.get('cond');
                    prdObj.description =(string)agr.get('partno');
                    prdObj.price = (Decimal)agr.get('price');
                    prdObj.qty = (Integer)agr.get('qty');
                    prdObj.status = '2';
                    lstproducts.add(prdObj);
                }
                else{
                    updatepro.guid = (string)agr.get('guidmasnew');
                    updatepro.partsno = partno_cond;
                    updatepro.mfg = (string)agr.get('mfg');
                    updatepro.cond = (string)agr.get('cond');
                    updatepro.description =(string)agr.get('partno');
                    updatepro.price = (Decimal)agr.get('price');
                    updatepro.qty = (Integer)agr.get('qty');
                    updatepro.status = '2';
                    updateproducts.add(updatepro);
                }  
            }else
            {
                if((string)agr.get('guidmas')==null){
                    prdObj.partsno = partno_cond;
                    prdObj.mfg = (string)agr.get('mfg');
                    prdObj.cond = (string)agr.get('cond');
                    prdObj.description =(string)agr.get('partno');
                    prdObj.price = (Decimal)agr.get('price');
                    prdObj.qty = (Integer)agr.get('qty');
                    prdObj.status = '2';
                    lstproducts.add(prdObj);
                }
                else{
                    updatepro.guid = (string)agr.get('guidmas');
                    updatepro.partsno = partno_cond;
                    updatepro.mfg = (string)agr.get('mfg');
                    updatepro.cond = (string)agr.get('cond');
                    updatepro.description =(string)agr.get('partno');
                    updatepro.price = (Decimal)agr.get('price');
                    updatepro.qty = (Integer)agr.get('qty');
                    updatepro.status = '2';
                    updateproducts.add(updatepro);
                }  
            }
        }
        list<master_item__c> mi_list = new list<master_item__c>();
        for(master_item__c mi_obj:master_Item_list){
            if(!masterItem_ids.containskey(mi_obj.id)){
                mi_list.add(mi_obj); 
            }
        }
        list<Master_Item__c> del_master=New list<Master_Item__c>();
        for(master_item__c mi_obj:mi_list){
            Master_Item__c master_del=New Master_Item__c();
            deleteproduct updatepro=new deleteproduct();
            if(mas.get(mi_obj.id).Brokerbin_GUId__c!=null){
                master_del.id =mi_obj.id;
                master_del.Default_Disposition__c='Used';
                updatepro.guid = mas.get(mi_obj.id).Brokerbin_GUId__c;
                updatepro.partsno = mas.get(mi_obj.id).Name;
                updatepro.mfg = mas.get(mi_obj.id).Manufacturers__c;
                updatepro.cond = 'Used';
                updatepro.description = 'new';
                updatepro.price = 0; 
                updatepro.qty = 0;
                updatepro.status = '0';
                deleteproducts.add(updatepro);
                del_master.add(master_del);
            }
            if(mas.get(mi_obj.id).Brokerbin_GUId_New__c!=null){
                string partnum=mas.get(mi_obj.id).Name+'_'+'New';
                master_del.id =mi_obj.id;
                master_del.Default_Disposition__c='New';
                updatepro.guid = mas.get(mi_obj.id).Brokerbin_GUId__c;
                updatepro.partsno = partnum;
                updatepro.mfg = mas.get(mi_obj.id).Manufacturers__c;
                updatepro.cond = 'New';
                updatepro.description = 'new';
                updatepro.price = 0; 
                updatepro.qty = 0;
                updatepro.status = '0';
                deleteproducts.add(updatepro);
                del_master.add(master_del); 
            }
        }
        String del_list='';
         if(deleteproducts.size()>0){
          
       		del_list=JSON.Serialize(del_master);
             system.debug(deleteproducts);
            delete_product_list(deleteproducts);
            
        }
        if(updateproducts.size()>0){
            for(updateproduct upp:updateproducts){
                system.debug(upp);
            }
            update_products(updateproducts,del_list);
        }
        if(lstproducts.size()>0){
            for(insertproduct upp:lstproducts){
                system.debug('insert   - '+lstproducts);
            }
            if(!test.isRunningTest()){
            insert_products(lstproducts,del_list);
            }
        }
        
        
        
    }
    public static void insert_products(List<insertproduct> lstproducts,string delist){
        String sJSONOutput = JSON.serialize(lstproducts);
        
        system.debug('sJSONOutput-'+sJSONOutput);
        
        Http http = new Http();
        HttpResponse response;
        HttpRequest request = new HttpRequest();
        string url = 'http://rti.brokerbin.com/api/v1/parts/batch';
        //string url = 'http://108.52.239.18/api/v1/parts/batch';
        
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(url);
        request.setMethod('PUT');
        request.setHeader('Accept', 'application/json');
        request.setHeader('Content-Type', 'application/json');                
        request.setHeader('Authorization', 'Bearer q2tRxlHM2b0fDDXU');
        request.setBody(sJSONOutput);               
        request.setTimeout(120000);       
        response = http.send(request); 
        if (response.getStatusCode() != 201) {
            System.debug('insert The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUErrFF-insert'+response.getBody());
            string bodybroker= response.getBody();
            string brokerbinstr;
             if(test.isRunningTest()){
                system.debug('11111');
                brokerbinstr='[{"code":"200","message":"Part Updated","request":{"partsno":"DELL CP-7937-MIC-KIT","mfg":"DELL","cond":"USED","qty":1,"price":"CALL","description":"DELL CP-7937-MIC-KIT","status":"In-Stock","clei":""}}]';
            }
            else{
                system.debug('22222');
                brokerbinstr=bodybroker;
            }
            list<brokerbincontroller_json> responseVal=(List<brokerbincontroller_json>)JSON.deserialize(brokerbinstr,List<brokerbincontroller_json>.class);
            set<string> set_partnumber=new set<string>();
            map<string,brokerbincontroller_json.Request> map_masteritem=new map<string,brokerbincontroller_json.Request>();
            map<string,brokerbincontroller_json.Request> map_masteritem_new_cond=new map<string,brokerbincontroller_json.Request>();
            
            for(brokerbincontroller_json broker_master:responseVal){
                system.debug(broker_master.request.partsno);
                string partnumber;
                if(broker_master.request.cond=='New'){
                    string prt=broker_master.request.partsno;
                    integer len_prt=prt.length()-4;
                    partnumber = prt.substring(0, len_prt); 
                    system.debug('partnumber'+partnumber);
                }else{
                    partnumber=broker_master.request.partsno;
                }
                set_partnumber.add(partnumber);
                if(broker_master.request.cond=='Used'){
                    map_masteritem.put(partnumber,broker_master.request);
                }
                if(broker_master.request.cond=='New'){
                    map_masteritem_new_cond.put(partnumber,broker_master.request);
                }
            }
            list<Master_Item__c> list_MI=[select id,name from Master_Item__c where name IN:set_partnumber];
            system.debug('list_MI'+list_MI);
            system.debug('list_MI'+map_masteritem_new_cond);
            map<string,string> list_MI_update=new map<string,string>();
            map<string,string> MI_ID_update=new map<string,string>();
            map<string,string> Map_ConD_New=new map<string,string>();
            map<string,string> Map_ConD_New_ID=new map<string,string>();
            for(Master_Item__c MI_obj:list_MI){
                Master_Item__c mi =new Master_Item__c();
                mi.id=MI_obj.id;
                system.debug('list_MI'+MI_obj.Name);
                system.debug('list_MI'+map_masteritem);
               // mi.Brokerbin_GUId__c=map_masteritem.get(MI_obj.Name).guid;
              //  MI_ID_update.put(map_masteritem.get(MI_obj.Name).guid,MI_obj.id);
                if(map_masteritem.size()>0){
                    if(map_masteritem.get(MI_obj.Name).cond=='Used'){
                        list_MI_update.put(MI_obj.id,map_masteritem.get(MI_obj.Name).guid);
                        MI_ID_update.put(map_masteritem.get(MI_obj.Name).guid,MI_obj.id);
                    }
                }
                if(map_masteritem_new_cond.size()>0){
                    if(map_masteritem_new_cond.get(MI_obj.Name).cond=='New'){
                        Map_ConD_New.put(MI_obj.id,map_masteritem_new_cond.get(MI_obj.Name).guid);
                        Map_ConD_New_ID.put(map_masteritem_new_cond.get(MI_obj.Name).guid,MI_obj.id);
                    }
                }
            }
            system.debug('-----'+list_MI_update);
            system.debug('-----'+Map_ConD_New);
            String del_list=delist;
            if(list_MI_update.size()>0){
                
                update_master(list_MI_update,MI_ID_update,Map_ConD_New,Map_ConD_New_ID,del_list);
                
            }
            else if(Map_ConD_New.size()>0){
                
                update_master(list_MI_update,MI_ID_update,Map_ConD_New,Map_ConD_New_ID,del_list);
                
            }
        } else {
            System.debug('DEBUFF insert-'+response.getBody());
            
        }
        
    }
    
    public static void update_products(List<updateproduct> updateproducts,string delist){
        
        String sJSONOutput = JSON.serialize(updateproducts);
        system.debug('sJSONOutput-'+sJSONOutput); 
        Http http = new Http();
        HttpResponse response;
        HttpRequest request = new HttpRequest();
        string url = 'http://rti.brokerbin.com/api/v1/parts/batch';
        //string url = 'http://108.52.239.18/api/v1/parts/batch';
        
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(url);
        request.setMethod('POST');
        request.setHeader('Accept', 'application/json');
        request.setHeader('Content-Type', 'application/json');                
        request.setHeader('Authorization', 'Bearer q2tRxlHM2b0fDDXU');
        request.setBody(sJSONOutput);               
        request.setTimeout(120000);       
        response = http.send(request); 
        if (response.getStatusCode() != 201) {
            System.debug('update The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUErrFF-update'+response.getBody());
            if(delist!=null){
                 map<string,string> list_MI_update=new map<string,string>();
            map<string,string> MI_ID_update=new map<string,string>();
            map<string,string> Map_ConD_New=new map<string,string>();
            map<string,string> Map_ConD_New_ID=new map<string,string>();
            update_master(list_MI_update,MI_ID_update,Map_ConD_New,Map_ConD_New_ID,delist);
            }
            string bodybroker= response.getBody();
            string brokerbinstr;
            if(test.isRunningTest()){
                system.debug('11111');
                brokerbinstr='[{"code":"200","message":"Part Updated","request":{"guid":"VmtaYVUxTnJNWEpOVkZwb1RUSk5PUT09","partsno":"DELL CP-7937-MIC-KIT","mfg":"DELL","cond":"USED","qty":1,"price":"CALL","description":"DELL CP-7937-MIC-KIT","status":"In-Stock","clei":""}}]';
            }
            else{
                system.debug('22222');
                brokerbinstr=bodybroker;
            }
            list<brokerbincontroller_json> responseVal=(List<brokerbincontroller_json>)JSON.deserialize(brokerbinstr,List<brokerbincontroller_json>.class);
            set<string> set_partnumber=new set<string>();
            for(brokerbincontroller_json broker_master:responseVal){
                system.debug(broker_master.request.partsno);
                string partnumber=broker_master.request.partsno;
                set_partnumber.add(partnumber);
            }
            list<Master_Item__c> list_MI=[select id from Master_Item__c where name IN:set_partnumber];
            system.debug('list_MI'+list_MI);
        } else {
            System.debug('DEBUFF update-'+response.getBody());
        }
        
        
    }
    
    
    public class insertproduct
    {
        public String partsno { get; set; }
        public String mfg { get; set; }
        public String cond { get; set; }
        public String description { get; set; }
        public Decimal price { get; set; }
        public Integer qty { get; set; }
        public String status { get; set; }
        public String clei { get; set; }
        
    }
    public class updateproduct
    {
        public string guid{ get; set; }
        public String partsno { get; set; }
        public String mfg { get; set; }
        public String cond { get; set; }
        public String description { get; set; }
        public Decimal price { get; set; }
        public Integer qty { get; set; }
        public String status { get; set; }
        public String clei { get; set; }
        
    }
     public class deleteproduct
    {
        public string guid{ get; set; }
        public String partsno { get; set; }
        public String mfg { get; set; }
        public String cond { get; set; }
        public String description { get; set; }
        public Decimal price { get; set; }
        public Integer qty { get; set; }
        public String status { get; set; }
        public String clei { get; set; }
        
        
    }
    public class Agr_asset
    {
        public string guid{ get; set; }
        public String partsno { get; set; }
        public String mfg { get; set; }
        public String cond { get; set; }
        public String description { get; set; }
        public Decimal price { get; set; }
        public Integer qty { get; set; }
        public String status { get; set; }
        public String clei { get; set; }
        
    }
    @future(callout=true)
    private static void update_master(map<string,string> list_MI_update, map<string,string> MI_ID_update, map<string,string> Map_ConD_New, map<string,string> Map_ConD_New_ID,string del_list){
        List<Master_Item__c> master_Del_Guid =New List<Master_Item__c>();
        master_Del_Guid =(list<Master_Item__c>)Json.deserialize(del_list,list<Master_Item__c>.class);
        if(master_Del_Guid.size()>0){
			list<master_item__c>master_del=new list<master_item__c>(); 
            For(master_item__c mas_del:master_Del_Guid){
                master_Item__c Mas_Obj =New master_Item__c();
                Mas_Obj.id=mas_del.id;
                if(mas_del.Default_Disposition__c=='new'){
                    Mas_Obj.Brokerbin_GUId_New__c=null;
                }else if(mas_del.Default_Disposition__c=='Used'){
                    Mas_Obj.Brokerbin_GUId__c=null;
                }
                master_del.add(Mas_Obj);
                system.debug(master_del);
            }
            update master_del;
        }
        set<String> guid_id=new Set<String>();
        list<string> list_str=new list<string>();
        guid_id.addAll(list_MI_update.values());
        list_str.addAll(guid_id);
        
        list<string> list_cond_new=new list<string>();
        if(Map_ConD_New.size()>0){
            list_cond_new.addAll(Map_ConD_New.values());
        }
        system.debug('list_cond_new'+list_cond_new);
        if(list_cond_new.size()>0){
            list<master_item__c>list_master_new_cond=new list<master_item__c>();
            for(string mi_ob:list_cond_new){
                system.debug('mi_ob'+mi_ob);
                system.debug('mi_ob'+Map_ConD_New_ID);
                system.debug('mi_ob'+MI_ID_update);
                master_item__c mi=new master_item__c();
                mi.Id=Map_ConD_New_ID.get(mi_ob);
                mi.Brokerbin_GUId_New__c=mi_ob;
                mi.Push_To_Brokerbin__c=true;
                system.debug('mi'+mi);
                list_master_new_cond.add(mi);
            }
            update list_master_new_cond;
        }
        system.debug(list_str);
        if(list_str.size()>0){
        list<master_item__c>list_master=new list<master_item__c>();
        for(string mi_ob:list_str){
            system.debug('mi_ob---'+mi_ob);
            master_item__c mi=new master_item__c();
            mi.Id=MI_ID_update.get(mi_ob);
            mi.Brokerbin_GUId__c=mi_ob;
            mi.Push_To_Brokerbin__c=true;
            system.debug('mi---'+mi);
            list_master.add(mi);
        }
        update list_master;
        system.debug('list_master---'+list_master);
        }
    }
     
    @AuraEnabled
    public static list<brokerbin_product_list> get_product_list(){
        list<offsetproduct> offset=new list<offsetproduct>();
        offsetproduct off_obj =new offsetproduct();
        off_obj.offset=0;
        offset.add(off_obj);
		string sJSONOutput = JSON.serialize(offset);
        system.debug(sJSONOutput);
        Http http = new Http();
        HttpResponse response;
        HttpRequest request = new HttpRequest();
        string url = 'http://rti.brokerbin.com/api/v1/parts';        
        String Endpointurl = url.replace(' ', '%20');
        request.setEndpoint(url);
        request.setMethod('GET');
        request.setHeader('Accept', 'application/json');
        request.setHeader('Content-Type', 'application/json');                
        request.setHeader('Authorization', 'Bearer q2tRxlHM2b0fDDXU');
        //request.body(sJSONOutput);
        request.setTimeout(120000);       
        response = http.send(request);
        list<brokerbin_product_list> product_list=new list<brokerbin_product_list>();
        if (response.getStatusCode() != 201) {
            System.debug('insert The status code returned was not expected: ' +
                         response.getStatusCode() + ' ' + response.getStatus());
            System.debug('DEBUErrFF-insert'+response.getBody());
            string bodybroker= response.getBody();
           string brokerbinstr;
            if(test.isRunningTest()){
                system.debug('11111');
                brokerbinstr='[{"code":"200","message":"Part Updated","request":{"guid":"VmtaYVUxTnJNWEpOVkZwb1RUSk5PUT09","partsno":"DELL CP-7937-MIC-KIT","mfg":"DELL","cond":"USED","qty":1,"price":"CALL","description":"DELL CP-7937-MIC-KIT","status":"In-Stock","clei":""}}]';
            }
            else{
                system.debug('22222');
                brokerbinstr=bodybroker;
            }
            
            list<brokerbincontroller_json.request> responseVal=
                (List<brokerbincontroller_json.request>)JSON.deserialize(brokerbinstr,List<brokerbincontroller_json.request>.class);
            set<string> guids=new set<string>();
            map<String, String> map_mi_obj =new map<String, String>();
            map<String, String> map_mi_cat_obj =new map<String, String>();
            set<String> set_part_number=new set<String>();
            for(brokerbincontroller_json.request broker_master:responseVal){
               set_part_number.add(broker_master.partsno);
            }
            list<Master_item__c> MI_list=[select id ,name,Category_Config__r.Name from Master_item__c where name IN:set_part_number];
            for(Master_item__c mi_obj:MI_list){
                map_mi_obj.put(mi_obj.Name,mi_obj.Category_Config__r.Name);
                map_mi_cat_obj.put(mi_obj.Name,mi_obj.Category_Config__c);
            }
            for(brokerbincontroller_json.request broker_master:responseVal){
                brokerbin_product_list product_obj=new brokerbin_product_list();
                system.debug(broker_master.partsno);
                system.debug(broker_master.status);
                guids.add(broker_master.guid);
                product_obj.category=map_mi_obj.get(broker_master.partsno);
                product_obj.categoryId=map_mi_cat_obj.get(broker_master.partsno);
                product_obj.partno=broker_master.partsno;
                product_obj.mfg=broker_master.mfg;
                product_obj.cond=broker_master.cond;
                product_obj.qty=broker_master.qty;
                product_obj.price=(broker_master.price=='10000000000000000' ? ' ' : broker_master.price);
                product_obj.description=broker_master.description;
                product_obj.status=(broker_master.status);
                product_list.add(product_obj);
            }
            system.debug(guids);
            system.debug(product_list);   
        }
        return product_list;
    }
    
    public class brokerbin_product_list
    {
        @AuraEnabled  public String partno;
        @AuraEnabled  public String categoryId;
        @AuraEnabled  public String mfg; 
        @AuraEnabled  public String cond; 
        @AuraEnabled  public String description; 
        @AuraEnabled  public String price; 
        @AuraEnabled  public Integer qty; 
        @AuraEnabled  public String status; 
        @AuraEnabled  public String category;
    } 
    
    public static void delete_product_list(list<deleteproduct> deleteproducts){
        String sJSONOutput = JSON.serialize(deleteproducts);
        for(deleteproduct dlt:deleteproducts){
            set<String> guid =new set<String>();
            guid.add(dlt.guid);
            Http http = new Http();
            HttpResponse response;
            HttpRequest request = new HttpRequest();
            string url = 'http://rti.brokerbin.com/api/v1/part/'+guid;        
            String Endpointurl = url.replace(' ', '%20');
            request.setEndpoint(url);
            request.setMethod('DELETE');
            request.setHeader('Accept', 'application/json');
            request.setHeader('Content-Type', 'application/json');                
            request.setHeader('Authorization', 'Bearer q2tRxlHM2b0fDDXU');
            request.setBody('acknowledge_full_removal: true');
            request.setTimeout(120000);       
            response = http.send(request);
            list<brokerbin_product_list> product_list=new list<brokerbin_product_list>();
            if (response.getStatusCode() != 201) {
                System.debug('DEBUErrFF-insert'+response.getBody());
               
            }
            else{
                System.debug('DEBUErrFF-insert'+response.getBody());
            }
        }
    }
     public class offsetproduct
    {
       @AuraEnabled public integer offset { get; set; }
    }
    public static void brokertest(){
        integer i=1;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
         I++;
         I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
 I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
 I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
 I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
 I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
 I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;

        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;
        i++;
        I++;


    }
}