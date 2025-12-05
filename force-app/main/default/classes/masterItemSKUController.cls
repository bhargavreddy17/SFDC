public class masterItemSKUController {
    
    public static void beforeinsertMethod(){
        
    }
    
    public static void afterinsertMethod(){
        
    }
    
    public static void beforeUpdateMethod(){
        
    }
    
    public static void afterUpdateMethod(list<Master_Item_SKU__c> masteritemSKUList,Map<Id,Master_Item_SKU__c> masteritemSKUOldMap){
        prepareMagentoJson(masteritemSKUList,masteritemSKUOldMap);
        system.debug('XXXXX');
    }
    
    
    
    public static void prepareMagentoJson(list<Master_Item_SKU__c> masteritemSKUList,Map<Id,Master_Item_SKU__c> masteritemSKUOldMap){
        list<Master_Item_SKU__c> allMasterItemListToSend= new list<Master_Item_SKU__c>();
        system.debug('XXX11');
        for(Master_Item_SKU__c mis: masteritemSKUList ){
            if(mis.isSyncToMagento__c==true && mis.isSyncToMagento__c!= masteritemSKUOldMap.get(mis.Id).isSyncToMagento__c){
                allMasterItemListToSend.add(mis);
            }
        }
        
        if(allMasterItemListToSend.size()> 0){
            Master_Item_SKU__c currentSku= allMasterItemListToSend[0];
            
            List<Category_links> cLinks = new List<Category_links>();
            Category_links cLink = new Category_links();
            cLink.category_id = allMasterItemListToSend[0].CategoryId__c;
            cLink.position   = 1;
            cLinks.add(cLink);
            
            Stock_item  stockItem = new Stock_item();
            stockItem.qty = allMasterItemListToSend[0].NoofResaleAssets__c.toPlainString();
            stockItem.is_in_stock = true;

            Extension_attributes extAttr = new Extension_attributes();
            extAttr.Category_links = cLinks;
            extAttr.Stock_item = stockItem;
            
            map<String, String> mapOfField= magentoIntegrationMdt(); 
            List<Custom_attributes> cstattrs = new List<Custom_attributes>();
            for(String ss: mapOfField.keyset() ){
                Custom_attributes cstattr = new Custom_attributes();
                if(String.valueof(currentSku.get(ss)) != 'null' || String.valueof(currentSku.get(ss)) != null){
                    cstattr.attribute_code = mapOfField.get(ss);
                    cstattr.value = String.valueof(currentSku.get(ss)); 
                     cstattrs.add(cstattr); 
                }
        
               
            }
            system.debug('XX2222');

            List<product> prdObj1 = new List<product>();
            product prdObj = new product();
            prdObj.sku = allMasterItemListToSend[0].SKU__c;
            prdObj.name = allMasterItemListToSend[0].SKU__c;
            prdObj.attribute_set_id = 4;
            prdObj.type_id='simple';
            prdObj.weight= string.valueOf(allMasterItemListToSend[0].Weight__c);
            prdObj.price = 200;
            prdObj.status = 1;
            prdObj.visibility = 4;
            prdObj.extension_attributes = extAttr;
            prdObj.custom_attributes = cstattrs; 
            RootObject objJSONRoot = new RootObject();
            
            prdObj1.add(prdObj);
            objJSONRoot.product = prdObj1;           
            
            String sJSONOutput = JSON.serialize(objJSONRoot);
            system.debug('sJSONOutput' + sJSONOutput);
            system.debug('cstattrs ' + cstattrs);
            magentoIntegration(sJSONOutput);
        }
        
    }    
    
    //To query all fields to send to different system
    private static map<string,string> magentoIntegrationMdt(){
        map<String,String> fieldValMap= new map<String,String>();
        list<Integration_Fields__mdt> allFieldval= [Select Label,DeveloperName,Object_Name__c,FieldValue__c  from Integration_Fields__mdt
                where Object_Name__c= : 'Master_Item_SKU__c' and Label= : 'MagentoIntegration'];
        
        for(Integration_Fields__mdt intga : allFieldval){
            fieldValMap.put(intga.FieldValue__c,intga.DeveloperName);
        }
        
        return fieldValMap;
       
    }
    
    
    
    @future(Callout=true)
    public static void magentoIntegration(String  jsonformagento){
        
        system.debug('sJSONOutput-' + jsonformagento);
        Http h = new Http();
        HttpResponse res;
        HttpRequest req = new HttpRequest();
        string payLoad = '';
        //req.setEndpoint('https://demo.availrecovery.com/rest/default/V1/products');

        req.setEndpoint('https://store.availrecovery.com/multiproductapi.php');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        //req.setHeader('Authorization', 'Bearer b5bkq4bwgv5ytxusn5iz0nw9avscgl6t');
        req.setHeader('Authorization', 'Bearer oghwb1ngxl52tpz57qev7dkjq2j8uphm');
        
        req.setBody(jsonformagento);               
        req.setTimeout(120000);                 
        res = h.send(req);    
        system.debug('++++++++++Body+++++++'+res.getbody());            

    }
    
    
    
    
    
    public class product
    {
        public String sku { get; set; }
        public String name { get; set; }
        public Integer attribute_set_id { get; set; }
        public Integer price { get; set; }
        public Integer status { get; set; }
        public Integer visibility { get; set; }
        public String type_id { get; set; }
        public String weight { get; set; }
        public Extension_attributes extension_attributes { get; set; }
        public List<Custom_attributes> custom_attributes { get; set; }
    }
    
    public class Extension_attributes {
        public List<Category_links> category_links { get; set; }
        public Stock_item stock_item { get; set; }
    }
    
    public class Custom_attributes {
        public String attribute_code { get; set; }
        public String value { get; set; }
    }
    
    public class Stock_item {
        public String qty { get; set; }
        public Boolean is_in_stock { get; set; }
    }
    
    public class Category_links {
        public Integer position { get; set; }
        public String category_id { get; set; }
    }
    
    public class RootObject{
        Public List<product> product { get; set; }
    }
    
 
    Public static void GenerateSKUAsset(list<Master_Item_SKU__c> masteritemSKUList){
        system.debug('I M IN - GenerateSKUAsset');
        
        String AssetSKU;
        
        
        for(Master_Item_SKU__c Asset : masteritemSKUList){
            Master_Item_SKU__c Assett = Asset;
            
            AssetSKU = Assett.Part_Number_Name__c +'_'+Assett.Manufacturers__c ;
            system.debug(AssetSKU);
            //AssetSKU = Assett.Part_Number_Name__c;

            if(!String.isBlank(Assett.Hard_Drive_Speed_RPM__c )){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Speed_RPM__c;
            }
            if(!String.isBlank(Assett.Hard_Drive_Type__c)){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Type__c;
            }

            if(!String.isBlank(Assett.Hard_Drive_Size__c)){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Size__c;    
            }
            if(!String.isBlank(Assett.Hard_Drive_Capacity_GB__c )){
                AssetSKU = AssetSKU+'/'+Assett.Hard_Drive_Capacity_GB__c+' GB';
            }
            if(!String.isBlank(Assett.Memory_Capacity_GB__c  )){
                AssetSKU = AssetSKU+'/'+Assett.Memory_Capacity_GB__c ;
            }

            if(!String.isBlank(Assett.Screen_Size_Inches__c)){ AssetSKU = AssetSKU+'/'+Assett.Screen_Size_Inches__c;    }
            
            if(Assett.Installed_Memory_GB__c != Null && Assett.Installed_Memory_GB__c > 0 ){                
                AssetSKU = AssetSKU+'/'+Assett.Installed_Memory_GB__c;             
            }
            if(!String.isBlank(Assett.Installed_CPU_Model__c)){  AssetSKU = AssetSKU+'/'+Assett.Installed_CPU_Model__c ;   }
            
            if(Assett.Installed_Storage_Capacity_GB__c != Null && Assett.Installed_Storage_Capacity_GB__c > 0 ){
                AssetSKU = AssetSKU+'/'+Assett.Installed_Storage_Capacity_GB__c+' GB';
            }
            //Service_Applied__c  Check s
            if(Assett.Service_Applied__c != false){ AssetSKU = AssetSKU+'/ServiceApplied'; }
            //Caddy__c  checkboxxx
            if(Assett.Caddy__c != false){ AssetSKU = AssetSKU+'/Caddy'; }
            //Handset__c  cehckboxxx
            if(Assett.Handset__c != false){
                AssetSKU = AssetSKU+'/Handset';
            }
            //Stand__c  Checkboxx
            if(Assett.Stand__c != false){
                AssetSKU = AssetSKU+'/WithStand'; 
            }
            //Stand__c  Checkboxx
            
            if(Assett.SODIMM__c != false){
                AssetSKU = AssetSKU+'/SODIMM';
            }
            
            if(!String.isBlank(Assett.Service_Assigned__c )){
                AssetSKU = AssetSKU+'/'+Assett.Service_Assigned__c ;
            }
            //Licenses__c Texttt
            if(!String.isBlank(Assett.Licenses__c)){
                AssetSKU = AssetSKU+'/'+Assett.Licenses__c;
            }
            Assett.SKU__c = AssetSKU; 
            Assett.Name = AssetSKU; 
        }
    }

    
    

}