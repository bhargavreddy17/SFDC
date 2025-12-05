public class print_asset_bar_code_cntrl {
    
    public asset__c astobj{get;set;}
    public  Asset_detail_wrapper wrap_obj{get;set;}
    public print_asset_bar_code_cntrl(ApexPages.StandardController controller) {
        astobj = new asset__c();
        wrap_obj = new Asset_detail_wrapper();
        list<Asset_detail_wrapper> wrapper_list = new list<Asset_detail_wrapper>();
        Id assetId = controller.getId();
        astobj = [select id,name,serial_number__c,Asset_Tags__c,Memory_Type__c,CPU_Model__r.name
                  ,Manufacturers__r.name,Model__r.name,Installed_Memory_GB__c
                  ,Installed_Storage_Capacity_GB__c
                  , (select Erasure_Date__c,Erasure_Method__c,Tested_By__r.name from Data_Destructions__r) 
                  from asset__c where id=:assetId];
  
      
        wrap_obj.asset_name =   astobj.name== Null? '':astobj.name;
        wrap_obj.asset_id = astobj.id == Null? '':astobj.id; 
        wrap_obj.serial_number = astobj.serial_number__c == Null? '':astobj.serial_number__c;
        wrap_obj.memory_type = astobj.Memory_Type__c == Null? '':astobj.Memory_Type__c;
        wrap_obj.asset_model = astobj.Model__r.name== Null? '':astobj.Model__r.name; 
        wrap_obj.asset_manufacturer = astobj.Manufacturers__r.name== Null? '':astobj.Manufacturers__r.name;
        if(!astobj.Data_Destructions__r.isEmpty()){
           wrap_obj.erasure_date = astobj.Data_Destructions__r[0] == Null? '':string.valueofgmt(astobj.Data_Destructions__r[0].Erasure_Date__c);   
           wrap_obj.tested_by = astobj.Data_Destructions__r[0].Tested_By__r.name== Null? '':astobj.Data_Destructions__r[0].Tested_By__r.name;
           wrap_obj.erasure_method = astobj.Data_Destructions__r[0].Erasure_Method__c== Null? '':astobj.Data_Destructions__r[0].Erasure_Method__c; 
        }       
        wrap_obj.Memory = astobj.Installed_Memory_GB__c == Null? 0:astobj.Installed_Memory_GB__c; 
        wrap_obj.storage = astobj.Installed_Storage_Capacity_GB__c == Null? 0:astobj.Installed_Storage_Capacity_GB__c; 
        wrap_obj.CPU_model = astobj.CPU_Model__r.name == Null? '':astobj.CPU_Model__r.name; 
          wrap_obj.asset_tag = astobj.Asset_Tags__c == Null? '':astobj.Asset_Tags__c; 
  
        
    }
    
    public class Asset_detail_wrapper
    {
        public string asset_name {get;set;}
        public string asset_id {get;set;}
         public string asset_model {get;set;}
         public string asset_manufacturer {get;set;}
        public string erasure_date {get;set;}
        public string erasure_method {get;set;}
         public string tested_by {get;set;}
        public string serial_number {get;set;}
        public string asset_tag {get;set;}
         public string memory_type {get;set;}
          public decimal Memory {get;set;}
          public decimal storage {get;set;}
          public string CPU_model {get;set;}
    }



}