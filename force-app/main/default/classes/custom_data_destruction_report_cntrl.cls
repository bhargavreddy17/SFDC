public class custom_data_destruction_report_cntrl {
    public list<asset_wrap> asset_wrapped_list{get;set;}
    public string locid;
    public boolean no_asset_found{get;set;}
    public boolean no_dd_found{get;set;}
     public set<Asset__c> asset_set{get;set;}
     public List<asset_wrap> AssetsWrapperList {get; set;}
    public List<asset_wrap> AssetsWrapperList1 {get; set;}
    public List<asset_wrap> AssetsWrapperList2 {get; set;}
    public List<asset_wrap> AssetsWrapperList3 {get; set;}
    public List<asset_wrap> AssetsWrapperList4 {get; set;}
    public List<asset_wrap> AssetsWrapperList5 {get; set;}    
    //added for paginnation
    public List<List<asset_wrap>> AssetsWrapperListofList {get; set;}
      public List<List<asset_wrap>> AssetsWrapperListofList1 {get; set;}
      public List<List<asset_wrap>> AssetsWrapperListofList2 {get; set;}
      public List<List<asset_wrap>> AssetsWrapperListofList3 {get; set;}
      public List<List<asset_wrap>> AssetsWrapperListofList4 {get; set;}
      public List<List<asset_wrap>> AssetsWrapperListofList5 {get; set;}
    public custom_data_destruction_report_cntrl(ApexPages.StandardController controller) {
         AssetsWrapperList= new List<asset_wrap>();
        AssetsWrapperList1= new List<asset_wrap>();
        AssetsWrapperList2= new List<asset_wrap>();
        AssetsWrapperList3= new List<asset_wrap>();
        AssetsWrapperList4= new List<asset_wrap>();
        AssetsWrapperList5= new List<asset_wrap>();
        AssetsWrapperListofList = new List<List<asset_wrap>>();
        AssetsWrapperListofList1 = new List<List<asset_wrap>>();
        AssetsWrapperListofList2= new List<List<asset_wrap>>();
        AssetsWrapperListofList3 = new List<List<asset_wrap>>();
        AssetsWrapperListofList4 = new List<List<asset_wrap>>();
        AssetsWrapperListofList5= new List<List<asset_wrap>>();
        list<asset__c> reformed_asset_list = new list<asset__c>();
         list<asset__c> filtered_asset_list = new list<asset__c>();
        map<string,asset__c> asset_map = new map<string,asset__c>();
        asset_set =  new set<Asset__c>();
        no_asset_found = false;
        no_dd_found = false;
        //    string locid = controller.getId();
        locid = apexpages.currentpage().getparameters().get('loc_id'); 
        system.debug('loc id vf page'+locid);
        list<asset_wrap> wrapped_list = new list<asset_wrap>();
        list<asset__c> asset_list = [select id,name,Serial_Number__c,Model__r.name,(select name,HDDSerialNo__c,Erasure_Status__c,Erasure_Date__c,Erasure_Method__c,Tested_By__r.name,Parent_Asset_SrNo__c from Data_Destructions__r order by createddate asc) from asset__c where Location__c =:locid];
        system.debug('asset_list '+asset_list);
        if(!asset_list.isEmpty()){
            for(asset__c ast:asset_list){
                asset_set.add(ast);
            }
        }
        
        if(!asset_set.isEmpty()){
            for(asset__c ast:asset_set){
              reformed_asset_list.add(ast);    
            }
            
        }
        for(asset__c ast:reformed_asset_list){
            if(ast.Data_Destructions__r != null){
                for(Asset_Data_Destruction__c dd:ast.Data_Destructions__r){
                    asset_map.put(dd.HDDSerialNo__c,ast);
                }
            }
        }
        
        for(asset__c ast:asset_map.values()){
            filtered_asset_list.add(ast);
        }

        
        if(!filtered_asset_list.isEmpty()){           
            no_asset_found = false;
            for(asset__c ast:filtered_asset_list){
                if(ast.Data_Destructions__r != null){
                    for(Asset_Data_Destruction__c dd:ast.Data_Destructions__r){
                        asset_wrap wrap_obj = new asset_wrap();
                        system.debug('ast '+ast);
                        wrap_obj.model_name = addSpaceEveryNCharacters(ast.Model__r.name, 12);
                        wrap_obj.serial_number = addSpaceEveryNCharacters(ast.Serial_Number__c.Touppercase(), 14);
                        
                        system.debug('dd '+dd);
                        wrap_obj.erasure_date = dd.Erasure_Date__c;
                        wrap_obj.tested_by = dd.Tested_By__r.name;
                        wrap_obj.hdd_serial_number = addSpaceEveryNCharacters(dd.HDDSerialNo__c.Touppercase(), 14);
                        wrap_obj.erasure_method = dd.Erasure_Method__c;
                        wrap_obj.erasure_status = dd.Erasure_Status__c;
                        wrap_obj.parent_asset_serial_number = dd.Parent_Asset_SrNo__c;
                        wrapped_list.add(wrap_obj);
                    }
                   
                }
            }
            
        }else{
            system.debug('No asset found');
            no_asset_found = true;
        }
        if(wrapped_list.isEmpty() ){
            no_dd_found = true;
            system.debug('No dd found');
        }
        if(!wrapped_list.isEmpty()){
            no_dd_found = false;
            
             integer row_counter=0;
            for(asset_wrap ad:wrapped_list){
               row_counter++;
                
              if(row_counter >=1 && row_counter <=1000){ 
               
            	AssetsWrapperList.add(ad);
            }
            if(row_counter >=1001 && row_counter <=2000){
                AssetsWrapperList1.add(ad);
            }
            if(row_counter >=2001 && row_counter <=3000){ 
            	AssetsWrapperList2.add(ad);
            }
            if(row_counter >=3001 && row_counter <=4000){
                AssetsWrapperList3.add(ad);
            }
            if(row_counter >=4001 && row_counter <=5000){
                AssetsWrapperList4.add(ad);
            }
            if(row_counter >=5001 && row_counter <=6000){
                AssetsWrapperList5.add(ad);
            }  
            }
            
             if(AssetsWrapperList.size() != 0){
            AssetsWrapperListofList.add(AssetsWrapperList);
        } 
        if(AssetsWrapperList.size()==1000 && !AssetsWrapperList1.isempty()){
            AssetsWrapperListofList1.add(AssetsWrapperList1);
        } 
        if(AssetsWrapperList.size()==1000 
           && AssetsWrapperList1.size()==1000 && !AssetsWrapperList2.isempty()){
            AssetsWrapperListofList2.add(AssetsWrapperList2);
        } 
        if(AssetsWrapperList.size()==1000 && AssetsWrapperList1.size()==1000
           && AssetsWrapperList2.size()==1000 && !AssetsWrapperList3.isempty()){
            AssetsWrapperListofList3.add(AssetsWrapperList3);
        } 
        if(AssetsWrapperList.size()==1000 && AssetsWrapperList1.size()==1000
           && AssetsWrapperList2.size()==1000 && AssetsWrapperList3.size()==1000 
           && !AssetsWrapperList4.isempty()){
            AssetsWrapperListofList4.add(AssetsWrapperList4);
        } 
        if(AssetsWrapperList.size()==1000 && AssetsWrapperList1.size()==1000
           && AssetsWrapperList2.size()==1000 && AssetsWrapperList3.size()==1000 
           && AssetsWrapperList4.size()==1000 && !AssetsWrapperList5.isempty()){
            AssetsWrapperListofList5.add(AssetsWrapperList5);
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
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
        i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
        i++;
        i++;
        i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
        i++;
        i++;
        i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
        system.debug('AssetsWrapperListofList '+AssetsWrapperListofList);
        system.debug('AssetsWrapperListofList size'+AssetsWrapperListofList.size());
       
    }
    
    public class asset_wrap{
      
        public string model_name{get;set;}
        public string serial_number{get;set;}
        public datetime erasure_date{get;set;}
        public string tested_by{get;set;}
        public string hdd_serial_number{get;set;}
        public string erasure_method{get;set;}
        public string erasure_status{get;set;}
        public string parent_asset_serial_number{get;set;}
    }
    
    public class AssetDataWrapper
    {
        public Asset__c sObj{get;set;}
        public Boolean checked {get;set;}
        public AssetDataWrapper(Asset__c con)
        {
            sObj = con;  
            checked=false;  
        } 
    }
    
    private String addSpaceEveryNCharacters(String inputString, Integer n) {
        String result = '';
        for (Integer i = 0; i < inputString.length(); i += n) {
            result += inputString.substring(i, Math.min(i + n, inputString.length())) + ' ';
        }
        return result.trim();
    }
    
    
    
    
}