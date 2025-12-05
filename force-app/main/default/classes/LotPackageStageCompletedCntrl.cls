public class LotPackageStageCompletedCntrl {
   
    Public Static void UpdateLotStatus(List<Lot_Package__c> LPlist){
       Boolean checkLotstatus =false;
         Boolean UpdateLotStatus =false;
        list<Lot__c> lottlist = New list<Lot__c>();
       Id lotId ;
       system.debug('Reach there ');
        for(Lot_Package__c Lp :LPlist){
            if(LP.Status__c =='Completed' && LP.Lot__c != Null){
                checkLotstatus =true;
                lotId = LP.Lot__c;
             }
        }
        if(checkLotstatus){
           list<Lot_Package__c> LPListofsameLot = new list<Lot_Package__c>();
            LPListofsameLot = [Select  Id , Name , Status__c,
                               Lot__c from Lot_Package__c 
                               where Lot__r.Id =:lotId 
                               AND  Status__c != 'Completed'];
            if(LPListofsameLot.size()>0){
               UpdateLotStatus =false; 
            }
            else{
                UpdateLotStatus =true;
            }
         }
        
        if(UpdateLotStatus){
            system.debug('Enter in 3rd');
          list<lot__c> Lotlist = New list<Lot__c>();
            LotList = [Select Id , Name ,Lot_status__c,isSettled__c from lot__c 
                      where  Id =:lotId];
            system.debug('LotList'+LotList.size());
            system.debug('LotListLotList'+LotList);
            Map<Id, Integer> mapLotTestingCount = new Map<Id, Integer>();
            List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countval
                                                         FROM Asset__c
                                                         WHERE Lot_No__c =: lotId
                                                         AND Asset_Stage__c = 'Testing And Data Destruction'
                                                         Group By Lot_No__c
                                                        ];
             Integer intAssetTestingCount;
            for(AggregateResult LotTestingCount: listLotTestingCount){
                mapLotTestingCount.put((Id)LotTestingCount.get('Lot_No__c'), (Integer)LotTestingCount.get('countval'));
            }
            if(mapLotTestingCount.get(lotId)==null){
                intAssetTestingCount = 0;
            }else
            {
                intAssetTestingCount = mapLotTestingCount.get(lotId);
            }
            
            for(lot__c lt :Lotlist ){
                if(intAssetTestingCount>0){
                    lt.Lot_status__c ='Processing';
                }else{
                    if(lt.isSettled__c == true){
                        lt.Lot_status__c ='Settled';
                    }else{
                        lt.Lot_status__c ='Complete';
                    }
                    
                }
                
                system.debug(' lt.Lot_status__c '+ lt.Lot_status__c );
                lottlist.add(lt);
            }
            update lottlist;
        }
        
        
    }
    
    Public Static void Update_lot_received_date(List<Lot_Package__c> LPlist){
        list<lot__c> newlotlist = new list<lot__c>();
        set<id> lotid =new set<id>();
        map<id,Lot_Package__c> LPmap = new map<id,Lot_Package__c>();
        
        for(Lot_Package__c lp:LPlist){
            lotid.add(lp.Lot__c);
            
            LPmap.put(lp.Lot__c,lp);
            system.debug('LPmap'+LPmap);
        }
        
        list<lot__c> lotlist = new list<lot__c>([select id,Received_Date__c,Lot_Status__c from lot__c where lot__c.id in:lotid]);
        for(lot__c lott:lotlist){
            lot__c lotobj = new lot__c();
            if(lott.Lot_Status__c =='Pending' || lott.Lot_Status__c =='Requested'){
                lotobj.id = lott.id;
                lotobj.Lot_Status__c ='Received';
                lotobj.Quantity__c =1;
                lotobj.Received_Date__c =  LPmap.get(lott.id).createddate.date();
                newlotlist.add(lotobj);
            }
            if(lott.Received_Date__c == null && (lott.Lot_Status__c =='Received')) {
                lotobj.Received_Date__c =  LPmap.get(lott.id).createddate.date();
               // lotobj.Lot_Status__c = 'Received';
                lotobj.id = lott.id;
                newlotlist.add(lotobj);
            }  
             
        }
        if(newlotlist.size()>0){
            update newlotlist;
        }
    }
    public static void check_lot_status(list<Lot_package__c> lp_list){
        set<Id> setOfLot =new set<Id>();
        for(Lot_package__c lp:lp_list){
            setOfLot.add(lp.Lot__c);
        }
        map<id,Lot__c> map_lot=new map<id,Lot__c>();
        list<Lot__c>lot_list =new list<Lot__c>();
            lot_list=[select id, Lot_Status__c, isWFHLot__c from lot__c where id in:setOfLot];
        for(Lot__c lot:lot_list){
            map_lot.put(lot.id,lot);
        }
   
        for(Lot_package__c lp:lp_list){
        if((map_lot.get(lp.Lot__c).Lot_Status__c =='Pending' || map_lot.get(lp.Lot__c).Lot_Status__c =='Requested') && map_lot.get(lp.Lot__c).isWFHLot__c==false){
         //   lp.adderror('Lot Package cannot be created, If Lot Status is Pending Or Requested');
        }
        }
    }
    
     public static void  Lot_Package_Completed_Date(list<Lot_package__c> lp_list){
        system.debug('inside lot package');
        for(Lot_package__c lp:lp_list){
            if(lp.Completed_Date__c == null && lp.Status__c =='Completed'){
                lp.Completed_Date__c = system.now();
                system.debug('date '+ lp.Completed_Date__c);
            }
        }        
    }
    
     public static void Lot_Package_name(list<Lot_package__c> lp_list){
        set<id> lot_set = new set<id>();
        set<id> lot_recev_set = new set<id>();
         set<id> lot_pkg_set = new set<id>();
        map<id,Integer> map_of_lotpkg=new map<id,Integer>();
        map<Id,String> map_of_lotName=new map<Id,String>();
         map<Id,Lot_Receive_Batch__c> lot_rec_map=new map<Id,Lot_Receive_Batch__c>();
        list<Lot_package__c> updated_lot_pkg_list = new list<Lot_package__c>();
        system.debug('lp_list trigger '+lp_list);
        system.debug('lp_list trigger '+lp_list[0].Lot_Receive_Batch__c); 
         
        for(Lot_package__c lp:lp_list){
            lot_set.add(lp.Lot__c);
            lot_recev_set.add(lp.Lot_Receive_Batch__c);
            lot_pkg_set.add(lp.id);
        }
         system.debug('lot_set '+lot_set);
          system.debug('lot_recev_set '+lot_recev_set);
        list<Lot__c> list_of_Lot =[SELECT Id, Name
                                                  FROM Lot__c
                                                  WHERE ID in: lot_set 
                                                 ];
        list<Lot_Receive_Batch__c> lot_rec_list =[select id,name,lot__c from Lot_Receive_Batch__c where id in:lot_recev_set];
        system.debug('lot_rec_list '+lot_rec_list);
         
         for(Lot_Receive_Batch__c lot_recv:lot_rec_list){
            lot_rec_map.put(lot_recv.lot__c,lot_recv);
        }
        
         system.debug('lot_rec_map '+lot_rec_map); 
        list<AggregateResult>lst_lot_packages =[SELECT Count(Id) count_id,Lot__c
                                             FROM Lot_package__c
                                             WHERE Lot__c in:lot_set 
                                             AND id not in:lot_pkg_set 
                                             AND Lot_Receive_Batch__c in:lot_recev_set
                                             group by Lot__c
                                            ];
        For(AggregateResult Agg_obj:lst_lot_packages){
            map_of_lotpkg.put((Id)Agg_obj.get('Lot__c'),(Integer)Agg_obj.get('count_id'));
		}
        system.debug('map_of_lotpkg '+map_of_lotpkg); 
        For(Lot__c lot:list_of_Lot){
            map_of_lotName.put(lot.Id,lot.Name);
        }
          system.debug('map_of_lotName '+map_of_lotName); 
        integer packagecount = 0;
        integer final_packagecount = 0;
        For(Lot_package__c lot_p:lp_list){
            system.debug('inside loop');
            Lot_package__c lot_pkg_obj = new Lot_package__c(); 
            
            if(map_of_lotpkg.get(lot_p.Lot__c)==null){
                system.debug('zero package');
                packagecount = packagecount+1;
                final_packagecount = packagecount;
                    }else{
                         system.debug('package exist');
                       packagecount = packagecount+1;
                        system.debug('packagecount at 187'+packagecount); 
                        final_packagecount=map_of_lotpkg.get(lot_p.Lot__c) + packagecount;
                    }
            string lot_p_name ='';            
             system.debug('final_packagecount at 190'+final_packagecount);
            lot_p_name =' Pallet-'+final_packagecount+'-'+lot_rec_map.get(lot_p.Lot__c).Name.substringAfterLast('-')+'-'+map_of_lotName.get(lot_p.Lot__c);
            system.debug('lot_p_name '+lot_p_name);
            
            lot_pkg_obj.Lot_Package_Label__c=lot_p_name;
            lot_pkg_obj.Id = lot_p.Id;
            updated_lot_pkg_list.add(lot_pkg_obj);
   //         map_of_lotpkg.put(lot_p.Lot__c,(packagecount+1));
        }  
        
        if(!updated_lot_pkg_list.isEmpty()){
           update updated_lot_pkg_list; 
            system.debug('updated_lot_pkg_list '+updated_lot_pkg_list);
        }
    }
    
  /*  public static void Lot_Package_name(list<Lot_package__c> lp_list){
        set<id> lot_set = new set<id>();
        map<id,Integer> map_of_lotpkg=new map<id,Integer>();
        map<Id,String> map_of_lotName=new map<Id,String>();
        for(Lot_package__c lp:lp_list){
            lot_set.add(lp.Lot__c);
        }
        list<Lot__c> list_of_Lot =[SELECT Id, Name
                                                  FROM Lot__c
                                                  WHERE ID in: lot_set 
                                                 ];
        Map<Id,Lot_Receive_Batch__c> lot_rec_map =new map<Id,Lot_Receive_Batch__c>([select id,name from Lot_Receive_Batch__c where 	Lot__c in:lot_set]);
        list<AggregateResult>lst_lot_packages =[SELECT Count(Id) count_id,Lot__c
                                             FROM Lot_package__c
                                             WHERE Lot__c in:lot_set 
                                               group by Lot__c
                                            ];
        For(AggregateResult Agg_obj:lst_lot_packages){
            map_of_lotpkg.put((Id)Agg_obj.get('Lot__c'),(Integer)Agg_obj.get('count_id'));
		}
        For(Lot__c lot:list_of_Lot){
            map_of_lotName.put(lot.Id,lot.Name);
        }
        For(Lot_package__c lot_p:lp_list){
            integer packagecount =0;
            if(map_of_lotpkg.get(lot_p.Lot__c)==null){
                packagecount=0;
                    }else{
                        packagecount=map_of_lotpkg.get(lot_p.Lot__c);
                    }
            string lot_p_name ='';            
            if(lot_rec_map.containskey(lot_p.Lot__c)){
                lot_p_name='Batch '+lot_rec_map.get(lot_p.Lot__c).Name.substringAfterLast('-');
            }
            lot_p_name+=' Pallet '+(packagecount+1)+' of_'+map_of_lotName.get(lot_p.Lot__c);
            lot_p.Lot_Package_Label__c=lot_p_name;
            map_of_lotpkg.put(lot_p.Lot__c,(packagecount+1));
        }       
    }
   */ 
    public static void update_lot_actual_weight(list<Lot_package__c> lp_list){
        list<lot__c> lot_list = new list<lot__c>();
        set<id> lot_set =new set<id>();   
        for(Lot_package__c lp:lp_list){
            lot_set.add(lp.Lot__c);
        } 
        
        List<AggregateResult> pkg_weight_aggreagte = [SELECT count(id) countid, SUM(Weight__c) pkg_weight,
                                                      max(Lot__c) lot
                                                      FROM Lot_package__c
                                                      WHERE Lot__c IN: lot_set
                                                     ];
        if(!pkg_weight_aggreagte.isEmpty()){
            for(AggregateResult aggr:pkg_weight_aggreagte){
                Lot__c lot_obj = new lot__c();
                lot_obj.id = (id)aggr.get('lot');
                lot_obj.Weight__c = (decimal)aggr.get('pkg_weight');
                lot_obj.Quantity__c=(integer)aggr.get('countid');
                lot_list.add(lot_obj);
            } 
        }
        if(!lot_list.isEmpty()){
            update lot_list;
        }
    }
    
    public static void update_lot_receive_batch(list<Lot_package__c> lp_list){
        set<id> lot_batch_set = new set<id>();
        set<id> lot_set = new set<id>();
        set<id> lot_pkg_set_for_batch_update = new set<id>();
        set<id> lot_set_for_batch_update = new set<id>();
        Decimal total_pkg_weight;
        String max_pkg_type = '';
        integer pkg_count = 0;
        lot__c lotobj = new lot__c();
        Lot_Receive_Batch__c lot_recev_batch_inserted = new Lot_Receive_Batch__c();
        Lot_Receive_Batch__c lot_recev_batch_updated = new Lot_Receive_Batch__c();
        list<AggregateResult> lot_recve_batch_aggregate_for_insert = new list<AggregateResult>();
        list<AggregateResult> lot_recve_batch_aggregate_for_update = new list<AggregateResult>();
        list<Lot_Receive_Batch__c> lot_recve_batch_list = new list<Lot_Receive_Batch__c>();
        list<Lot_Receive_Batch__c> updated_lot_recve_batch_list = new list<Lot_Receive_Batch__c>();
        list<Lot_Receive_Batch__c> insert_lot_recve_batch_list = new list<Lot_Receive_Batch__c>();
        map<id,Lot_Receive_Batch__c> lot_recev_map = new map<id,Lot_Receive_Batch__c>();
        list<Lot_package__c> updated_lot_pkg_list = new list<Lot_package__c>();
        map<id,Lot_package__c> lot_pkg_map = new map<id,Lot_package__c>();
        for(Lot_package__c lp:lp_list){
            if(lp.Lot_Receive_Batch__c != null){
                pkg_count++;
                lot_batch_set.add(lp.Lot_Receive_Batch__c);
                lot_pkg_map.put(lp.Lot_Receive_Batch__c,lp);
                lot_set_for_batch_update.add(lp.lot__c);
                lot_pkg_set_for_batch_update.add(lp.id);
            }else{
                lot_set.add(lp.Lot__c);
                 pkg_count++;
            }
        }
        system.debug('pkg_count '+pkg_count);
        system.debug('lot_pkg_map '+lot_pkg_map);
        system.debug('lot_batch_set '+lot_batch_set);
    //    system.debug('UserInfo.getUiThemeDisplayed '+ UserInfo.getUiThemeDisplayed());
        
        if(!lot_set.isEmpty()){
           lot_recve_batch_aggregate_for_insert = [select sum(weight__c) pkg_weight,
                                        max(package_type__c) pkg_type
                                       from Lot_package__c
                                       where Lot__c in:lot_set
                                       group by lot__c]; 
            
           lotobj = [select id,name from lot__c where id in:lot_set];
           system.debug('lot_recve_batch_aggregate '+lot_recve_batch_aggregate_for_insert);
        }
        
        if(!lot_recve_batch_aggregate_for_insert.isEmpty()){
            for(AggregateResult aggr:lot_recve_batch_aggregate_for_insert){
               
                Lot_Receive_Batch__c batch_obj = new Lot_Receive_Batch__c();
                batch_obj.Name = 'Batch -'+lotobj.name+ '-1';
                
                batch_obj.Lot__c = lotobj.id;
                batch_obj.Received_Date__c = system.today();
                batch_obj.Weight__c = (Decimal)aggr.get('pkg_weight');
                batch_obj.Package_Quantity__c = pkg_count;
                batch_obj.Package_Type__c = (String)aggr.get('pkg_type');
                insert_lot_recve_batch_list.add(batch_obj);    
            }  
        }
        
        if(!lot_batch_set.isEmpty()){
            lot_recve_batch_list = [select id,name,Package_Quantity__c,Weight__c from Lot_Receive_Batch__c where id in:lot_batch_set];   
            
            for(Lot_Receive_Batch__c batchobj:lot_recve_batch_list){
                lot_recev_map.put(batchobj.id,batchobj);
            }
            
            system.debug('lot_recve_batch_list '+lot_recve_batch_list);
            
            lot_recve_batch_aggregate_for_update = [select sum(weight__c) pkg_weight,
                                        max(package_type__c) pkg_type
                                       from Lot_package__c
                                       where Lot__c in:lot_set_for_batch_update
                                       And id in:lot_pkg_set_for_batch_update
                                       group by lot__c];
            
            for(Aggregateresult agr:lot_recve_batch_aggregate_for_update){
                 total_pkg_weight = (Decimal)agr.get('pkg_weight');
                 max_pkg_type = (String)agr.get('pkg_type');
            }
          
        }
        
        if(!lot_recev_map.isEmpty()){
            for(Lot_Receive_Batch__c current_batch:lot_recve_batch_list){
                Lot_Receive_Batch__c batch_obj = new Lot_Receive_Batch__c();
                batch_obj.id = current_batch.id;
                if(lot_pkg_map.containskey(current_batch.id)){                   
                    if(current_batch.Weight__c != null){
                        batch_obj.Weight__c = current_batch.Weight__c + total_pkg_weight;  
                    }else{
                        batch_obj.Weight__c = total_pkg_weight;
                    }
                    
                    if(current_batch.Package_Quantity__c != null){
                        batch_obj.Package_Quantity__c = current_batch.Package_Quantity__c + pkg_count;  
                    }else{
                        batch_obj.Weight__c = pkg_count;
                    }
                }
                updated_lot_recve_batch_list.add(batch_obj);                
            }  
        }
        
        if(!updated_lot_recve_batch_list.isEmpty()){
            update updated_lot_recve_batch_list;
            system.debug('updated_lot_recve_batch_list '+updated_lot_recve_batch_list);
            lot_recev_batch_updated = [select id,name from Lot_Receive_Batch__c where id in:updated_lot_recve_batch_list];
        }
        if(!insert_lot_recve_batch_list.isEmpty()){
            system.debug('insert_lot_recve_batch_list '+insert_lot_recve_batch_list);
            insert insert_lot_recve_batch_list;
            system.debug('insert_lot_recve_batch_list '+insert_lot_recve_batch_list);
            lot_recev_batch_inserted = [select id,name from Lot_Receive_Batch__c where id in:insert_lot_recve_batch_list];
        }

        for(Lot_package__c lp:lp_list){
            system.debug('lot pkg lot '+lp.Lot__c);
            Lot_package__c lp_obj = new Lot_package__c();
            lp_obj.id = lp.id;
            if(lot_recev_batch_updated.id != null){
               lp_obj.Lot_Receive_Batch__c = lot_recev_batch_updated.id; 
               lp_obj.Lot__c = lp.Lot__c;  
            }else{
               lp_obj.Lot_Receive_Batch__c = lot_recev_batch_inserted.id; 
               lp_obj.Lot__c = lp.Lot__c; 
            }
          
            updated_lot_pkg_list.add(lp_obj);
            
        }
        if(!updated_lot_pkg_list.isEmpty()){
           update updated_lot_pkg_list; 
           system.debug('updated_lot_pkg_list '+updated_lot_pkg_list); 
        } 
        Lot_Package_name(updated_lot_pkg_list);
    }
    
    public static void insert_lot_recev_batch(list<Lot_package__c> lp_list){
        set<id> lp_pkg_set = new set<id>();
         set<id> lot_set = new set<id>();
        for(Lot_package__c lp:lp_list){
            if(lp.Lot_Receive_Batch__c == null){
               lp_pkg_set.add(lp.id);
               lot_set.add(lp.Lot__c); 
            }
        }
        
        list<lot__c> lotlist = [select id,name from lot__c where id in:lot_set];
        if(!lp_pkg_set.isEmpty()){
        Lot_Receive_Batch__c lot_rec_obj = new Lot_Receive_Batch__c();
        lot_rec_obj.name = 'Batch -'+lotlist[0].name+'-1';
        lot_rec_obj.Lot__c = lotlist[0].id;
        lot_rec_obj.Received_Date__c = system.today();
        lot_rec_obj.Package_Quantity__c = 0;
      
        insert lot_rec_obj;  
        }
        
        
       
        
    }
  /*  public static void Chipotle_Tracking(list<Lot_package__c> lp_list){
        set<id> lot_set = new set<id>();
        set<id> contact_set = new set<id>();
        map<id,Lot_package__c> lotpckg_map = new map<id,Lot_package__c>();
        for(Lot_package__c lp:lp_list){
            lot_set.add(lp.Lot__c);
            lotpckg_map.put(lp.Lot__c,lp);
          }
        
        list<lot__c> lot_list = [select id,name,Contact__c from lot__c where id in:lot_set];
        for(lot__c lot:lot_list){
            contact_set.add(lot.Contact__c);
            if(lot.name == system.label.Chipotle_Lot_Number && lotpckg_map.get(lot.id).tracking_no__c == null){
                
                list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
                
                Emailtemplate emailtemp = [select id,subject,body 
                                           from Emailtemplate 
                                           where Name ='Missing Tracking'];
                
                system.debug('emailtemp '+emailtemp);
                
                contact con = [select id,name,email from contact where id in:contact_set];
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.setTemplateId(emailtemp.id);
              mail.settargetobjectid(con.id);
              mail.setWhatId(lotpckg_map.get(lot.id).id); 
                maillist.add(mail);
                
                if(maillist.size() > 0){
                    messaging.sendEmail(maillist);
                }
            }
            
        }
    } */
    
}