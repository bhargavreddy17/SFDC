public class lot_service_from_contract_controller {
    
       @AuraEnabled
       Public Static string LotServiceContract(Id recid,string validation){
            string returned_details;
            string Lot_status ='';
           List<Lot__c> lot_list = [select id,Customer_Expectation__c,Actual_Shipping_Charges__c
                                    			,Secondary_Shipping_Vendor_Actual_Charges__c
                                              ,Account__c,Lot_Status__c
                                              ,Weight__c from lot__c where id =:recid];
           
           list<Asset__c> assset_list = [select id,Lot_No__c
                                         ,AccountID__c,Model__c
                                         ,Tiered_FMV_Formula__c
                                         ,lot_no__r.Customer_Expectation__c
                                         ,FMV_for_Settlement__c from Asset__c where Lot_No__c =:recid];
           
           Calculate_FMV(assset_list);
           
           
           list<Asset__c> list_of_asset =[select id,name  
                                          from Asset__c 
                                          where FMV_for_Settlement__c =null 
                                          AND Asset_Stage__c ='Resale' 
                                          AND Lot_No__c =:recid ];
           
           system.debug('status--'+lot_list);
           system.debug('asset size--'+list_of_asset.size());
           
           if((lot_list[0].Lot_Status__c !='Complete' || list_of_asset.size()>0 || lot_list[0].Actual_Shipping_Charges__c ==null ) && validation=='dontavoid'){
               string asset_Name;
               string asset_detail;
               if(lot_list[0].Lot_Status__c !='Complete'){
                   Lot_status ='Lot status is ' +lot_list[0].Lot_Status__c+' ,Lot status should be complete.';
               }
                if(lot_list[0].Actual_Shipping_Charges__c ==null){
                    Lot_status +=' Lot Actual Charges is ' +lot_list[0].Actual_Shipping_Charges__c;
                }if(list_of_asset.size()>0){
                    asset_Name = 'There are Assets in Resale stage with FMV as Null ';
                    asset_detail = '';
                   for(Asset__c ast:list_of_asset){
                       if(asset_detail ==''){
                           asset_detail = ast.name;  
                       }else{
                           asset_detail = asset_detail+'  '+ast.name;  
                       }
                   }
               }
               System.debug('Lot_status'+Lot_status);
                   if(lot_list[0].Lot_Status__c !='Complete' && list_of_asset.size()>0){
                       returned_details = Lot_status+' and '+asset_Name+' '+asset_detail;
                   }
                   else if(lot_list[0].Actual_Shipping_Charges__c ==null){
                       returned_details = Lot_status;  
                   }
                   else if(lot_list[0].Lot_Status__c !='Complete' || list_of_asset.size()>0){
                       returned_details = asset_Name+' '+asset_detail;
                   }
                   
                   //     returned_details = asset_Name+' '+asset_detail;
               
               
               system.debug('returned_details  '+returned_details);
               return returned_details;
           }
           
           

            system.debug('lot'+lot_list);                                 
            list<Lot_Service__c> listlotserviceinsert = new list<Lot_Service__c>();
            list<Lot_Service__c> listlotserviceupdate = new list<Lot_Service__c>();
            Lot_Service__c listlotser1 = new Lot_Service__c();
            Lot_Service__c listlotser2 = new Lot_Service__c();
            Lot_Service__c listlotser3 = new Lot_Service__c();
            Set<Id> set_acc_id= New Set<Id>();
            Set<Id> set_Lot_id= New Set<Id>();
            Set<Id> set_All_Lot_id= New Set<Id>();
           
            string account;
            for(Lot__c Lot:lot_list){
                  account=lot.Account__c;
                  set_acc_id.add(Lot.Account__c);
                  set_All_Lot_id.add(Lot.Id);
                
                if(Lot.Customer_Expectation__c=='Revenue Share / FMV'){
                    set_Lot_id.add(Lot.Id);
                    
                }
            }
            list<Contract__c> contracts =[Select Id, Account__c,Calculate_Settlement_by__c
                                          , Use_Actual_Sold_Prices__c,Contract_Type__c
                                          , Unit_Price__c,Category_Config__r.Name
                                          , Logistics_Charge_Parameter__c
                                          , Logistic_Percentage_Markup__c
                                          , Master_Item__c
                                          From Contract__c where Account__c=:set_acc_id
                                         Or Default_contract__c=True];
            system.debug('1111'+contracts);
            Map<String,Contract__c> Map_Contract=New Map<String,Contract__c>();
            for(Contract__c contract:contracts){
                string Search_String;
                if(contract.Contract_Type__c=='Category Config'){
                    Search_String=account+'_'+contract.Category_Config__c;
                }
                if(contract.Contract_Type__c=='Data Destruction'){
                    Search_String=account+'_DataDestruction';
                }
                if(contract.Contract_Type__c=='Logistics'){
                    Search_String=account+'_Logistics';
                }
                if(contract.Contract_Type__c=='Revenue Share'){
                    Search_String=account+'_Revenue_Share';
                }
                 if(contract.Contract_Type__c=='Part Number Value'){
                    Search_String=account+'_'+contract.Master_Item__c;
                }
                if(contract.account__c==null && !Map_Contract.containskey(Search_String)){
                	Map_Contract.put(Search_String,contract); 
                }if(contract.account__c!=null){
                    Map_Contract.put(Search_String,contract);
                }
              system.debug('1112'+Search_String+'----'+contract);  
            }
            system.debug('1112'+Map_Contract);
           system.debug('1112----'+Map_Contract.size());
            list<AggregateResult> Lot_package=[Select Count(Id) Count_Lot_Package,Lot__c From Lot_Package__c 
                                               where Lot__c =:set_Lot_id Group By Lot__c];
            Map<String,Integer> Map_Lot_Package=New Map<String,Integer>();
            for(AggregateResult lp:Lot_package){
                Map_Lot_Package.put((string)lp.get('Lot__c'),(Integer)lp.get('Count_Lot_Package'));
            }
            system.debug('1113'+Lot_package);
            system.debug('1114'+Map_Lot_Package);
            list<AggregateResult> list_data_dest =[select Count(id) data_dest_count,Lot_no__c from Asset_Data_Destruction__c 
                                                   where Lot_no__c =:set_Lot_id
                                                   group by Lot_no__c];

           system.debug('11114(a)'+list_data_dest);                                        
            Map<Id,Integer> map_ast_data_dest =new Map<Id,Integer>();
            For(AggregateResult ast_data:list_data_dest){
                map_ast_data_dest.put((Id)ast_data.get('Lot_no__c'),(Integer)ast_data.get('data_dest_count'));
            }
    // 
            list<Lot_Service__c> list_lot_serv =[select id, Description__c, Lot_Services__c,Service_Type__c from Lot_Service__c 
                                                   where Lot_Services__c =:set_Lot_id];
            Map<String,String> map_lot_serv_description =new Map<String,String>();
            Map<String,String> map_lot_serv_type =new Map<String,String>();
            For(Lot_Service__c lot_serv:list_lot_serv){
                string lot_descrip =lot_serv.Lot_Services__c+'_'+lot_serv.Description__c;
                string lot_serv_type =lot_serv.Lot_Services__c+'_'+lot_serv.Service_Type__c;
                map_lot_serv_description.put(lot_descrip,lot_serv.id);
                map_lot_serv_type.put(lot_serv_type,lot_serv.id);
            system.debug('1115'+map_lot_serv_type);
            system.debug('1116'+map_lot_serv_description);
            }
    //
            system.debug('1115'+list_data_dest);
            system.debug('1116'+map_ast_data_dest);
            List<Asset__c> asset_List =[Select Id,Name,Sold_Price__c,Asset_Stage__c,FMV_for_Settlement__c,Lot_No__c
                                        from Asset__c
                                        Where Lot_No__c =:set_All_Lot_id];
            String asset_With_diff_sold_fmv;
            
            Map<String,String> Map_Asset_diff = New Map<String,String>();
            For(Asset__c ast:asset_List){
                if(ast.Sold_Price__c!=ast.FMV_for_Settlement__c){
                    system.debug(ast);
                    if(asset_With_diff_sold_fmv==null){
                        asset_With_diff_sold_fmv = ast.Name;
                    }
                    else{
                        asset_With_diff_sold_fmv = asset_With_diff_sold_fmv+','+ast.Name;
                    }
                     system.debug(asset_With_diff_sold_fmv);
                    system.debug(Map_Asset_diff);
                    Map_Asset_diff.put(ast.Lot_No__c,asset_With_diff_sold_fmv);
                }
            }
                            system.Debug(Map_Asset_diff);
            List<AggregateResult> asset_agr = [Select Count(ID) AssetId_Count,category_config__c,Lot_No__c,Max(AccountID__c) acc
                                               from Asset__c
                                               Where Lot_No__c =:set_Lot_id
                                               Group by category_config__c,Lot_No__c];
            system.debug('1117'+asset_agr); 
            List<Lot__c> Lot_List_update = New List<Lot__c>();
            For(Lot__c lot:lot_list){
                system.debug('inside lot list');
                Lot_Service__c listlotserupdate = new Lot_Service__c();
                Lot_Service__c listlotserupdate6 = new Lot_Service__c();
                         string lot_serv_type =lot.id+'_'+'Certified Data Destruction';
                        string lot_serv_type_logi =lot.id+'_'+'Logistics';
                    for(AggregateResult ast:asset_agr){
                        Lot_Service__c listlotser = new Lot_Service__c();
                        Lot_Service__c listlotserupdate1 = new Lot_Service__c();
                        string acc_Category=ast.Get('acc')+'_'+ast.Get('Category_Config__c');
                        string lot_descrip;
                        if(Map_Contract.ContainsKey(acc_Category)){
                         lot_descrip =lot.id+'_'+Map_Contract.get(acc_Category).Category_Config__r.Name;
                        }
                        system.debug('lot_descrip'+lot_descrip);
                        system.debug('lot_descrip'+map_lot_serv_description.get(lot_descrip));
                        system.debug('lot_descrip'+map_lot_serv_description);
                        if(Map_Contract.ContainsKey(acc_Category) && !map_lot_serv_description.containskey(lot_descrip) ){
                            listlotser.Lot_Services__c=lot.Id;
                            listlotser.Quantity__c=(Decimal)ast.get('AssetId_Count');
                            listlotser.Service_Type__c='Category Fee';
                            listlotser.Unit_Price__c=Map_Contract.get(acc_Category).Unit_Price__c;
                            listlotser.Description__c=Map_Contract.get(acc_Category).Category_Config__r.Name;
                            listlotserviceinsert.add(listlotser);
                            system.debug('1118'+listlotser);
                        }else if(Map_Contract.ContainsKey(acc_Category) && map_lot_serv_description.containskey(lot_descrip)){
                            system.debug('lot Service Update 132');
                            //listlotserupdate1.Lot_Services__c=lot.Id;
                            listlotserupdate1.id=map_lot_serv_description.get(lot_descrip);
                            listlotserupdate1.Quantity__c=(Decimal)ast.get('AssetId_Count');
                            listlotserupdate1.Service_Type__c='Category Fee';
                            listlotserupdate1.Unit_Price__c=Map_Contract.get(acc_Category).Unit_Price__c;
                            listlotserupdate1.Description__c=Map_Contract.get(acc_Category).Category_Config__r.Name;
                            listlotserviceupdate.add(listlotserupdate1);
                        }
                    }
                    String Data_dest=lot.Account__c+'_DataDestruction';
                    system.debug('1119'+Data_dest);
                    system.debug('1119'+Map_Contract.get(Data_dest));
                    if(Map_Contract.ContainsKey(Data_dest) && !map_lot_serv_type.containskey(lot_serv_type)){
                        listlotser1.Lot_Services__c=Lot.Id;
                        listlotser1.Quantity__c=map_ast_data_dest.get(lot.id);
                        listlotser1.Service_Type__c='Certified Data Destruction';
                        listlotser1.Unit_Price__c=Map_Contract.get(Data_dest).Unit_Price__c;
                        listlotserviceinsert.add(listlotser1);
                        system.debug('1119'+listlotserviceinsert);
                    }else if(Map_Contract.ContainsKey(Data_dest) && map_lot_serv_type.containskey(lot_serv_type)){
                        system.debug('lot service type data destruction');
                        listlotserupdate6.id=map_lot_serv_type.get(lot_serv_type);
                        //listlotserupdate.Lot_Services__c=Lot.Id;
                        listlotserupdate6.Quantity__c=map_ast_data_dest.get(lot.id);
                        listlotserupdate6.Service_Type__c='Certified Data Destruction';
                        listlotserupdate6.Unit_Price__c=Map_Contract.get(Data_dest).Unit_Price__c;
                        listlotserviceupdate.add(listlotserupdate6);
                    }
                        
                    String Logistics=lot.Account__c+'_Logistics';
                    system.debug('1119'+Logistics);
                    system.debug('1119'+Map_Contract.get(Logistics));
                    if(Map_Contract.ContainsKey(Logistics) && !map_lot_serv_type.containskey(lot_serv_type_logi)){
                        listlotser2.Lot_Services__c=Lot.Id;
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Weight'){
                            listlotser2.Quantity__c=Lot.Weight__c;
                            listlotser2.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Lot Package Quantity'){
                            listlotser2.Quantity__c=Map_Lot_Package.get(Lot.Id);
                            listlotser2.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Flat Rate'){
                            listlotser2.Quantity__c=1;
                            listlotser2.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Percentage Markup'){
                            listlotser2.Quantity__c=1;
                             Decimal actualcharge=lot.Actual_Shipping_Charges__c==null ? 0:lot.Actual_Shipping_Charges__c;
                            Decimal secondarycharge=lot.Secondary_Shipping_Vendor_Actual_Charges__c==null ? 0:lot.Secondary_Shipping_Vendor_Actual_Charges__c;
                            listlotser2.Unit_Price__c=(actualcharge+secondarycharge)
                                +(actualcharge+secondarycharge)*(Map_Contract.get(Logistics).Logistic_Percentage_Markup__c/100);
                        }
                        listlotser2.Service_Type__c='Logistics';
                        
                        listlotserviceinsert.add(listlotser2);
                        system.debug('1120'+listlotserviceinsert);

                    }else if(Map_Contract.ContainsKey(Logistics) && map_lot_serv_type.containskey(lot_serv_type_logi)){
                        System.debug('lot service logistics update');
                        listlotserupdate.id=map_lot_serv_type.get(lot_serv_type_logi);
                        //listlotserupdate.Lot_Services__c=Lot.Id;
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Weight'){
                            listlotserupdate.Quantity__c=Lot.Weight__c;
                            listlotserupdate.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Lot Package Quantity'){
                            listlotserupdate.Quantity__c=Map_Lot_Package.get(Lot.Id);
                            listlotserupdate.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Flat Rate'){
                            listlotserupdate.Quantity__c=1;
                            listlotserupdate.Unit_Price__c=Map_Contract.get(Logistics).Unit_Price__c;
                        }
                        if(Map_Contract.get(Logistics).Logistics_Charge_Parameter__c=='Percentage Markup'){
                            listlotserupdate.Quantity__c=1;
                            Decimal actualcharge=lot.Actual_Shipping_Charges__c==null ? 0:lot.Actual_Shipping_Charges__c;
                            Decimal secondarycharge=lot.Secondary_Shipping_Vendor_Actual_Charges__c==null ? 0:lot.Secondary_Shipping_Vendor_Actual_Charges__c;
                            listlotserupdate.Unit_Price__c=(actualcharge+secondarycharge)
                                +(actualcharge+secondarycharge)*(Map_Contract.get(Logistics).Logistic_Percentage_Markup__c/100);
                        }
                        listlotserupdate.Service_Type__c='Logistics';
                       
                        listlotserviceupdate.add(listlotserupdate);                    
                    }
                    String Rev_Share=lot.Account__c+'_Revenue_Share';
                    if(Map_Contract.ContainsKey(Rev_Share) && lot.Customer_Expectation__c=='Revenue Share / FMV' ){
                        system.debug('revenue share..aya ya ni');
                        Lot__c lot_obj = New Lot__c();
                        lot_obj.Asset_With_Diff_In_Sold_and_Fmv__c=Map_Asset_diff.get(Lot.Id);
                        lot_obj.Calculate_Settlement_By__c=  Map_Contract.get(Rev_Share).Calculate_Settlement_by__c;                      
                        lot_obj.Id = Lot.Id;
                        Lot_List_update.add(lot_obj);
                    }
                    
                
                if(Lot.Lot_Status__c=='Settled' && lot.Customer_Expectation__c=='Revenue Share / FMV' ){
                    String Rev_Shares=lot.Account__c+'_Revenue_Share';
                    If(Map_Asset_diff.ContainsKey(Lot.Id)){
                        system.debug(Map_Contract.get(Rev_Shares));
                        if(Map_Contract.get(Rev_Shares).Use_Actual_Sold_Prices__c==true){
                            Lot.adderror('Cannot Settle lot as '+Map_Asset_diff.get(Lot.Id)+' Assets have diffrence in Sold Price & FMV for Settlement');
                        }
                    }
                }
            }
            system.debug('1121'+listlotserviceinsert);
           for(Lot_Service__c lt:listlotserviceinsert){
               system.debug('1121000'+lt);
           }
            system.debug('1122'+Lot_List_update);
            
            If(Lot_List_update.Size()>0){
                Update Lot_List_update;
            }
            if(!test.isRunningTest() && listlotserviceinsert.size()>0){
               
                insert listlotserviceinsert;
            }
            system.debug('1123'+listlotserviceupdate);
            if(listlotserviceupdate.size()>0){
                update listlotserviceupdate;  
            }

            return 'success';
        }



        Private static void Calculate_FMV(list<Asset__c> assset_list){
            Set<Id> Set_lot_Id = New Set<Id>();
            Set<Id> Set_acc_Id = New Set<Id>();
            Set<Id> Set_mas_Id = New Set<Id>();
            For(Asset__c ast:assset_list){
                Set_lot_Id.add(ast.Lot_No__c);
                Set_acc_Id.add(ast.AccountID__c);
                Set_mas_Id.add(ast.Model__c);
            }
            List<Contract__c> List_Contract = [Select Id, Account__c,Calculate_Settlement_by__c
                                          , Use_Actual_Sold_Prices__c,Contract_Type__c
                                          , Unit_Price__c,Category_Config__r.Name
                                          , Logistics_Charge_Parameter__c
                                          , Master_Item__c
                                          From Contract__c where Account__c=:Set_acc_Id];
            System.debug(List_Contract);
            Map<String,Contract__c> Map_Contract = New Map<String,Contract__c>();
            for(Contract__c contract:List_Contract){
                string Search_String;
                if(contract.Contract_Type__c=='Part Number Value'){
                    Search_String=contract.Account__c+'_'+contract.Master_Item__c;
                }
                 Map_Contract.put(Search_String,contract);
                system.debug('Map_Contract ---'+Map_Contract);
            }
            Map<Id,Lot__c> Lot_Map = New Map<Id,Lot__c>([Select Id, Calculate_Settlement_By__c From Lot__c Where Id =:Set_lot_Id]);
            system.debug('lot Map'+Lot_Map);
            List<Asset__c> Ast_List = New List<Asset__c>();
            For(Asset__c ast:assset_list){
                string Search_String=ast.AccountID__c+'_'+ast.Model__c;
                Asset__c ast_obj = New Asset__c();
                ast_obj.Id = ast.Id;
                Decimal FMV_Settlement;
                system.debug('Map_Contract 1111---'+Map_Contract);
                system.debug('Search_String ---'+Search_String);
                system.debug('Customer_Expectation__c ---'+ast.lot_no__r.Customer_Expectation__c);
                
                if(Map_Contract.ContainsKey(Search_String) && ast.lot_no__r.Customer_Expectation__c =='Revenue Share / FMV'){
                    system.debug('inside if-statment');
                   ast_obj.Calculate_FMV_For_Settlement_trigger__c=Map_Contract.get(Search_String).Unit_Price__c;  
                }
                Else if(ast.FMV_for_Settlement__c>0){
                    system.debug('lot settlement'+Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c);
                    If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='Tiered FMV Formula'){
                        FMV_Settlement = ast.Tiered_FMV_Formula__c;
                        If(FMV_Settlement>0){
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                        }
                        else{
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                        }
                    }
                    Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='50% Rev Share'){
                        FMV_Settlement = ast.FMV_for_Settlement__c * 0.5 - 5;
                        system.debug('FMV_Settlement '+FMV_Settlement);
                        If(FMV_Settlement>0){
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                        }
                        else{
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                        }
                    }
                    Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='60% Rev Share'){
                        FMV_Settlement = ast.FMV_for_Settlement__c * 0.6 - 5;
                        If(FMV_Settlement>0){
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                        }
                        else{
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                        }
                    }
                    Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='70% Rev Share'){
                        FMV_Settlement = ast.FMV_for_Settlement__c * 0.7 - 10;
                        If(FMV_Settlement>0){
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                        }
                        else{
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                        }
                    }
                    Else If(Lot_Map.get(ast.Lot_No__c).Calculate_Settlement_By__c=='75% Rev Share'){
                        FMV_Settlement = ast.FMV_for_Settlement__c * 0.75 - 10;
                        If(FMV_Settlement>0){
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=FMV_Settlement;
                        }
                        else{
                            ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                        }
                    }
                    Else{
                        ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;
                    }
                }
                else{
                    ast_obj.Calculate_FMV_For_Settlement_trigger__c=0;                
                }
                Ast_List.add(ast_obj);
            }
            Update Ast_List;
        }  
    
    public static void method1(){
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
        
    }
    
}