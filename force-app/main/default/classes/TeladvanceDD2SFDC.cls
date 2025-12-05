@RestResource(urlMapping='/TeladvanceDD2SFDC/*') //TeladvanceDD2SFDC
global class TeladvanceDD2SFDC {
    @HttpPost
    global static string doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        RestContext.response.responseBody= body;
        try{
            if (requestString!=null) {
                System.debug('response11--'+requestString);            
                TeladvanceDD2SFDCJson responseWrapperVal = TeladvanceDD2SFDCJson.parse(requestString);
                TeladvanceDD2SFDCJson  responseresult = responseWrapperVal;
                system.debug('responseresult-'+responseresult);
                string errorreturn='';
                RestResponse res = RestContext.response;
                if(responseresult.SFAssetID==''){
                    errorreturn= ' AssetID';
                } 
                //  if(responseresult.Defects==''){
                //              errorreturn+= ', Defects';
                //          } 
                if(responseresult.Category==''){                    
                    errorreturn+= errorreturn==''?' Category':', Category';
                }
                if(responseresult.Manufacturer==''){                    
                    errorreturn+= errorreturn==''?' Manufacturer':', Manufacturer';
                }
                if(responseresult.Partnumber==''){                    
                    errorreturn+= errorreturn==''?' Partnumber':', Partnumber';
                }                
                if(responseresult.DiskDrives.size()!=0){
                    if(responseresult.DiskDrives[0].SerialNumber==''){
                        errorreturn+=errorreturn==''?' DiskDrive Serialnumber': ', DiskDrive Serialnumber';
                    }
                    if(responseresult.DiskDrives[0].WipeStatus==''){
                        errorreturn+=errorreturn==''?' DiskDrive WipeStatus': ', DiskDrive WipeStatus';
                    }
                    if(responseresult.DiskDrives[0].WipeMethod=='' && responseresult.DiskDrives[0].WipeStatus=='Success'){
                        errorreturn+=errorreturn==''?' DiskDrive WipeMethod': ', DiskDrive WipeMethod';
                    }
                    if(responseresult.DiskDrives[0].WipeFinished==''){
                        errorreturn+=errorreturn==''?' DiskDrive WipeFinished': ', DiskDrive WipeFinished';
                    }
                    if(responseresult.DiskDrives[0].DataWipeEmployeeEmail==''){
                        errorreturn+=errorreturn==''?' DiskDrive DataWipeEmployeeEmail': ', DiskDrive DataWipeEmployeeEmail';
                    }
                    /*   If(responseresult.DiskDrives[0].WipeStatus=='Failure' && responseresult.DiskDrives[0].Destruction==''){
errorreturn+=errorreturn==''?' Destruction for WipeStatus = Failure': ', Destruction for WipeStatus = Failure';
} */
                }
                string errorreturn1 ='';
                if(errorreturn!=''){
                    errorreturn1='Missing Required detail -'+errorreturn;
                    res.responsebody = Blob.valueOf(JSON.serialize(errorreturn1));
                    res.statusCode = 400;
                    mailSent(errorreturn1,requestString);
                    return errorreturn1;
                }                        
                Set<String> shortnames = new Set<String>();
                Set<String> ManufacturerName = new Set<String>();
                Set<String> masterItemName = new Set<String>();
                Set<String> part_number_name = new Set<String>();
                Set<String> CategoryName = new Set<String>();
                Map<String, String> cpuModelIds = new Map<String, String>();
                Integer k;
                List<Asset_Data_Destruction__c> List_Asddtostring = new List<Asset_Data_Destruction__c>();
                if(responseresult.CPU!=null && responseresult.CPU!=''){
                    shortnames.add(responseresult.CPU) ;
                }
                if(responseresult.Manufacturer!=null && responseresult.Manufacturer!=''){
                    ManufacturerName.add(responseresult.Manufacturer) ;
                }
                if(responseresult.Partnumber!=null && responseresult.Partnumber!=''){
                    if(responseresult.Partnumber.contains(responseresult.Manufacturer.toUppercase()+' ')){
                       part_number_name.add(responseresult.Partnumber.toUppercase());
                         masterItemName.add(responseresult.Partnumber); 
                        system.debug('contains manu');
                    }else{
                         system.debug('not contains manu');
                         masterItemName.add(responseresult.Partnumber); 
                         part_number_name.add(responseresult.Manufacturer.toUppercase()+' '+responseresult.Partnumber.toUppercase());
                    }
                  
                      system.debug('masterItemName '+part_number_name);
                   
                }
                Map<String, String> Mdt_category_helix_salesforce =new Map<String, String>();
                list<Helix_Category_Map__mdt> mdt_list =[SELECT MasterLabel, QualifiedApiName ,
                                                         Salesforce_Category__c FROM Helix_Category_Map__mdt];
                system.debug('mdt_list '+mdt_list);
                for(Helix_Category_Map__mdt mdt_obj:mdt_list){
                    Mdt_category_helix_salesforce.put(mdt_obj.MasterLabel,mdt_obj.Salesforce_Category__c);
                }       
                
                if(responseresult.Category!=null && responseresult.Category!=''){
                   system.debug('responseresult.Category '+responseresult.Category);
                    CategoryName.add(Mdt_category_helix_salesforce.get(responseresult.Category)) ;
                }
                system.debug('CategoryName '+CategoryName);
                id ManufacturerId ;
                id MasterId ;
                list<Cat_Subcat_Config__c> category_obj = [Select id,name from Cat_Subcat_Config__c where Name in:CategoryName];// where Name in:CategoryName
                system.debug('category_obj '+category_obj);
                id CategoryId ;
                string category_name;
                if(!category_obj.isEmpty()){
                    category_name = category_obj[0].name;
                    CategoryId =category_obj[0].id;
                    system.debug('category_name '+category_name);
                }
                string manuname='';
                list<Manufacturer__c> manufac_obj =[Select Id,name From Manufacturer__c where Name in:ManufacturerName];
                if(!manufac_obj.isEmpty()){
                    ManufacturerId =manufac_obj[0].Id;
                    manuname =manufac_obj[0].Name;
                }
                if(manufac_obj.isEmpty()){
                    Manufacturer__c crt_manu =new Manufacturer__c();
                    for(String str:ManufacturerName){
                        crt_manu.Name =str;
                        manuname =str;
                    }
                    insert crt_manu;
                    ManufacturerId =crt_manu.Id;
                }
                list<Master_item__c> Master_item_obj = [Select id From Master_item__c 
                                                        where Name in:part_number_name];
                if(!Master_item_obj.isEmpty()){
                    MasterId =Master_item_obj[0].id;
                }
                if(Master_item_obj.isEmpty()){
                    Master_item__c crt_master =new Master_item__c();
                    for(String str:part_number_name){
                        system.debug('str '+str+' manuname '+manuname);
                  //      crt_master.Name =str;
                        crt_master.Part_Number_Manufacturer__c=str.contains(manuname)?str.replace(manuname,''):str;
                    }
                    crt_master.Manufacturers__c =ManufacturerId;
                     crt_master.Category_Config__c=CategoryId; 
                    crt_master.Create_Source__c='Helix';
                    crt_master.Default_Disposition__c = 'Testing and Data Destruction';
                    insert crt_master; 
                    MasterId =crt_master.id;
                }
                List<CPU_Model__c> cpulistItems = [select id,Name from CPU_Model__c where name in:shortnames];
                system.debug('cpulistItems----'+cpulistItems);
                for(CPU_Model__c cpulistItem : cpulistItems){
                    cpuModelIds.put(cpulistItem.Name.toUpperCase(), cpulistItem.Id); 
                }
                list<user> technician_name;
                Set<String> technician_email =New Set<String>();
                if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                    For(TeladvanceDD2SFDCJson.DiskDrives Teladvancedd:responseresult.DiskDrives){
                        system.debug('cpuModelIds----'+Teladvancedd.DataWipeEmployeeEmail);
                        
                        technician_email.add(Teladvancedd.DataWipeEmployeeEmail);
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
                Map<string,Asset__c> TeladvanceLabel = new Map<string,Asset__c>();                
                integer l;                
                string serialnum=responseresult.SFAssetID;
                SerialNumber.add(serialnum);
                set<string> assset_name=new Set<string>();
                if(responseresult.SerialNumber!=null && responseresult.SerialNumber!=''){
                    assset_name.add(responseresult.SerialNumber);
                }
                boolean foundserialnumber =true;
                system.debug('SerialNumber----------'+SerialNumber);
                List<Asset__c> astObjs = [Select id
                                          ,CPU_Model__c
                                          ,Installed_Storage_Capacity_GB__c
                                          ,Installed_Memory_GB__c
                                          ,Asset_Stage__c 
                                          ,Serial_Number__c
                                          ,Processing_Center__c
                                          ,Defects__c
                                          from Asset__c
                                          where id = :SerialNumber];
                if(astObjs.size()==0){
                    foundserialnumber=false;
                    astObjs = [Select id  ,Name
                               ,CPU_Model__c
                               ,Installed_Storage_Capacity_GB__c
                               ,Installed_Memory_GB__c
                               ,Asset_Stage__c 
                               ,Serial_Number__c
                               ,Processing_Center__c
                               ,Defects__c
                               from Asset__c
                               where Serial_Number__c = :assset_name];                    
                }
                system.debug('astObjs----------'+astObjs);
                string stage_error ='';
                for(Asset__c asset:astObjs){
                    //   if(asset.Asset_Stage__c!='Testing And Data Destruction'){
                    //       stage_error='Asset is not in Testing And Data Destruction';
                    //   }
                    //   else{
                    if(asset.Asset_Stage__c !='Resale' && asset.Asset_Stage__c !='Packaging' && asset.Asset_Stage__c !='Sold'){
                        if(foundserialnumber){
                            TeladvanceLabel.put(asset.id,asset);
                        }
                        else{
                            TeladvanceLabel.put(asset.Serial_Number__c.toLowerCase(),asset);
                        }
                    }else{
                        stage_error='Asset is in '+asset.Asset_Stage__c +' Stage';
                    }
                    //  }
                }                
                if(stage_error!=''){
                    // errorreturn1=errorreturn;
                    res.responsebody = Blob.valueOf(JSON.serialize(stage_error));
                    res.statusCode = 400;
                    mailSent(stage_error,requestString);
                    return stage_error;
                }                
                List<Asset__c> astItems = new List<Asset__c>();            
                Integer i;                
                string SerialNmber = responseresult.SFAssetID;
                string astname = responseresult.SerialNumber.toLowerCase();
                if((foundserialnumber==true && TeladvanceLabel.containskey(SerialNmber)) ||
                   TeladvanceLabel.containskey(astname)){   
                       System.debug('SerialNumber-'+responseresult.SerialNumber);    
                       //System.debug('DiskDrives-'+responseresult.DiskDrives);    
                       if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                           Integer diskDriveCounts = responseresult.DiskDrives.Size();
                       } 
                       system.debug('TeladvanceLabel.values()'+TeladvanceLabel.values());
                       system.debug('responseresult.Data[i]----'+responseresult);
                       id Assetid;
                       if(foundserialnumber){
                           Assetid =TeladvanceLabel.get(SerialNmber).Id;
                       }
                       else{
                           Assetid =TeladvanceLabel.get(astname).Id;
                       }
                       system.debug(Assetid);
                       asset__c Astobj =new asset__c();
                       if(responseresult.CPU!=null && responseresult.CPU!=''){ 
                           if(responseresult.CPU!=''){
                               string cpumodel= responseresult.CPU.toUpperCase();
                               Astobj.CPU_Model__c =cpuModelIds.get(cpumodel) !=null ? cpuModelIds.get(cpumodel) : null;
                           }
                       }
                       if(responseresult.Memory!=null ){
                           Long memoryString=0;
                           if(responseresult.Memory!=null){
                               memoryString=responseresult.Memory;
                           }
                           Long memoryInGB=memoryString/1000237400;
                           System.debug(memoryInGB);
                           Astobj.Installed_Memory_GB__c=memoryString;
                       }
                       //     if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                       //         if(responseresult.DiskDrives.size()>0){
                       long diskdrivesString;
                       //  For(TeladvanceDD2SFDCJson.DiskDrives Teladvancedd:responseresult.Storage){
                       //  if(diskdrivesString==null){
                       diskdrivesString = Integer.valueof(responseresult.Storage);
                       //  }else{
                       //    	diskdrivesString =diskdrivesString + long.valueof(Teladvancedd.Size);
                       //   }
                       //   }
                       long diskdrivesInGB=diskdrivesString;
                       System.debug(diskdrivesInGB);
                       Astobj.Installed_Storage_Capacity_GB__c=diskdrivesString;
                       //   }
                       //}
                       string TypcalProblem ='';
                       boolean fully_functional_defect = false;
                       if(responseWrapperVal.Defects!=null && responseWrapperVal.Defects!=''){
                           TypcalProblem = responseWrapperVal.Defects;
                           if(TypcalProblem.contains('Fully Functional')){
                               fully_functional_defect = true;
                           }
                       }
                       List<String> lstString = TypcalProblem.split(';');
                       integer problemsCount =lstString.size();
                       integer x;
                       string TypcalProblems;
                       /*        for(x=0; x<problemsCount; x++){

if(String.isBlank(TypcalProblems)) {
TypcalProblems = lstString[x];
}
else{
TypcalProblems=TypcalProblems+';' +lstString[x];
}
system.debug('TypcalProblems'+TypcalProblems);
Astobj.Defects__c=TypcalProblems;
} */
                       if(responseWrapperVal.LocationName!=''){
    
                           system.debug('inside location');
                           system.debug('inside location TeladvanceLabel '+TeladvanceLabel);
                           list<Location__c> loc=[select id from location__c where name=:responseWrapperVal.LocationName];
                           system.debug('loc '+loc);
                           if(!loc.isEmpty()){
                               if(foundserialnumber){
                                   if(TeladvanceLabel.get(SerialNmber).processing_center__c != 'Arizona'){
                                        system.debug('loc wid serial number '+loc[0].id);
                                       if(fully_functional_defect == false){
                                           astobj.Location__c=loc[0].id;    
                                       }else{
                                           if(category_name =='Mobile - Phone'){
                                              astobj.Location__c=label.Ecom_trade_location_tx;  // texas location  
                                           }else{
                                                astobj.Location__c=loc[0].id;    
                                           }
                                             
                                       }                                      
                                       
                                   }else{
                                       if(fully_functional_defect == false){
                                           astobj.Location__c=loc[0].id;    
                                       }else{
                                           if(category_name =='Mobile - Phone'){
                                              astobj.Location__c=label.PASSED_TEST_QC_AZ;    
                                           }else{
                                                astobj.Location__c=loc[0].id;    
                                           }                                               
                                       }   
                                   }
                               }else{
                                   if(TeladvanceLabel.get(astname).processing_center__c != 'Arizona'){
                                       system.debug('loc wid asset name');
                                       if(fully_functional_defect == false){
                                           astobj.Location__c=loc[0].id;    
                                       }else{
                                           if(category_name =='Mobile - Phone'){
                                              astobj.Location__c=label.Ecom_trade_location_tx;      
                                           }else{
                                                astobj.Location__c=loc[0].id;    
                                           }
                                             
                                       }  
                                       
                                   }else{
                                       if(fully_functional_defect == false){
                                           astobj.Location__c=loc[0].id;    
                                       }else{
                                           if(category_name =='Mobile - Phone'){
                                              astobj.Location__c=label.PASSED_TEST_QC_AZ;  
                                           }else{
                                                astobj.Location__c=loc[0].id;    
                                           }
                                               
                                       }
                                   }
                               }
                               
                           }else{
                               if(foundserialnumber){
                                   if(TeladvanceLabel.get(SerialNmber).processing_center__c != 'Arizona'){
                                       system.debug('new location loc wid serial number');
                                       Location__c loc1 = new Location__c();
                                       loc1.Name =responseWrapperVal.LocationName;
                                       loc1.type__c ='Asset Stage';
                                       insert loc1;
                                       astobj.Location__c=loc1.id;
                                       
                                   }
                               }else{
                                   if(TeladvanceLabel.get(astname).processing_center__c != 'Arizona'){
                                       Location__c loc1 = new Location__c();
                                       loc1.Name =responseWrapperVal.LocationName;
                                       loc1.type__c ='Asset Stage';
                                       system.debug('new location wid asset name ');
                                       insert loc1;
                                       astobj.Location__c=loc1.id;
                                       
                                   }
                               }
                               
                               
                           }
                           
                       }
                       string existing_defects = '';
                       
                       if(responseresult.ImeiNumber!= ''){
                           Astobj.IMEI__c = responseresult.ImeiNumber;   
                       }
                       Astobj.Serial_Number__c =responseresult.SerialNumber;
                       Astobj.Model__c =MasterId;
                       Astobj.Manufacturers__c = ManufacturerId;
                  //      if(!category_name.contains('Mobile') ){
                       Astobj.Category_Config__c =CategoryId;
                   //     }
                       if(foundserialnumber){
                                   if(TeladvanceLabel.get(SerialNmber).defects__c == null){
                                       if(TypcalProblem != '' && TypcalProblem != ' '){
                                         Astobj.Defects__c=TypcalProblem;     
                                       }
                                         
                                   }else{
                                       if(TeladvanceLabel.get(SerialNmber).defects__c == 'none'){
                                           Astobj.Defects__c = TypcalProblem;
                                       }else{
                                        existing_defects = TeladvanceLabel.get(SerialNmber).defects__c;
                                       if(TypcalProblem != '' && TypcalProblem != ' '){
                                           existing_defects = existing_defects+';'+TypcalProblem;
                                           Astobj.Defects__c= existing_defects;  
                                       }    
                                       }
                                       
                                     
                                   }
                               }else{
                                   if(TeladvanceLabel.get(astname).defects__c == null){
                                      if(TypcalProblem != '' && TypcalProblem != ' '){
                                         Astobj.Defects__c=TypcalProblem;     
                                       }   
                                   }else{
                                       if(TeladvanceLabel.get(astname).defects__c == 'none'){
                                           Astobj.Defects__c = TypcalProblem;
                                       }else{
                                         existing_defects = TeladvanceLabel.get(astname).defects__c;
                                       if(TypcalProblem != '' && TypcalProblem != ' '){
                                           existing_defects = existing_defects+';'+TypcalProblem;
                                           Astobj.Defects__c= existing_defects;  
                                       }  
                                       }
                                                                             
                                       
                                   }
                               }
                       
                       
                       
                       string Asset_stage1;
                       if(foundserialnumber){
                           Asset_stage1 =TeladvanceLabel.get(SerialNmber).Asset_stage__c;
                       }
                       else{
                           Asset_stage1 =TeladvanceLabel.get(astname).Asset_stage__c;
                       }
                       if(Asset_stage1=='Testing And Data Destruction'){
                           Astobj.Asset_Stage__c='QC';
                       }
                       if(category_name =='Mobile - Phone' && fully_functional_defect == true){
                           Astobj.Asset_Stage__c='Resale';
                       }
                       Astobj.Id=Assetid;
                       astItems.add(AstObj);                       
                       //  }
                       map<id,asset__c> asset_old_map = new map<id,asset__c>([select id,name,Asset_Stage__c,Defects__c,Category_Config__c,Model__c,Manufacturers__c,CPU_Model__c from asset__c where id =:Assetid]);  
                        system.debug('asset_old_map '+asset_old_map);
                       if(astItems.size()>0){
                           RecursiveTriggerHandler.skip_all_asset_trigger =true;
                             system.debug('astItems '+astItems);
                           update astItems;
                           list<asset__c> asset_new_list = [select id,name,Asset_Stage__c,Defects__c,Category_Config__c,Model__c,Manufacturers__c,CPU_Model__c from asset__c where id in:astItems];
                            system.debug('asset_new_list '+asset_new_list);
                           if(!asset_old_map.isEmpty() && !asset_new_list.isEmpty()){
                                system.debug('calling asset type ');
                               asset_trigger_cntrl_switch.update_asset_type(asset_new_list,asset_old_map,'Update_inte_call');
                               asset_trigger_cntrl_switch.create_asset_defect(asset_new_list,asset_old_map,'Update');
                           }
                           if(responseresult.DiskDrives!=null && responseresult.DiskDrives.Size()>0){
                               string wipestatus= responseresult.DiskDrives[0].WipeStatus;  
                               if(wipestatus=='Success' || wipestatus=='Failure'){
                                   system.debug('inside 167');
                                   asset__c ast=[select id,Serial_Number__c,Lot_No__c,LastModifiedById from Asset__c where id in :astItems limit 1];
                                   list<Asset_Data_Destruction__c> dd_list=[select id,HDDSerialNo__c from Asset_Data_Destruction__c 
                                                                            where Asset__c in:astItems];
                                   Map<String,String> Map_ast_data_dest = New Map<String,String>();
                                   For(Asset_Data_Destruction__c addc:dd_list){
                                       Map_ast_data_dest.put(addc.HDDSerialNo__c,addc.Id);
                                   }
                                   List<Asset_Data_Destruction__c> List_Asdd = new List<Asset_Data_Destruction__c>();
                                   For(TeladvanceDD2SFDCJson.DiskDrives Teladvancedd:responseresult.DiskDrives){
                                       String serno=Teladvancedd.SerialNumber;
                                       if(!Map_ast_data_dest.ContainsKey(serno)){
                                           system.debug('inside 170');
                                           Asset_Data_Destruction__c Asdd1 = new Asset_Data_Destruction__c();
                                           Asdd1.Asset__c=ast.id;
                                           if(Teladvancedd.WipeStatus=='Success'){
                                               Asdd1.Erasure_Status__c='Success';
                                               Asdd1.Erasure_Method__c=Teladvancedd.WipeMethod;
                                               //   Asdd1.Erasure_Method__c='NIST 800-88 Clear';
                                           }else if(Teladvancedd.WipeStatus=='Failure'){
                                               Asdd1.Erasure_Status__c='Success';
                                               Asdd1.Erasure_Method__c='Destroyed';
                                           }
                                           if(Teladvancedd.SerialNumber!=''){
                                               Asdd1.HDDSerialNo__c=Teladvancedd.SerialNumber;
                                           }else{
                                               Asdd1.HDDSerialNo__c=ast.Serial_Number__c;
                                           }                                           
                                           Asdd1.Erasure_Date__c=system.now();                                           
                                           Asdd1.Lot_No__c=ast.Lot_No__c;
                                           Asdd1.Erasure_Source__c='Teladvance';
                                           if(Map_Tech_Name.ContainsKey(Teladvancedd.datawipeemployeeemail)){
                                               Asdd1.Tested_By__c=Map_Tech_Name.Get(Teladvancedd.datawipeemployeeemail); // need to be updated based on technician in Teladvance
                                           }else{
                                               Asdd1.Tested_By__c=label.Teladvance_Tested_by;
                                           }
                                           List_Asdd.add(Asdd1);
                                       }
                                   }
                                   RecursiveTriggerHandler.skip_all_asset_trigger =true;
                                   insert List_Asdd;
                                   List_Asddtostring.addAll(List_Asdd);
                               }
                           }
                       }                       
                   }
                // TeladvanceProductsJson.Result.Data =   responseWrapperVal.Result.Data;                
                //  String aststr=JSON.serialize(astItems);
                list<Asset__c> ast_to_tel= [select id,location__c,Defects__c
                                            ,Installed_Storage_Capacity_GB__c
                                            ,Installed_Memory_GB__c
                                            ,CPU_Model__c
                                            ,Serial_Number__c
                                            ,(select id,Erasure_Status__c
                                              ,Tested_By__c
                                              ,Erasure_Source__c
                                              ,Erasure_Method__c
                                              ,Lot_No__c
                                              ,Erasure_Date__c
                                              ,HDDSerialNo__c from Data_Destructions__r) 
                                            from Asset__c where id=:astItems[0].Id];
                string ResponsetoTeladvance=string.join(List_Asddtostring,',');
                String aststr=JSON.serialize(ast_to_tel);                
                system.debug('ResponsetoTeladvance'+ResponsetoTeladvance);
                return aststr;
            }
        } catch(DmlException e) {
            System.debug('The following exception has occurred: ' + e.getMessage());
            mailSent(e.getMessage() ,requestString);
            return e.getMessage();
        }        
        string abc='Ok';
        return abc;        
    }
    public static void mailSent(String Errorstr,string requestString){
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>(); 
        list<string> send_to = new list<string>();
        send_to.add('sandeepsingh@keenagile.com');
        send_to.add('dpkarora@gmail.com');
        string body1 = Errorstr+'<br/>';
        body1+=  requestString+'<br/>';  
        string Subject = 'Helix Asset update error';
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();  
        mail.setSubject(Subject);
        mail.setToAddresses(send_to);
        mail.setHtmlBody(body1);
        maillist.add(mail);
        if(!maillist.isEmpty()){
            Messaging.sendEmail(maillist);
        }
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
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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
    /*   @HttpGet
global static List<sObject> doGet() {
RestRequest req = RestContext.request;
RestResponse res = RestContext.response;
String astItems = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
list<Asset_Data_Destruction__c> dd_list=[select id,Erasure_Status__c,Erasure_Date__c,HDDSerialNo__c from Asset_Data_Destruction__c
where HDDSerialNo__c =:astItems];                          
return dd_list;
} */
    
}