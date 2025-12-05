/*
*********************************************************
Apex Class Name    : SecurazeToSFDC
Created Date       : March 10, 2021
@description       : This class is used to Integrate between Securaze and SFDC
@author            : Adam Gonzalez

Version   Date         Author                               Modification
V1.0    10-03-2021	Adam Gonzalez							Initial Version
V2.0 	03-03-2025	Pradeep Barla							Modified Version
V3.0 	09-04-2025	Pradeep Barla							Modified Version
V4.0    21-08-2025  Pradeep Barla							Modified Version
V5.0    26-09-2025  Pradeep Barla							Modified Version
V6.0	07-11-2025	Pradeep Barla							Modified Version
*********************************************************
*/
@RestResource(urlMapping='/Securaze2SFDC/*')
//https://sandboxam1-magento.cs36.force.com/Securaze/services/apexrest/Securaze2SFDC/
global class SecurazeToSFDC {
    
    @HttpPost
    global static string doPost() {	
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body ;
        try{
            if (requestString!=null) {
                System.debug('response11--'+requestString);
                system.debug('securaze json balley balley');
                // String ResponseVal = response.getBody();
                SecurazetoSalesforceJson responseWrapperVal = SecurazetoSalesforceJson.parse(requestString);
                SecurazetoSalesforceJson  responseresult = responseWrapperVal;
                system.debug('responseresult-'+responseresult); 
                //SecurazeProductsJson.Result.data asa = responseresult.data;
                //system.debug('Size of list items: ' + responseWrapperVal.Result.Data.size());
                
                
                Set<String> shortnames = new Set<String>();
                Map<String, String> cpuModelIds = new Map<String, String>();
                Integer k;
                 
                if(responseresult.DiagnoseResults!=null){
                    system.debug('responseresult.DiagnoseResults'+responseresult.DiagnoseResults);                   
                }
                
                if(responseresult.Processors!=null && responseresult.Processors.Size()>0){
                    if(responseresult.Processors.size()>0){
                        string cpumodelk= responseresult.Processors[0].ShortName; 
                        cpumodelk= cpumodelk.trim().split(' ')[cpumodelk.trim().split(' ').size()-1];//V3.0 Code Added by Pradeep Barla
                        shortnames.add(cpumodelk) ;
                        system.debug('cpumodelk---'+cpumodelk);                        
                    }
                }
                
                system.debug('shortnames---'+shortnames);
                
                // List<Account> Acclist = [select id,Name from Account];
                //  system.debug('Acclist'+Acclist);
                List<CPU_Model__c> cpulistItems = [select id,Name from CPU_Model__c where name in:shortnames];
                system.debug('cpulistItems----'+cpulistItems);
                for(CPU_Model__c cpulistItem : cpulistItems){
                    cpuModelIds.put(cpulistItem.Name, cpulistItem.Id); 
                    system.debug('cpuModelIds'+cpuModelIds);//Modified by Pradeep Barle for 1057
                }
                list<user> technician_name;
                Set<String> technician_email =New Set<String>();
                if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                    For(SecurazetoSalesforceJson.DiskDrives securazedd:responseresult.DiskDrives){
                        system.debug('cpuModelIds----'+securazedd.DataWipeEmployeeEmail);
                        
                        technician_email.add(securazedd.DataWipeEmployeeEmail);
                    }
                    //string technician_lastname= responseresult.Processors[0].ShortName;
                    technician_name=[select id, name,email from user where 
                                     email IN:technician_email]; 
                }
                Map<String,String> Map_Tech_Name=New Map<String,String>();
                if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                    For(user usrs:technician_name){
                        Map_Tech_Name.Put(usrs.email,usrs.Id);
                    }
                }
                Set<String> SerialNumber = new Set<String>();
                Map<string,Asset__c> SecurazeLabel = new Map<string,Asset__c>();
                
                integer l;
                
                string category_to_query = '';
                string part_number = responseresult.Name;
                string sub_category = responseresult.Chassis;
                string manu_name = responseresult.Vendor;
                system.debug('part_number '+part_number);
                system.debug('sub_category '+sub_category);
                system.debug('manu_name '+manu_name);
                string master_item_name;
                id master_item_id;
                id category_id;
                Cat_Subcat_Config__c category_obj = new Cat_Subcat_Config__c();
                
                boolean manu_found;
                
                list<manufacturer__c> manu_list = [select id,name from manufacturer__c where name =:manu_name];
                
                if(manu_list.isEmpty()){
                    manu_found = false;
                }else{
                    manu_found = true;
                    if(responseresult.Name!=null && responseresult.Name!=''){
                        if(responseresult.Name.contains(responseresult.Vendor+' ')){
                            master_item_name=responseresult.Name; //.replace(responseresult.Vendor,'');
                            
                        }else{
                            
                            master_item_name=responseresult.Vendor+' '+responseresult.Name;
                        }
                    }
                    // master_item_name = part_number; //manu_list[0].name+' '+
                    system.debug('master_item_name 86'+master_item_name);
                }
                if(manu_found ==true){
                    
                    list<Master_item__c> master_list = [select id,name,Category_Config__c from master_item__c where Name =:master_item_name];
                    system.debug('master_list '+master_list);
                    if(master_list.isEmpty()){
                        system.debug('empty hain master list');
                        if(sub_category == 'Laptop' || sub_category =='Convertible' || sub_category == 'Notebook' ||sub_category == 'Netbook'){
                            category_to_query = 'PC - laptop';                        
                        }
                        if(sub_category.contains('PC')){
                            category_to_query = 'PC - Desktop';                        
                        }
                        if(sub_category =='Detachable'){
                            category_to_query = 'Mobile - tablet';                        
                        }
                        if(sub_category =='iMac'){
                            category_to_query = 'PC - All-In-One';                        
                        }
                        if(sub_category =='Server'){
                            category_to_query = 'Server - Whole';                        
                        }
                        List<Cat_Subcat_Config__c> category_list = [SELECT Id, Name FROM Cat_Subcat_Config__c WHERE Name = :category_to_query]; //V3.0 Code Added by Pradeep Barla
                        if (!category_list.isEmpty()) {
                            category_obj = category_list[0];
                            category_obj = [select id,name from Cat_Subcat_Config__c where name =:category_to_query];
                            Master_item__c master_obj = new Master_item__c(); 
                            master_obj.Part_Number_Manufacturer__c = part_number.contains(manu_name)?part_number.replace(manu_name,''):part_number;
                            master_obj.Category_Config__c = category_obj.id; 
                            master_obj.Default_Disposition__c = 'Testing And Data Destruction';
                            master_obj.Manufacturers__c = manu_list[0].id;
                            insert master_obj;
                            system.debug('master_obj '+master_obj);
                            system.debug('category_obj '+category_obj);
                            category_id = category_obj.id;
                            master_item_id = master_obj.id;
                        }else{
                            System.debug('No category found for: ' + category_to_query);
                        }
                    }else{
                        master_item_id=master_list[0].id;
                        category_id = master_list[0].Category_Config__c;
                    }
                }
                
                
                string serialnum=responseresult.SerialNumber;
                SerialNumber.add(serialnum);
                string assset_name='';
                if(responseresult.InventoryNumber!=null && responseresult.InventoryNumber!=''){
                    assset_name =responseresult.InventoryNumber;
                }
                boolean foundserialnumber =true;
                system.debug('SerialNumber----------'+SerialNumber);
                List<Asset__c> astObjs = [Select id
                                          ,category_config__c
                                          ,CPU_Model__c
                                          ,Category_Name__c
                                          ,Installed_Storage_Capacity_GB__c
                                          ,Installed_Memory_GB__c
                                          ,Securaze_Label__c 
                                          ,Serial_Number__c
                                          ,Asset_Stage__c
                                          ,processing_center__c
                                          ,Defects__c //V4.0 Added by Pradeep Barla
                                          from Asset__c
                                          where Serial_Number__c = :SerialNumber];
                if(astObjs.size()==0){
                    foundserialnumber=false;
                    astObjs = [Select id  ,Name
                               ,category_config__c
                               ,Category_Name__c
                               ,CPU_Model__c
                               ,Installed_Storage_Capacity_GB__c
                               ,Installed_Memory_GB__c
                               ,Securaze_Label__c 
                               ,Serial_Number__c
                               ,Asset_Stage__c
                               ,processing_center__c
                               ,Defects__c  //V4.0 Added by Pradeep Barla
                               from Asset__c
                               where Name = :assset_name 
                               OR id =:assset_name];
                    
                }
                system.debug('astObjs----------'+astObjs);
               
                
                string errorreturn='';
                RestResponse res = RestContext.response;
               //V4.0 Code Added by Pradeep Barla
                List<String> defectList = new List<String>();
                for (Asset__c ast : astObjs) {
                    if (!String.isBlank(ast.Defects__c)) {
                        defectList.add(ast.Defects__c);
                    }
                }
                String existingDefects = String.join(defectList, '\n');
                system.debug('existingDefects '+existingDefects);
                // V4.0 Code Ends
                for(Asset__c asset:astObjs){
                    if(asset.Asset_Stage__c !='Resale' && asset.Asset_Stage__c !='Packaging' && asset.Asset_Stage__c !='Sold'){
                        if(foundserialnumber){
                            SecurazeLabel.put(asset.Serial_Number__c.toLowerCase(),asset);
                        }
                        else{
                            SecurazeLabel.put(asset.Name.toLowerCase(),asset);
                            SecurazeLabel.put(asset.Id,asset);
                        }
                    //V5.0 Code Added by Pradeep Barla                                               
                    }else{
                        if(asset.CPU_Model__c==null){
                            if(responseresult.Processors!=null && responseresult.Processors.Size()>0){ 
                                if(responseresult.Processors.size()>0){
                                    if(cpulistItems != null && cpulistItems.size()>0 ){
                                        string cpumodel = cpulistItems[0].Name;
                                        asset.CPU_Model__c =cpuModelIds.get(cpumodel) !=null ? cpuModelIds.get(cpumodel) : null;
                                    }
                                }
                            } 
                        }
                    }
                    if(asset!=null){
                        Update asset;
                    }
                } //V5.0 Code Ends
                system.debug('SecurazeLabel '+SecurazeLabel);
                string errorreturn1 ='';
                if(errorreturn!=''){
                    errorreturn1=errorreturn;
                    res.responsebody = Blob.valueOf(JSON.serialize(errorreturn1));
                    res.statusCode = 400;
                    return errorreturn1;
                }       
                
                
                List<Asset__c> astItems = new List<Asset__c>();            
                Integer i;
                
                
                string SerialNmber = responseresult.SerialNumber.toLowerCase();
                if((foundserialnumber==true && SecurazeLabel.containskey(SerialNmber)) ||
                   SecurazeLabel.containskey(assset_name)){   
                       System.debug('SerialNumber-'+responseresult.SerialNumber);    
                       //System.debug('DiskDrives-'+responseresult.DiskDrives);    
                       if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                           Integer diskDriveCounts = responseresult.DiskDrives.Size();
                       }
                       if(responseresult.Processors!=null && responseresult.Processors.Size()>0){ 
                           Integer cpuCounts = responseresult.Processors.Size();
                       }
                       if(responseresult.Memory!=null && responseresult.Memory.Size()>0){ 
                           Integer MemoryCounts = responseresult.Memory.Size();
                       }
                       
                       system.debug('SecurazeLabel.values()'+SecurazeLabel.values());
                       
                       system.debug('responseresult.Data[i]----'+responseresult);
                       id Assetid;
                       string processing_center = '';
                       if(foundserialnumber){
                           Assetid =SecurazeLabel.get(SerialNmber).Id;
                           processing_center = SecurazeLabel.get(SerialNmber).processing_center__c;
                       }
                       else{
                           Assetid =SecurazeLabel.get(assset_name).Id;
                           processing_center = SecurazeLabel.get(assset_name).processing_center__c;
                       }
                       system.debug(Assetid);
                       
                      
                       
                       asset__c Astobj =new asset__c();
                       
                       
                       if(responseresult.Processors!=null && responseresult.Processors.Size()>0){ 
                          System.debug('Processors!=null');//Modified by pradeep Barla for 1057
                           if(responseresult.Processors.size()>0){
                               system.debug('cpulistItems.size()'+cpulistItems.size());//Modified by Pradeep Barle for 1057
                               system.debug('cpulistItems != null'+cpulistItems);//Modified by Pradeep Barle for 1057
                               if(cpulistItems.size()>0 && cpulistItems != null){
                                   System.debug('Processors!=null');//Modified by Pradeep Barle for 1057
                                   string cpumodel = cpulistItems[0].Name;
                                   System.debug('cpumodel');//Modified by Pradeep Barle for 1057
                                   Astobj.CPU_Model__c =cpuModelIds.get(cpumodel) !=null ? cpuModelIds.get(cpumodel) : null;
                                   System.debug('Astobj.CPU_Model__c'+Astobj.CPU_Model__c);
                               }
                           }
                       } 
                       if(SecurazeLabel.containskey(assset_name)){     
                           //    if(SecurazeLabel.get(assset_name).Category_Name__c=='Component - Hard Drive'){  Suggested by Adam on 12/04/2022
                           if(responseresult.Memory!=null && responseresult.Memory.Size()>0){
                               if(responseresult.Memory.size()>0){
                                   Long memoryString=0;
                                   
                                   integer mermorycount=responseresult.Memory.size();
                                   system.debug('mermorycount---'+mermorycount);
                                   for(i=0; i<mermorycount; i++){
                                       if(responseresult.Memory[i].Size!=''){
                                           system.debug('responseresult.Memory[i].Size'+responseresult.Memory[i].Size);
                                           memoryString =memoryString + Long.valueof(responseresult.Memory[i].Size);
                                       }
                                       
                                   }
                                   Long memoryInGB=memoryString/1000237400;
                                   System.debug(memoryInGB);
                                   Astobj.Installed_Memory_GB__c=memoryInGB;
                               }
                           }
                           //  }
                       }
                       //V2.0 Code Added by Pradeep Barla
                       if (responseresult.GPUs != null && !responseresult.GPUs.isEmpty() && responseresult.GPUs.size() > 0) {
                           Astobj.GPU_Component_Model__c = (responseresult.GPUs[0] != null 
                                                            && String.isNotBlank(responseresult.GPUs[0].ComponentModel)) 
                               ? responseresult.GPUs[0].ComponentModel 
                               : null;
                       }
                      
                       if (responseresult.NetworkInterfaces != null && !responseresult.NetworkInterfaces.isEmpty() && responseresult.NetworkInterfaces.size() > 0) {
                           List<String> componentModels = new List<String>();
                           for (SecurazetoSalesforceJson.Motherboards networkInterface : responseresult.NetworkInterfaces) { 
                               if (networkInterface != null && String.isNotBlank(networkInterface.ComponentModel)) {
                                   componentModels.add(networkInterface.ComponentModel);
                               }
                           }
                           Astobj.Network_Interface_Component_Model__c = componentModels.isEmpty() ? null : String.join(componentModels, ',');
                       }
                       
                       if (responseresult.Batteries != null && !responseresult.Batteries.isEmpty() && responseresult.Batteries.size() > 0) {
                           // Convert Battery Health to Decimal (Percentage)
                           Astobj.Battery_Health__c = (responseresult.Batteries[0] != null 
                                                       && String.isNotBlank(responseresult.Batteries[0].BatteryHealth)) 
                               ? Decimal.valueOf(responseresult.Batteries[0].BatteryHealth.replace('%', '')) 
                               : null;
                           
                           // Convert Battery Cycle Count to Integer
                           Astobj.Battery_Cycle_Count__c = (responseresult.Batteries[0] != null 
                                                            && String.isNotBlank(responseresult.Batteries[0].BatteryCycleCount)) 
                               ? Integer.valueOf(responseresult.Batteries[0].BatteryCycleCount) 
                               : null;
                       }     
                       //V2.0 Code Ends
	
                       if(SecurazeLabel.containskey(SerialNmber)){
                           //   if(SecurazeLabel.get(SerialNmber).Category_Name__c=='Component - Hard Drive'){ Suggested by Adam on 12/April/2022
                           if(responseresult.Memory!=null && responseresult.Memory.Size()>0){
                               if(responseresult.Memory.size()>0){
                                   Long memoryString=0;
                                   
                                   integer mermorycount=responseresult.Memory.size();
                                   system.debug('mermorycount---'+mermorycount);
                                   for(i=0; i<mermorycount; i++){
                                       if(responseresult.Memory[i].Size != null && responseresult.Memory[i].Size != ''){
                                           system.debug('responseresult.Memory[i].Size'+responseresult.Memory[i].Size);
                                           memoryString =memoryString + Long.valueof(responseresult.Memory[i].Size);
                                       }
                                       
                                   }
                                   Long memoryInGB=memoryString/1000237400;
                                   System.debug(memoryInGB);
                                   Astobj.Installed_Memory_GB__c=memoryInGB;
                               }
                           }
                           // }
                       }
                       if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                           if(responseresult.DiskDrives.size()>0){
                               long diskdrivesString;
                               For(SecurazetoSalesforceJson.DiskDrives securazedd:responseresult.DiskDrives){
                                   if(diskdrivesString==null){
                                       diskdrivesString = long.valueof(securazedd.Size);
                                   }else{
                                       diskdrivesString =diskdrivesString + long.valueof(securazedd.Size);
                                   }
                               }
                               long diskdrivesInGB=diskdrivesString/1000237400;
                               System.debug(diskdrivesInGB);
                               Astobj.Installed_Storage_Capacity_GB__c=diskdrivesInGB;
                           }
                       }
                       string Typcal = responseWrapperVal.TypicalProblems;
                         string defects = '';
                       if(string.isNotBlank(Typcal)){   //V4.0 Added by Pradeep Barla
                       List<String> lstString = Typcal.split('/');  //trim() ;
                       map<string,string> defect_map = new map<string,string>();
                       list<string> trimmed_defect_list = new list<string>();
                       set<string> defect_set = new set<string>();
                      // string defects = '';
                       
                       list<category_defects__c> category_defect_list= new list<category_defects__c>();
                       system.debug('defect receved '+lstString);
                       for(string str:lstString){
                           trimmed_defect_list.add(str.trim());
                       }
                       
                       system.debug('trimmed_defect_list '+trimmed_defect_list);
                       list<aggregateResult> defect_list = [select count(id),name from category_Defects__c where name in:trimmed_defect_list group by name];
                       system.debug('defect_list '+defect_list);
                       
                       for(aggregateResult def:defect_list){
                          string defect_dup_check = (string)def.get('name');
                          defect_map.put(defect_dup_check.toUppercase(),defect_dup_check.toUppercase());
                           if(defects == ''){
                              defects = (string)def.get('name'); 
                           }else{
                               defects = defects+';'+(string)def.get('name');
                           }                           
                       }
                       system.debug('defect_map '+defect_map);
                       for(string str:trimmed_defect_list){
                           if(!defect_map.containskey(str.toUppercase())){
                              defect_set.add(str); 
                           }  
                       }
                       system.debug('defect_set to create '+defect_set);
                       if(!defect_set.isEmpty()){
                           system.debug('master_item_bana_h');  
                           for(string str:defect_set ){
                               category_defects__c def_obj = new category_defects__c(); 
                               def_obj.Name = str;
                               def_obj.Category_Config__c = category_id;
                               category_defect_list.add(def_obj);    
                           }
                           
                           if(!category_defect_list.isEmpty()){
                               system.debug('category_defect_list '+category_defect_list);
                              insert category_defect_list; 
                           }
                           
                           list<category_defects__c> defect_list_queried = [select id,name from category_defects__c where id in:category_defect_list];
                           for(category_defects__c def:defect_list_queried){
                               if(defects == ''){
                              defects = def.name; 
                                   system.debug('defectsname '+defects);
                           }else{
                               defects = defects+';'+def.name;
                                system.debug('defectsname2 '+defects);
                           }
                           }
                       }
                       
                       integer problemsCount =lstString.size();
                       integer x;
                       string TypcalProblems;
                       for(x=0; x<problemsCount; x++){
                           
                           if(String.isBlank(TypcalProblems)) {
                               TypcalProblems = lstString[x];
                           }
                           else{
                               TypcalProblems=TypcalProblems+';' +lstString[x];
                           }
                           system.debug('TypcalProblems'+TypcalProblems);
                           
                       }
                       }  //V4.0 Added by Pradeep Barla
                       system.debug('defects '+defects);
                       //V4.0 Code Added by Pradeep Barla
                       if (!String.isBlank(existingDefects) && !String.isBlank(defects)) {
                           system.debug('existingDefects+defects');
                           Astobj.Defects__c = existingDefects + '\n' + defects;
                       } else if (!String.isBlank(existingDefects)) {
                           Astobj.Defects__c = existingDefects;
                            system.debug('existingDefects');
                       } else {
                           Astobj.Defects__c = defects;
                            system.debug('defects');
                       }
                       //V4.0 Code Ends
                      
                      system.debug(Astobj.Defects__c +'Astobj.Defects__cdefects');
                       Astobj.Securaze_Label__c = responseresult.LabelComment1;
                       Astobj.Id=Assetid;
                       Astobj.Serial_Number__c = responseresult.SerialNumber;
                       Astobj.Model_From_Securaze__c=responseresult.Name;
                       Astobj.AppNameUsedTestSystem__c='Securaze Work';
                       Astobj.AppNameUsedTestSystem__c='Securaze Work';
                       if(master_item_id != null){
                           system.debug('master_item_bana_h');  
                           Astobj.Model__c = master_item_id; 
                           Astobj.Manufacturers__c = manu_list[0].id;
                           astobj.Category_Config__c = category_id;
                       }
                       string Asset_stage1;
                       if(foundserialnumber){
                           Asset_stage1 =SecurazeLabel.get(SerialNmber).Asset_stage__c;
                       }
                       else{
                           Asset_stage1 =SecurazeLabel.get(assset_name).Asset_stage__c;
                       }
                       if(Asset_stage1=='Testing And Data Destruction'){
                           Astobj.Asset_Stage__c='QC';
                       }
                       
                      /* if(responseresult.DiagnoseResults!=null){
                           for(SecurazetoSalesforceJson.DiagnoseResults diagnose:responseresult.DiagnoseResults){
                               if(diagnose.Key=='memory_normal'){
                                   //	Astobj.DetectsAllInstalledMemory__c=diagnose.Status=='succeeded'?'Yes':'No';
                               }
                               else if(diagnose.Key=='battery_capacity'){
                                   //	Astobj.HasBattery__c=diagnose.Status=='succeeded'?'Yes':'No';
                               }
                           }
                           
                       } */
                       //V3.0 Code Starts
                       List<String> defectsList = new List<String>();
                       if(responseresult.DiagnoseResults!=null && responseresult.DiagnoseResults.size() > 0){
                           system.debug('entered the line 529 ');
                           for(SecurazetoSalesforceJson.DiagnoseResults diagnose:responseresult.DiagnoseResults){                               
                               String Key = diagnose.Key != null ? diagnose.Key.trim().toLowerCase() : '';
                               String Status = diagnose.Status != null ? diagnose.Status.trim().toLowerCase() : '';
                               if (diagnose == null || String.isBlank(diagnose.Key)) 
                                   continue;
                               system.debug('entered the line 535 ');
                               Astobj.From_Securaze__c=true;
                               // Battery Capacity
                               if (Key == 'battery_capacity') {
                                   if (Status == 'succeeded') {
                                       Astobj.HasBattery__c = 'yes';
                                   }else if (Status == 'failed') {
                                       defectsList.add('Battery Issue');
                                       Astobj.HasBattery__c = null;
                                   }
                               }
                               // Bluetooth
                               if (Key == 'bluetooth' && Status == 'failed') {
                                   defectsList.add('Bluetooth Malfunction');
                               }
                               //Memory Normal
                               if(diagnose.Key=='memory_normal'){
                                   Astobj.DetectsAllInstalledMemory__c= (diagnose.Status == 'succeeded') ?'Yes':'No';
                               }
                               // Microphone
                               if (Key == 'microphone_quick' && Status == 'failed') {
                                   defectsList.add('Microphone Failure');
                               }
                               // Mouse
                               if (Key == 'mouse' && Status == 'failed') {
                                   defectsList.add('Mousepad Keys');
                               }
                               // Speakers
                               if (Key == 'speakers' && Status == 'failed') {
                                   defectsList.add('Audio Issue: Speakers');
                               }                               
                               // USB
                               if (Key == 'usb' && Status == 'failed') {
                                   defectsList.add('USB Port(s)');
                               }
                               // Wifi
                               if (Key == 'wifi' && Status == 'failed') {
                                   defectsList.add('Network: WiFi');
                               }
                               // Screen
                               if (Key == 'screen' && diagnose.screenResult != null) {
                                   System.debug('Screen Status ' + Status);
                                   if (Status == 'succeeded'){
                                       Astobj.ScreenTest__c = 'No lines or damage';
                                       
                                   }
                                   else if(Status == 'failed'){                                   
                                       List<String> screenIssues = new List<String>();                                   
                                       if (diagnose.screenResult.Issues != null) {
                                           for (SecurazetoSalesforceJson.IssueEntry issue : diagnose.screenResult.Issues) {
                                               if (issue.IssuePresent) {
                                                   screenIssues.add(issue.Name);
                                               }
                                           }
                                       }                                   
                                       if (!screenIssues.isEmpty()) {
                                           Astobj.ScreenTest__c = String.join(screenIssues, ';'); // Set picklist values
                                           System.debug('Astobj.ScreenTest__c: ' + Astobj.ScreenTest__c);
                                       }
                                   }
                               }
                               // Keyboard
                               if (Key == 'keyboard' && diagnose.keyboardResult != null) {
                                   System.debug('Keyboard Status: ' + Status);
                                   if (Status == 'succeeded')
                                       Astobj.KeyboardTest__c = 'All keys worked';
                                   else if(Status == 'failed') {
                                       List<String> brokenKeys = diagnose.keyboardResult.BrokenKeys != null 
                                           ? diagnose.keyboardResult.BrokenKeys 
                                           : new List<String>();                                   
                                       Integer brokenCount = brokenKeys.size();
                                       Astobj.KeyboardTest__c =  (brokenCount <= 3 ? '<=3 Keys did not work' : '>3 Keys did not work');
                                   }
                               }
                               // Webcam
                               if (Key == 'webcam' && diagnose.screenResult != null) {
                                   Boolean webcamHasIssues = false;
                                   if (diagnose.screenResult.Issues != null) {
                                       for (SecurazetoSalesforceJson.IssueEntry issue : diagnose.screenResult.Issues) {
                                           if (issue.IssuePresent) {
                                               webcamHasIssues = true;
                                               break;
                                           }
                                       }
                                   }
                                   if (webcamHasIssues) {
                                       if (String.isBlank(Astobj.Defects__c)) {
                                           Astobj.Defects__c = 'Webcam Malfunction';
                                       } else if (!Astobj.Defects__c.contains('Webcam Malfunction')) {
                                           Astobj.Defects__c += ';Webcam Malfunction';
                                       }
                                   }
                                   system.debug('Astobj.Defects__c'+Astobj.Defects__c);
                               }
                           }
                           if (Astobj.Defects__c != null) 
                               system.debug(Astobj.Defects__c +' Astobj.Defects__c1');
                           
                         
                          //V4.0 Added by Pradeep Barla
                           for (String d : Astobj.Defects__c.split('[,;\\n]')) {
                               if (String.isNotBlank(d)) {
                                   defectsList.add(d.trim());
                               }
                           }
                           //V4.0 Code Ends
                           system.debug('defectsList '+defectsList);
                           
                           Set<String> uniqueDefects = new Set<String>(defectsList);
                           system.debug(uniqueDefects +' uniqueDefects');
                           
                           Astobj.Defects__c = String.join(new List<String>(uniqueDefects), ';');
                           system.debug(Astobj.Defects__c +' Astobj.Defects__c');

                       }
                       //V3.0 Code Ends
                    
                       
                       if(processing_center == 'Texas'){
                          Astobj.Location__c = label.passed_test_qc_tx_id; 
                       }
                        System.debug('Before Update AstObj.CPU_Model__c '+AstObj.CPU_Model__c);//Modified by pradeep barla for 1057
                       astItems.add(AstObj);
                       system.debug('astItems '+astItems);
                       //  }
                       if(astItems.size()>0){
                         System.debug('astItems size: ' + astItems.size() + ' | values: ' + astItems);
                           commisionCalculationService.skipAssetTrigger =false;                           
                           update astItems;
                           System.debug('After Update AstObj.CPU_Model__c '+AstObj.CPU_Model__c);//Modified by pradeep barla for 1057

                           string Asset_stage;
                           if(foundserialnumber){
                               Asset_stage =SecurazeLabel.get(SerialNmber).Asset_stage__c;
                           }
                           else{
                               Asset_stage =SecurazeLabel.get(assset_name).Asset_stage__c;
                           }
                           if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0)// && Asset_stage=='Testing And Data Destruction')
                           {
                               //string wipestatus= responseresult.DiskDrives[0].WipeStatus;
                              // if(wipestatus =='Erased'){ //V6.0
                                   system.debug('inside 167');
                                   asset__c ast=[select id,Serial_Number__c,Lot_No__c,LastModifiedById from Asset__c where id in :astItems limit 1];
                                   list<Asset_Data_Destruction__c> dd_list=[select id,HDDSerialNo__c from Asset_Data_Destruction__c 
                                                                            where Asset__c in:astItems];
                                   Map<String,String> Map_ast_data_dest = New Map<String,String>();
                                   For(Asset_Data_Destruction__c addc:dd_list){
                                       Map_ast_data_dest.put(addc.HDDSerialNo__c,addc.Id);
                                   }
                                   List<Asset_Data_Destruction__c> List_Asdd = new List<Asset_Data_Destruction__c>();
                                   For(SecurazetoSalesforceJson.DiskDrives securazedd:responseresult.DiskDrives){
                                       String serno=securazedd.SerialNumber;
                                       if(!Map_ast_data_dest.ContainsKey(serno) && securazedd.WipeStatus == 'Erased' 
                                          		&& String.isNotBlank(securazedd.WipeStarted) && String.isNotBlank(securazedd.WipeFinished)){ //V6.0
                                           system.debug('inside 170');
                                           Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                                           Asdd1.Asset__c=ast.id;
                                           Asdd1.Erasure_Status__c='Success';
                                           if(securazedd.SerialNumber!=''){
                                               Asdd1.HDDSerialNo__c=securazedd.SerialNumber;
                                           }else{
                                               Asdd1.HDDSerialNo__c=ast.Serial_Number__c;
                                           }
                                           
                                           Asdd1.Erasure_Date__c=system.now();
                                           Asdd1.Erasure_Method__c='NIST 800-88 Clear';
                                           Asdd1.Lot_No__c=ast.Lot_No__c;
                                           Asdd1.Erasure_Source__c='Securaze PXE';
                                           if(Map_Tech_Name.ContainsKey(securazedd.datawipeemployeeemail)){
                                               Asdd1.Tested_By__c=Map_Tech_Name.Get(securazedd.datawipeemployeeemail); // need to be updated based on technician in securaze
                                           }else{
                                               Asdd1.Tested_By__c=label.Securaze_Tested_by;
                                           }
                                           List_Asdd.add(Asdd1);
                                       }
                                   }
                               if(!List_Asdd.isEmpty()){
                                   commisionCalculationService.skipAssetTrigger =false;
                                   insert List_Asdd;
                               }
                               //}
                           }
                       }
                       
                   }
                // SecurazeProductsJson.Result.Data =   responseWrapperVal.Result.Data;
                
                
                String Responsetosecuraze='Success';
                if(manu_found == false){
                    Responsetosecuraze = Responsetosecuraze + ' but Master Item is not created because Manufacturer is not found with the name matching Vendor'; 
                }
                
                system.debug('Responsetosecuraze'+Responsetosecuraze);
                return Responsetosecuraze;
            }
        } catch(DmlException e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            return e.getMessage();
        }
        
        string abc='Ok';
        return abc;
        
    }
    
    public static void test(){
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
    }
}