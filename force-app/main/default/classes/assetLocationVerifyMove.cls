public with sharing class assetLocationVerifyMove {


    @AuraEnabled
    public static list<master_and_categry_name> asset_records(String locid, list<string> asstids){
      list<master_and_categry_name> mact = new list<master_and_categry_name>();    
     set<id> modelId = new set<id>();
     set<id> categryId = new set<id>();
     set<id> assetsids = new set<id>();
     list<Asset__c> asstlist = new list<Asset__c>();

     for(string asst :asstids){
      assetsids.add(asst);
     }
     
     system.debug(assetsids);
     
     if(locid != null){

                                  asstlist = [select id
                                               ,Name
                                              ,Serial_Number__c
                                              ,Locationname__c
                                              ,Model__c
                                              ,Category_Config__c
                                              ,R2_Status__c
                                              
                                               from Asset__c
                                            where Location__c =:locid];
                                          
        system.debug(asstlist); 
      }else{
       
         asstlist = [select id
                                            ,Name
                                          ,Serial_Number__c
                                          ,Locationname__c
                                          ,Model__c
                                          ,Category_Config__c
                                          ,R2_Status__c
                                            from Asset__c
                                        where Asset__c.id in :assetsids];

                                        system.debug(asstlist);                                

      }               
                   
               for(Asset__c ast:asstlist){
                   modelId.add(ast.Model__c);
                   categryId.add(ast.Category_Config__c);
                  
               }    

               system.debug(modelId);
               system.debug(categryId);
                   
              map<id,Master_Item__c> mastrmap = new  map<id,Master_Item__c>([select id,Name from Master_Item__c where id in:modelId ]);     
              map<id,Cat_Subcat_Config__c> catgrymap = new  map<id,Cat_Subcat_Config__c>([select id,Name from Cat_Subcat_Config__c where id in:categryId ]); 
                      
                  system.debug(mastrmap);
                  system.debug(catgrymap);

                  for(Asset__c ast:asstlist){
                    master_and_categry_name mactt = new master_and_categry_name();
                    mactt.assetId = ast.id;
                    mactt.modelname = mastrmap.get(ast.Model__c).Name; 
                    mactt.locationname = ast.Locationname__c;
                    mactt.categoryname = catgrymap.get(ast.Category_Config__c).Name;
                    mactt.assetname = ast.name;
                    mactt.serialnumber = ast.Serial_Number__c;
                    mactt.status = ast.R2_Status__c;

                    mact.add(mactt);
                  }

                 
                
              return mact; 
    }
         
         public class master_and_categry_name{
            @AuraEnabled public id assetId;
            @AuraEnabled public string modelname;
            @AuraEnabled public string locationname;
            @AuraEnabled public string categoryname;
            @AuraEnabled public string assetname;
            @AuraEnabled public string serialnumber;
            @AuraEnabled public string status;

           }  

           @AuraEnabled
           public static list<master_and_categry_name>  update_asset(list<id>assetlist, id locationid){
            list<master_and_categry_name> mact = new list<master_and_categry_name>();
               list<asset__c> asstupdate = new list<asset__c>();
               list<asset__c> asstupdate1 = new list<asset__c>();
               System.debug(assetlist);
               set<Id> assetupdate_ids = new set<Id>();
               for(id ast:assetlist){
                assetupdate_ids.add(ast);
               }
               set<Id> asset_ids = new set<Id>();
               for(id ast:assetupdate_ids){
                   asset__c astobj = new asset__c();
                   astobj.id=ast;
                   astobj.Location__c=locationid;
                   asstupdate.add(astobj);
                   asset_ids.add(ast);
               }
               system.debug(asstupdate);
               if(asstupdate.size()>0){
                   update asstupdate;
                   asstupdate1 = [select id,name,LocationName__c,Serial_Number__c,Category_Config__c,Model__c,R2_Status__c from asset__c where id IN:asset_ids ];
               }
               for(Asset__c ast:asstupdate1){
                master_and_categry_name mactt = new master_and_categry_name();
                mactt.assetId = ast.id;
                mactt.modelname = ast.Model__c; 
                mactt.locationname = ast.Locationname__c;
                mactt.categoryname = ast.Category_Config__c;
                mactt.assetname = ast.name;
                mactt.serialnumber = ast.Serial_Number__c;
                mactt.status = ast.R2_Status__c;

                mact.add(mactt);
              }
               return mact;
           } 
          
}