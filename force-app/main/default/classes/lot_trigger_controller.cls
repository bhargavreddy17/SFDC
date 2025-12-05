public class lot_trigger_controller {
    private static string Testing_and_data_destruction = system.label.Asset_Stage_Testing_And_Data_Destruction;
    public static Boolean skippartfortestclass = false;
    public static void beforeInsert(list<lot__c> new_list_lot, list<lot__c> old_list_lot
                                    , map<id,lot__c> new_map_lot, map<id,lot__c> old_map_lot)
    {
        update_brokered_lot_status_on_insert(new_list_lot);
        make_lot_contact_iscustomer(new_list_lot);
        use_default_customer_expectation(new_list_lot); 
        lot_value_when_received(new_list_lot);
        check_oppo_lot_association(new_list_lot);
        update_settlement_calculated_by_on_insert(new_list_lot);
        update_salesrep(new_list_lot);
        update_customerportal_account_contact(new_list_lot);
        update_lot_address(new_list_lot);
        last_update_razor(new_list_lot,old_map_lot,'Insert');
        check_contact_before_insert(new_list_lot);
        update_lot_AR_AP_contact(new_list_lot);
        updateLotFields(new_list_lot); //V3.0
        setShippingReferenceCheckbox(new_list_lot);//V4.0
        
    }
    
    public static void beforeupdate(list<lot__c> new_list_lot, list<lot__c> old_list_lot
                                    , map<id,lot__c> new_map_lot, map<id,lot__c> old_map_lot)
    {
        update_brokered_lot_status_on_update(new_map_lot, old_map_lot);
        update_settlement_calculated_by_on_update(new_list_lot,old_map_lot);
        lot_value_when_received(new_list_lot);
        check_oppo_lot_association(new_list_lot);
   //     Lot_financial_and_service_validation(new_list_lot,old_map_lot);
        update_lot_address(new_list_lot);
        update_lot_wfh(new_list_lot, old_map_lot);
        calculate_settle_by_freeze(new_list_lot, old_map_lot);
        check_contact_before_update(new_list_lot, old_map_lot);
        verify_settle_date(new_map_lot, old_map_lot); 
        SettlementAmount(new_map_lot, old_map_lot);
        lotfinancial_servicevendor_validation(new_list_lot, old_map_lot, new_map_lot); 
        send_email(new_list_lot, old_map_lot);
        revertBackStatus(new_list_lot,old_map_lot);
        update_salesrep(new_list_lot);
        last_update_razor(new_list_lot,old_map_lot,'Update');
        Update_lot_status_based_on_logistics_stage(new_list_lot, old_map_lot);
        setShippingReferenceCheckbox(new_list_lot);//V4.0
   //     update_lot_settlement_email(new_list_lot,old_map_lot);
   //     Lot_financial_and_srvice_validation(new_list_lot, old_map_lot);
        //      Lot_processing_centre_validation(new_list_lot);
        
    }
    
    public static void beforedelete(list<lot__c> new_list_lot, list<lot__c> old_list_lot
                                    , map<id,lot__c> new_map_lot, map<id,lot__c> old_map_lot)
    {
        stop_deletion_lot(old_list_lot);
        portalUpdateIntegration.sendDatatoPortal(old_list_lot[0].id,'Delete');
    }
    
    public static void afterInsert(list<lot__c> new_list_lot, list<lot__c> old_list_lot
                                   , map<id,lot__c> new_map_lot, map<id,lot__c> old_map_lot)
    {
        create_brokered_lotfinancial(new_list_lot);
        // update_quote_LineIteminsert(new_list_lot);
        update_lot_to_oppquotecalc(new_map_lot);
        Make_lot_Owner_account_Owner(new_list_lot);
        first_lot(new_list_lot,new_map_lot);
        new_lot_notification(new_list_lot);
        Lot_pickup_request_notification(new_list_lot);
        //  updateQoutes(new_list_lot);
        LotNumberExternal(new_list_lot);
        update_lot_last_created_on_account(new_list_lot);
        make_lot_owner_opp_owner(new_list_lot);
        lot_created_by_remote_rep(new_list_lot);
        update_open_lot_on_contact(new_list_lot);
        freight_charges_lotService_by_lb_n_flatrate(new_list_lot,old_map_lot);
        update_lot_in_opportunity(new_list_lot,old_map_lot,'Insert');
        UpdateLotsName(new_list_lot);
        
        if(!test.isRunningTest())
        {
            portalUpdateIntegration.sendDatatoPortal(new_list_lot[0].Id,'Insert');
        }
    }
    
    public static void afterUpdate(list<lot__c> new_list_lot, list<lot__c> old_list_lot
                                   , map<id,lot__c> new_map_lot, map<id,lot__c> old_map_lot)
    {
        update_lot_to_oppquotecalc(new_map_lot);
        Make_lot_Owner_account_Owner_on_update(new_list_lot,old_map_lot);
        buyout_offer_calculation(new_list_lot);
        lot_ser_Category_fee(new_list_lot,old_map_lot);
        make_lot_owner_opp_owner(new_list_lot);
        lot_received_email_alert(new_list_lot,old_map_lot);
        update_open_lot_on_contact(new_list_lot);
        update_lot_in_opportunity(new_list_lot,old_map_lot,'update');
        freight_charges_lotService_by_lb_n_flatrate(new_list_lot,old_map_lot);
        create_inhouse_lofinancial(new_list_lot,old_map_lot);
        add_lot_package(new_list_lot,old_list_lot);
        // updateQoutes(new_list_lot);
        CreateDataDestruction(new_map_lot,old_map_lot);
        createlotfinancialsplit(new_list_lot,old_map_lot);
        updateCalculateShare(new_list_lot,old_map_lot);
        // update_quote_LineItem(new_list_lot,old_map_lot);
        create_brokered_lotfinancial_on_update(new_list_lot,old_map_lot);
        update_lot_last_settled_on_account(new_list_lot,old_map_lot);
        submit_lot_approval(new_list_lot,old_map_lot);
        update_AR_AP_contact(new_list_lot,old_map_lot);
   //     get_invoice_mail(new_list_lot,old_map_lot);
   		 //generate_CSV(new_list_lot,old_map_lot); //V2.0
        if(!test.isRunningTest())
        {
            portalUpdateIntegration.sendDatatoPortal(new_list_lot[0].Id,'Update');
        }
    }
    //V4.0 Code Starts
    public static void setShippingReferenceCheckbox(List<Lot__c> lotList) {
        for (Lot__c record : lotList) {
            record.Shipping_Reference_Not_Empty__c = String.isNotBlank(record.Shipping_Reference__c);
        }
    }
    //V4.0 Code Ends
    public static void updateLotsName(List<Lot__c> lotList) {
        List<Lot__c> lotsToUpdate = new List<Lot__c>();                
        for (Lot__c lot : lotList) {
            // Check if LotsName__c is null and the lot is NOT a CM or RS lot
            if (String.isBlank(lot.LotsName__c) && !lot.Name.endsWith('CM') && !lot.Name.endsWith('RS')) {
                Lot__c updatedLot = new Lot__c(Id = lot.Id, LotsName__c = lot.Name);
                lotsToUpdate.add(updatedLot);
            }
        }        
        if (!lotsToUpdate.isEmpty()) {
            update lotsToUpdate;
        }
    }

    //V3.0 Code Starts
    public static void updateLotFields(List<Lot__c> lotList) {
        Set<Id> oppIds = new Set<Id>();
        Set<Id> accountIds = new Set<Id>();
        
        for (Lot__c lot : lotList) {
            if (lot.Opportunity__c != null) {
                oppIds.add(lot.Opportunity__c);
            }
            if (lot.Account__c != null) {
                accountIds.add(lot.Account__c);
            }
        }
        
        Map<Id, Opportunity> oppMap = oppIds.isEmpty() ? new Map<Id, Opportunity>() :
        new Map<Id, Opportunity>([SELECT Id, Processing_Center__c, StageName FROM Opportunity WHERE Id IN :oppIds]);
        Map<Id, Account> accountMap = accountIds.isEmpty() ? new Map<Id, Account>() :
        new Map<Id, Account>([SELECT Id, Invoice_Email_Recipient__c FROM Account WHERE Id IN :accountIds]);
        
        for (Lot__c lot : lotList) {
            if (lot.Opportunity__c != null && oppMap.containsKey(lot.Opportunity__c)) {
                Opportunity opp = oppMap.get(lot.Opportunity__c);
                if (opp.StageName == 'Closed Won') {
                    lot.Processing_Center__c = opp.Processing_Center__c;
                }
            }
            
            if (lot.Account__c != null && accountMap.containsKey(lot.Account__c)) {
                lot.Invoice_Email_Recipient__c = accountMap.get(lot.Account__c).Invoice_Email_Recipient__c;
            }
        }
    }
    //V3.0 code ends
    //V2.0 Code Starts
   /* public static void generate_CSV(List<lot__c> lotlist, Map<Id, Lot__c> oldLotMap){
            list<Lot__c> settledLots = new list<Lot__c>();
            for (Lot__c lot : lotlist) {                
                // Check if status is updated to 'Settled'
                if ((lot.Lot_Status__c=='Settled' && oldLotMap.get(lot.Id).Lot_Status__c != 'Settled') && (lot.Account_Name__c == 'Core and Main') && (lot.PO_No__c != null) && (lot.Shipping_Reference__c != null)) {					
                    	settledLots.add(lot);
                }
            }
			 // Call the CSV generation method if there are settled lots
    			if (!settledLots.isEmpty()) {
        			CSVGenerator.downloadCSV(settledLots);
    			}			
              
    } */
    //V2.0 code ends
    public static void stop_deletion_lot(List<lot__c> lotlist)
    {
        id object_id;
        try{ 
            Set<Id> lotID = new Set<Id>();
            Map<Id, Lot__c> LotObj = new Map<Id, Lot__c>();  
            Map<Id, integer> LotpkgCount = new Map<Id, integer>();  
            Map<Id, integer> AssetCount = new Map<Id, integer>(); 
            
            for(lot__c lot : lotlist){
                lotID.add(lot.id);  
            }
            
            list<Lot_Package__c > lObjs = [Select Id , Name , Lot__c  from Lot_Package__c where
                                           Lot__c In :lotID LIMIT 50000];  
            
            List<AggregateResult>  agrObjs = [select Lot__c, count(Id) packageNo from Lot_Package__c where
                                              Lot__c In :lotID group By Lot__c  LIMIT 50000]; 
            
            for(AggregateResult agrObj : agrObjs){
                LotpkgCount.put((Id) agrObj.get('Lot__c'), (integer) agrObj.get('packageNo')); 
            }
            
            List<AggregateResult>  agrObjs2 = [select Lot_No__c, count(Id) AssetNo from Asset__c where
                                               Lot_No__c In :lotID group By Lot_No__c LIMIT 50000 ]; 
            
            for(AggregateResult agrObj2 : agrObjs2)
            {
                AssetCount.put((Id) agrObj2.get('Lot_No__c'), (integer) agrObj2.get('AssetNo')); 
            }
            
            for(lot__c current_lot : lotlist){
                object_id = current_lot.id;
                if(current_lot.isWFHLot__c == False)
                {
                    if(current_lot.Lot_Status__c=='Received')
                    {
                        current_lot.adderror('Cannot Delete as status is received');
                    }
                    if(LotpkgCount.get(current_lot.id)>0)
                    {
                        current_lot.adderror('Cannot Delete, as Lot Package is associated ');   
                    }
                    if(AssetCount.get(current_lot.id)>0)
                    { 
                        current_lot.adderror('Cannot Delete, as Assets may be associated ');   
                    }            
                }         
            } 
        }
        catch(Exception ex)
        {
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.stop_deletion_lot',object_id);             
        }
    }
    
    public static void update_lot_to_oppquotecalc(Map<Id, lot__c>  lotNewMap)
    {
        id object_id;
        try
        {
            List<Quote_Calculation__c> lstoppQuoteCalcUpdate = New List<Quote_Calculation__c>();
            
            List<Id> oppIds = new List<Id>(); 
            
            for(ID lotObjId : lotNewMap.keySet()){
                if(lotNewMap.get(lotObjId).Opportunity__c!=null){
                    oppIds.add(lotNewMap.get(lotObjId).Opportunity__c); 
                }
            }
            List<Quote_Calculation__c> lstoppQuoteCalc =new list<Quote_Calculation__c>();
            if(!oppIds.isEmpty()){
                lstoppQuoteCalc = [select id, name,Opportunity__c, Lot__c
                                   from Quote_Calculation__c 
                                   Where Opportunity__c IN : oppIds
                                   AND Lot__c =null
                                   LIMIT 50000];
            }
            for(ID lotObjId : lotNewMap.keySet())
            {  
                If(lotNewMap.get(lotObjId).Opportunity__c!=null)
                {   
                    for(Quote_Calculation__c OppQuoteCalcs :lstoppQuoteCalc)
                    {
                        if(OppQuoteCalcs.Opportunity__c ==lotNewMap.get(lotObjId).Opportunity__c){
                            object_id = OppQuoteCalcs.id;
                            Quote_Calculation__c OppQuoteCalc = new  Quote_Calculation__c();
                            OppQuoteCalc.Id = OppQuoteCalcs.id;
                            OppQuoteCalc.Lot__c = lotNewMap.get(lotObjId).Id;
                            lstoppQuoteCalcUpdate.add(OppQuoteCalc) ;
                        }
                    }
                }
            }
            Update lstoppQuoteCalcUpdate;
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_lot_to_oppquotecalc',object_id);             
        }
    }
    
    Public static void  add_lot_package(list<Lot__c> lotlistNew,list<Lot__c> lotlistOld )
    {
        id object_id;
        try{
            Decimal Quantatity;
            Map<Id, String> OldMapdata = new Map<Id, String>();
            
            for(lot__c lott : lotlistOld){
                OldMapdata.put(lott.Id, lott.Lot_Status__c);
            }
            
            List<Lot_Package__c> LPlist = new List<Lot_Package__c>();
            for(Lot__c lot :lotlistNew){
                if(lot.Quantity__c != Null && lot.Lot_Status__c=='Received'
                   && OldMapdata.get(lot.Id) !='Received')
                {
                    Quantatity=lot.Quantity__c;
                }  
            }
            if(Quantatity != null){
                for(Lot__c current_lot : lotlistNew)
                {
                    object_id = current_lot.id;
                    for(Integer i=0;i<Quantatity ;i++)
                    {
                        Lot_Package__c  LP = new Lot_Package__c (Lot__c  =current_lot.Id);
                        LPlist.add(LP);
                    }
                }
                //     insert LPlist;   // for multiple lot receive   
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.add_lot_package',object_id);  
        }
    } 
    
    public static void verify_settle_date(Map<Id, lot__c>  lotNewMap, Map<Id, lot__c>  lotOldMap ){
        id object_id;
        try{ 
            for(ID lotObjId : lotNewMap.keySet()){
                object_id = lotObjId;
                Lot__c lotObject = New Lot__c();
                lotObject = lotNewMap.get(lotObjId);
                If(lotNewMap.get(lotObjId).isSettled__c != lotOldMap.get(lotObjId).isSettled__c){
                    if(lotNewMap.get(lotObjId).isSettled__c == true && lotNewMap.get(lotObjId).Settled_Freeze__c==false){
                        lotObject.Settled_Freeze__c=true;
                        lotObject.Settled_Freeze_Date__c=System.now();
                    }
                    if(lotNewMap.get(lotObjId).isSettled__c == true){
                        lotObject.Settled_Datee__c = System.now();
                    }
                    else{
                        lotObject.Settled_Datee__c = null;
                    }                }
                If(lotNewMap.get(lotObjId).Lot_Status__c != lotOldMap.get(lotObjId).Lot_Status__c && lotNewMap.get(lotObjId).Lot_Status__c=='Settled'){
                    
                    lotObject.Settled_Freeze__c=true;
                    lotObject.isSettled__c = true;
                    
                }
                If(lotNewMap.get(lotObjId).Lot_Status__c != lotOldMap.get(lotObjId).Lot_Status__c && lotNewMap.get(lotObjId).Lot_Status__c=='Complete'){
                    
                    lotObject.Completed_Date__c =System.Today();
                }
            }
        } catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.verify_settle_date',object_id);     
        }
    }
    
    public static void lotfinancial_servicevendor_validation(list<lot__c>  lotlist, Map<Id, lot__c>  lotOldMap, Map<Id, lot__c>  lotNewMap ){
        id object_id;
        try{ 
            Set<Id> setOfLotId = new Set<Id>();
            for (lot__c lot : lotlist) 
            {
                if(lot.Service_Vendor__c != lotOldMap.get(lot.id).Service_Vendor__c && lot.isWFHLot__c==false ) 
                {
                    setOfLotId.add(lot.id);
                } 
            }
            List<Lot_Financial__c> lstLotFinancial =new list<Lot_Financial__c>();
            if(!setOfLotId.isEmpty()){
                lstLotFinancial = [select id, Account__c, Lot_No__c from Lot_Financial__c 
                                   where Lot_No__c IN : setOfLotId];   
            }
            if(!lstLotFinancial.isEmpty()){
                for(Lot_Financial__c lfObj:lstLotFinancial ){
                    lotNewMap.get(lfObj.Lot_No__c).addError('Cannot change service vendor which has existing Lot Financial');                  
                }
            }
        }         
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.lotfinancial_servicevendor_validation',object_id);              
        }
    }
    
    public static void update_lot_address(List<lot__c> lotList){
        id object_id;
        try{     
            set<id> set_lot =new set<id>();
            for(lot__c lot :lotList){          
                if(Lot.RecordTypeName__c =='In-house' && Lot.Ship_Address__c==null){
                    set_lot.add(Lot.id);
                }
            }
            Location__c locList =new Location__c(); 
            if(!set_lot.isEmpty()){
                locList = [select Id ,Default_Shipping__c ,  name from Location__c 
                           where Default_Shipping__c  = true limit 1];
            }
            for(lot__c lot :lotList){          
                if(Lot.RecordTypeName__c =='In-house' && Lot.Ship_Address__c==null){
                    if(String.isNotEmpty(locList.Id)){
                        lot.Ship_Address__c =locList.Id;
                    }
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_lot_address',object_id);             
        }
    }
    
    public static void create_brokered_lotfinancial(list<lot__c> lotlist){
        id object_id;
        try{ 
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
            List<lot__c> updateLotToSettled= new List<lot__c>();
            for(lot__c lotData : lotlist ){
                if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered')){
                    if(lotData.Actual_Shipping_Charges__c != null && lotData.Actual_Shipping_Charges__c > 0 ){
                        { 
                            lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                        }
                    }
                    if(lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != 0  ){
                        {
                            //   lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));
                        }
                    }
                    if(lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0){
                        {
                            //  lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                        }
                    }
                    if(lotData.Actual_Price_to_Downstream__c != null && lotData.Actual_Price_to_Downstream__c != 0){
                        {
                            //  lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                        }
                    }
                }
            }
            if(lotFinancialOnCreation.size()> 0){
                database.upsert(lotFinancialOnCreation);
                list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
                listFinancialItem = create_lotfinancial_item(lotFinancialOnCreation,new Map<Id,Lot__c>(lotlist));
                database.insert(listFinancialItem);
            }
            
            if(!updateLotToSettled.isEmpty()){
                update updateLotToSettled;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.create_brokered_lotfinancial',object_id);               
        }
    }
    
    public static void create_brokered_lotfinancial_on_update(list<lot__c> lotlist,map<id,lot__c> old_map_of_lot){
        id object_id;
        try{ 
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
            List<lot__c> updateLotToSettled= new List<lot__c>();
            for(lot__c lotData : lotlist ){
                if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered')){
                    if(lotData.Actual_Shipping_Charges__c != null && lotData.Actual_Shipping_Charges__c > 0 
                       && lotData.Actual_Shipping_Charges__c != old_map_of_lot.get(lotData.id).Actual_Shipping_Charges__c ){
                           { 
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' && old_map_of_lot.get(lotData.id).Lot_Status__c != lotData.Lot_Status__c)&&
                       lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != 0  
                       ||(lotData.Lot_Status__c == 'Settled' &&  lotData.Secondary_Shipping_Vendor_Actual_Charges__c != old_map_of_lot.get(lotData.id).Secondary_Shipping_Vendor_Actual_Charges__c  )){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' && old_map_of_lot.get(lotData.id).Lot_Status__c != lotData.Lot_Status__c)&&
                       lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0  
                       || (lotData.Lot_Status__c == 'Settled' &&  lotData.New_Settlement_Amount__c != old_map_of_lot.get(lotData.id).New_Settlement_Amount__c) ){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' && old_map_of_lot.get(lotData.id).Lot_Status__c != lotData.Lot_Status__c)&&
                       lotData.Actual_Price_to_Downstream__c != null && lotData.Actual_Price_to_Downstream__c != 0 
                       || (lotData.Lot_Status__c == 'Settled' && lotData.Actual_Price_to_Downstream__c != old_map_of_lot.get(lotData.id).Actual_Price_to_Downstream__c)){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                           }
                       }
                }
            }
            if(lotFinancialOnCreation.size()> 0){
                database.upsert(lotFinancialOnCreation);
                list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
                listFinancialItem = create_lotfinancial_item(lotFinancialOnCreation,new Map<Id,Lot__c>(lotlist));
                database.insert(listFinancialItem);
            }
            
            if(!updateLotToSettled.isEmpty()){
                update updateLotToSettled;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.create_brokered_lotfinancial_on_update',object_id);               
        }
    }
    
    public static void create_inhouse_lofinancial(list<lot__c> lotlist,Map<id,lot__c> lotlistOldMap){
        id object_id;
        try{
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
            List<lot__c> updateLotToSettled= new List<lot__c>();
            List<lot__c> makeplaceholderfalse= new List<lot__c>();
            for(lot__c lotData : lotlist )
            { 
                if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('In-house'))
                {
                    if(lotData.Actual_Shipping_Charges__c != null  
                       && lotData.Actual_Shipping_Charges__c != lotlistOldMap.get(lotData.id).Actual_Shipping_Charges__c  ){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' && lotlistOldMap.get(lotData.id).Lot_Status__c != lotData.Lot_Status__c) 
                       && ((lotdata.Buyout_Offer__c != 0 && lotdata.Buyout_Offer__c != null) || (lotdata.Total_Acquisition_Cost_RO__c != 0 && lotdata.Total_Acquisition_Cost_RO__c != null))){
                           {
                               if(lotdata.Buyout_Offer__c != 0 && lotdata.Buyout_Offer__c != null){
                                   lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Buyout Offer',lotData.Account__c));    
                               }
                               else if(lotdata.Total_Acquisition_Cost_RO__c != 0 
                                       && lotdata.Total_Acquisition_Cost_RO__c != null){
                                           lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Total Acquisition Cost',lotData.Account__c));    
                                       }
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' 
                        && lotlistOldMap.get(lotData.id).Lot_Status__c != lotData.Lot_Status__c)
                       && (lotdata.Lot_Services_Total__c != 0 && lotdata.Lot_Services_Total__c != null))  
                        
                    {
                        lotFinancialOnCreation.add(create_lotfinancial(lotData,'Sales Order','Lot Services Total'
                                                                       , lotData.Account__c));
                    }
                    
                    if(lotData.Additional_Service_Cost__c != null  
                       && lotData.Service_Vendor__c !=null
                       && (lotData.Additional_Service_Cost__c != lotlistOldMap.get(lotData.id).Additional_Service_Cost__c 
                           || lotData.Service_Vendor__c != lotlistOldMap.get(lotData.id).Service_Vendor__c)
                      ){
                          {
                              lotFinancialOnCreation.add(create_lotfinancial(lotData
                                                                             , 'Purchase Order'
                                                                             , 'Shipping Vendor'
                                                                             , lotData.Service_Vendor__c));
                          }
                      }
                    if(lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  
                       && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != lotlistOldMap.get(lotData.id).Secondary_Shipping_Vendor_Actual_Charges__c  ){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));             
                           }
                       }
                    if((lotData.Is_Placeholder__c ==true && lotData.isSettled__c ==false && lotData.New_Settlement_Amount__c != 0 && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c) ||
                       (lotData.Is_Placeholder__c ==true && lotData.Is_Placeholder__c != lotlistOldMap.get(lotData.id).Is_Placeholder__c && lotData.New_Settlement_Amount__c != 0 )
                      ){ 
                          {
                              //   lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); Seni 526 -Rework (Call-Suggested by justin) 
                          }
                      }
                    
                    if((lotData.isSettled__c ==true && lotData.New_Settlement_Amount__c != 0 
                        && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c)){ 
                            {
                                //    lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); Seni 526 -Rework (Call-Suggested by justin)
                            }
                        }
                    else if((lotData.isSettled__c ==true && lotData.New_Settlement_Amount__c != 0 
                             && lotData.isSettled__c != lotlistOldMap.get(lotData.id).isSettled__c)){ 
                                 {
                                     //   lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                                     if(lotData.Is_Placeholder__c){
                                         lot__c l= new lot__c();
                                         l.id= lotData.Id;
                                         l.Is_Placeholder__c= false;
                                         makeplaceholderfalse.add(l);
                                     }
                                 }
                                 
                             }
                }
                else if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered') )
                {
                    if(lotData.Actual_Shipping_Charges__c != null && lotData.Actual_Shipping_Charges__c > 0 
                       && lotData.Actual_Shipping_Charges__c != lotlistOldMap.get(lotData.id).Actual_Shipping_Charges__c )
                    {
                        {
                            lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));  
                        }
                    }
                    if((lotData.Lot_Status__c == 'Settled' )&&
                       lotData.Service_Vendor__c != null && lotData.Additional_Service_Cost__c >0 
                       &&  lotData.Additional_Service_Cost__c != lotlistOldMap.get(lotData.id).Additional_Service_Cost__c 
                       && lotData.Internal_Service_Cost__c == false)
                    {
                        lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Service_Vendor__c));
                    }
                    if((lotData.Lot_Status__c == 'Settled' )&&
                       lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  
                       && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != lotlistOldMap.get(lotData.id).Secondary_Shipping_Vendor_Actual_Charges__c  ){
                           {
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c)); 
                           }
                       }
                    
                    if((lotData.Lot_Status__c == 'Settled' )&&
                       lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0  
                       && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c){
                           {
                               
                               lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.New_Settlement_Amount__c > 0 
                                                                              ? 'Purchase Order': 'Sales Order','Upstream'
                                                                              , lotData.Account__c));     
                           }
                       }
                    if((lotData.Lot_Status__c == 'Settled' )&&
                       lotData.Actual_Price_to_Downstream__c != null  
                       && lotData.Actual_Price_to_Downstream__c != lotlistOldMap.get(lotData.id).Actual_Price_to_Downstream__c )
                    {
                        {
                            system.debug('at 546, actual price to downstream');
                            lotFinancialOnCreation.add(create_lotfinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 
                                                                           ?  'Sales Order': 'Purchase Order','Downstream'
                                                                           , lotData.Ship_To__c));
                        }
                    }
                }
            }
            
            if(lotFinancialOnCreation.size() > 0){
   
                database.upsert(lotFinancialOnCreation);
                list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
                listFinancialItem= create_lotfinancial_item(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
                database.insert(listFinancialItem);
            }
            
            if(makeplaceholderfalse.size()> 0){
                update makeplaceholderfalse;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.create_inhouse_lofinancial',object_id);               
        }
    }
    private static Lot_Financial__c create_lotfinancial(lot__c lotData,String lotFinancialType
                                                        , String adjustMentTo,Id accountId)
    {
        id object_id;
        Lot_Financial__c LF = New Lot_Financial__c();
        try{        
            List<Lot_Financial__c> lotFinancialExisting= new List<Lot_Financial__c>();
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            lotFinancialExisting= [Select id, LotAdjustmentTo__c from Lot_Financial__c 
                                   where  Lot_No__c =:  lotData.id 
                                   and LotAdjustmentTo__c =: adjustMentTo and Account__c= : accountId limit 1];
            
            LF.Lot_No__c= lotData.Id;
            if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered'))
            {   
                DateTime dT = System.now();
                Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
                
                LF.LF_Date__c = lotData.Posted_Date__c;
                LF.Posted_Date__c = myDate; 
            }
            else
            {
                LF.LF_Date__c = lotData.Pickup_Date__c; 
            }
            LF.Type__c = lotFinancialType;
            LF.Account__c = accountId;
            LF.PO_No__c =  lotData.PO_No__c;
            LF.Type_of_Lot__c  = rt_map.get(lotData.recordTypeID).getName();
            LF.LotAdjustmentTo__c = adjustMentTo;
            if(lotData.Is_Placeholder__c==true){
                LF.Is_Placeholder__c=true;
            }
            if(lotFinancialExisting.size()> 0){
                LF.id= lotFinancialExisting[0].id;
                if(lotData.Is_Placeholder__c==true){
                    LF.Is_Placeholder__c=true;
                } 
                else{
                    LF.Is_Updated__c=true;
                }
                if(lotData.Is_Placeholder__c==true && lotData.isSettled__c==true){
                    LF.Is_Updated__c=true;
                    LF.Is_Placeholder__c=false;
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.create_lotfinancial',object_id);              
        }
        return LF;
    }
    
    private static list<Lot_Financial_Item__c> create_lotfinancial_item(List<Lot_Financial__c> allFinancialLot
                                                                        , Map<id,lot__c> lotData)
    {
        id object_id;
        list<Lot_Financial_Item__c> financialItemList= new list<Lot_Financial_Item__c>();
        
        try{        
            list<Lot_Financial_Item__c> existingFinancialItem= new list<Lot_Financial_Item__c>();
            existingFinancialItem= [Select id,Lot_Financial__c from Lot_Financial_Item__c
                                    where Lot_Financial__c in : allFinancialLot ];
            
            delete existingFinancialItem;
            
            for(Lot_Financial__c lotfindata: allFinancialLot){
                Lot_Financial_Item__c financialItem = new Lot_Financial_Item__c();
                financialItem.Lot_Financial__c = lotfindata.Id ;
                financialItem.Quantity__c = 1;
                financialItem.Lot_Services__c = 'Lot Commercial - '+ lotfindata.LotAdjustmentTo__c ;
                if(lotfindata.LotAdjustmentTo__c == 'Upstream'){             
                    financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c > 0 ? lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c : (lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c)*-1;  
                }else if(lotfindata.LotAdjustmentTo__c == 'Shipping Vendor'){
                    if(lotdata.get(lotfindata.Lot_No__c).Actual_Shipping_Charges__c != 0 && lotData.get(lotfindata.Lot_No__c).Shipping_Vendor__c ==lotfindata.Account__c ){
                        
                        financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Actual_Shipping_Charges__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Actual_Shipping_Charges__c : lotdata.get(lotfindata.Lot_No__c).Actual_Shipping_Charges__c * -1;
                    }
                    if(lotdata.get(lotfindata.Lot_No__c).Secondary_Shipping_Vendor_Actual_Charges__c != 0 && lotData.get(lotfindata.Lot_No__c).Secondary_Shipping_Vendor__c ==lotfindata.Account__c){
                        financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Secondary_Shipping_Vendor_Actual_Charges__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Secondary_Shipping_Vendor_Actual_Charges__c : lotdata.get(lotfindata.Lot_No__c).Secondary_Shipping_Vendor_Actual_Charges__c * -1;
                    }
                    
                    if(lotdata.get(lotfindata.Lot_No__c).Additional_Service_Cost__c > 0 && lotData.get(lotfindata.Lot_No__c).Service_Vendor__c ==lotfindata.Account__c)
                    {
                        financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Additional_Service_Cost__c ;
                    }
                    
                    
                }else if(lotfindata.LotAdjustmentTo__c == 'Downstream'){
                    financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c : lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c * -1;
                }else if(lotfindata.LotAdjustmentTo__c == 'Buyout Offer'){
                    financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Buyout_Offer__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Buyout_Offer__c : lotdata.get(lotfindata.Lot_No__c).Buyout_Offer__c * -1;
                }else if(lotfindata.LotAdjustmentTo__c == 'Total Acquisition Cost'){
                    financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Total_Acquisition_Cost_RO__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Total_Acquisition_Cost_RO__c : lotdata.get(lotfindata.Lot_No__c).Total_Acquisition_Cost_RO__c * -1;
                }else if(lotfindata.LotAdjustmentTo__c == 'Lot Services Total'){
                    financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Lot_Services_Total__c > 0 ? lotdata.get(lotfindata.Lot_No__c).Lot_Services_Total__c : lotdata.get(lotfindata.Lot_No__c).Lot_Services_Total__c * -1;
                }
                financialItemList.add(financialItem);
            }
            
            
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.create_lotfinancial_item',object_id);             
            
        }
        return financialItemList;
    }
    
    public static void createlotfinancialsplit(list<lot__c> lotlist,Map<id,lot__c> lotlistOldMap){
        id object_id;
        try {        
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
            List<lot__c> updateLotToSettled= new List<lot__c>();
            List<lot__c> makeplaceholderfalse= new List<lot__c>();
            for(lot__c lotData : lotlist ){
                if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('In-house'))
                    
                {
                    if(
                        (lotData.Is_Placeholder__c ==true 
                         && lotData.isSettled__c ==false 
                         && lotData.Settlement_Amount_Split__c != 0
                         && lotData.Settlement_Amount_Split__c != NULL
                         && lotData.Settlement_Amount_Split__c != lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c) 
                        ||
                        (lotData.Is_Placeholder__c ==true 
                         && lotData.Is_Placeholder__c != lotlistOldMap.get(lotData.id).Is_Placeholder__c 
                         && lotData.Settlement_Amount_Split__c != 0
                         && lotData.Settlement_Amount_Split__c != NULL
                        ) 
                    ){
                        
                        lotFinancialOnCreation.add(
                            createLotFinancialsplit(lotData,lotData.New_Settlement_Amount__c > 0 
                                                    ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                        
                        lotFinancialOnCreation.add(
                            createLotFinancialsplit(lotData,lotData.Settlement_Amount_Split__c > 0 
                                                    ? 'Purchase Order': 'Sales Order','Upstream - Split Amount',lotData.Account__c));
                        if(lotData.Is_Placeholder__c){
                            lot__c l= new lot__c();
                            l.id= lotData.Id;
                            l.Is_Placeholder__c= false;
                            makeplaceholderfalse.add(l);
                        }
                    }
                    if((lotData.isSettled__c ==true 
                        && lotData.Settlement_Amount_Split__c != 0 
                        && lotData.Settlement_Amount_Split__c != NULL
                        && lotData.Settlement_Amount_Split__c != lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c)){ 
                            
                            { 
                                {
                                    lotFinancialOnCreation.add(
                                        createLotFinancialsplit(lotData,lotData.New_Settlement_Amount__c > 0 
                                                                ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                                    
                                    lotFinancialOnCreation.add(
                                        createLotFinancialsplit(lotData,lotData.Settlement_Amount_Split__c > 0 
                                                                ? 'Purchase Order': 'Sales Order','Upstream - Split Amount',lotData.Account__c));
                                }
                            }
                        }
                    else if((lotData.isSettled__c ==true 
                             && lotData.Settlement_Amount_Split__c != 0
                             && lotData.Settlement_Amount_Split__c != NULL
                             && lotData.isSettled__c != lotlistOldMap.get(lotData.id).isSettled__c))
                        
                    { 
                        {
                            lotFinancialOnCreation.add(
                                createLotFinancialsplit(lotData,lotData.New_Settlement_Amount__c > 0 
                                                        ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                            
                            
                            lotFinancialOnCreation.add(
                                createLotFinancialsplit(lotData,lotData.Settlement_Amount_Split__c > 0 
                                                        ? 'Purchase Order': 'Sales Order','Upstream - Split Amount',lotData.Account__c));
                            
                            
                            
                        }
                    }
                }
                
                if(((lotData.Settlement_Amount_Split__c == 0 
                     || lotData.Settlement_Amount_Split__c == NULL)
                    && lotData.Settlement_Amount_Split__c != lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c
                    && lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c != 0 
                    && lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c != NULL)){ 
                        lotFinancialOnCreation.add(
                            createLotFinancialsplit(lotData,lotData.New_Settlement_Amount__c > 0 
                                                    ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                        
                        lotFinancialOnCreation.add(
                            createLotFinancialsplit(lotData,lotData.Settlement_Amount_Split__c > 0 
                                                    ? 'Purchase Order': 'Sales Order','Upstream - Split Amount',lotData.Account__c));
                    }
            }
            
            if(lotFinancialOnCreation.size()> 0){ 
                
                database.upsert(lotFinancialOnCreation,true);
                list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
                listFinancialItem= createFinancialIteamsplit(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
                database.insert(listFinancialItem);
                
            }
            if(makeplaceholderfalse.size()> 0){
                update makeplaceholderfalse;
            } 
            
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.createlotfinancialsplit',object_id);             
            
        }
    }
    
    private static Lot_Financial__c createLotFinancialsplit(
        lot__c lotData, 
        String lotFinancialType, 
        String adjustMentTo,
        Id accountId){
            id object_id;
            Lot_Financial__c LF = New Lot_Financial__c();
            
            try{            
                List<Lot_Financial__c> lotFinancialExisting= new List<Lot_Financial__c>();
                Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
                lotFinancialExisting= [Select id, LotAdjustmentTo__c from Lot_Financial__c 
                                       where  Lot_No__c =:  lotData.id 
                                       and LotAdjustmentTo__c =: adjustMentTo and Account__c= : accountId limit 1];
                
                
                LF.Lot_No__c = lotData.Id; 
                LF.LF_Date__c = lotData.Pickup_Date__c;
                LF.Type__c = lotFinancialType;
                LF.Account__c = accountId;
                LF.PO_No__c =  lotData.PO_No__c;
                LF.Type_of_Lot__c  = rt_map.get(lotData.recordTypeID).getName();
                LF.LotAdjustmentTo__c = adjustMentTo;
                
                if(lotData.Is_Placeholder__c==true){
                    LF.Is_Placeholder__c=true;
                }
                if(lotFinancialExisting.size()> 0){
                    LF.id= lotFinancialExisting[0].id;
                    if(lotData.Is_Placeholder__c==true){
                        LF.Is_Placeholder__c=true;
                    } 
                    else{
                        LF.Is_Updated__c=true;
                    }
                    if(lotData.Is_Placeholder__c==true && lotData.isSettled__c==true){
                        LF.Is_Updated__c=true;
                        LF.Is_Placeholder__c=false;       
                    }    
                } 
                
            }
            catch(Exception ex){
                error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.createLotFinancialsplit',object_id);             
                
            }
            return LF;
        }
    
    @testvisible
    private static list<Lot_Financial_Item__c> createFinancialIteamsplit(List<Lot_Financial__c> allFinancialLot,Map<id,lot__c> lotData){  
        list<Lot_Financial_Item__c> existingFinancialItem= new list<Lot_Financial_Item__c>();
        existingFinancialItem= [Select id,Lot_Financial__c from Lot_Financial_Item__c
                                where Lot_Financial__c in : allFinancialLot ];
        
        delete existingFinancialItem;
        
        Decimal SplitValue = 0;
        
        list<Lot_Financial_Item__c> financialItemList= new list<Lot_Financial_Item__c>();
        for(Lot_Financial__c lotfindata: allFinancialLot){
            Lot_Financial_Item__c financialItem = new Lot_Financial_Item__c();
            if(lotdata.get(lotfindata.Lot_No__c).Settlement_Amount_Split__c!=null){
                SplitValue = lotdata.get(lotfindata.Lot_No__c).Settlement_Amount_Split__c;
            }
            else{
                SplitValue = 0;
            }
            financialItem.Lot_Financial__c = lotfindata.Id ;
            financialItem.Quantity__c = 1;
            financialItem.Lot_Services__c = 'Lot Commercial - '+ lotfindata.LotAdjustmentTo__c; //+ ' - Amount Split';
            //if(lotdata.get(lotfindata.Lot_No__c).Settlement_Amount_Split__c!=null){
            if(lotfindata.LotAdjustmentTo__c == 'Upstream' ){ 
                financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c > 0 
                    ? lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c - SplitValue 
                    : (lotdata.get(lotfindata.Lot_No__c).New_Settlement_Amount__c- SplitValue)*-1;      
            }else if(lotfindata.LotAdjustmentTo__c == 'Upstream - Split Amount'){
                financialItem.Unit_Price__c = SplitValue > 0 
                    ? SplitValue 
                    : SplitValue * -1;
                
            }else if(lotfindata.LotAdjustmentTo__c == 'Downstream'){
                financialItem.Unit_Price__c = lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c > 0 
                    ? lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c - SplitValue 
                    : (lotdata.get(lotfindata.Lot_No__c).Actual_Price_to_Downstream__c - SplitValue) * -1;
                
            }
            financialItemList.add(financialItem);
            //}
        }
        return financialItemList;
    }
    
    //Code to copy Lot Sales rep as owner
    
    public static void update_salesrep(list<lot__c> lotlist){
        id object_id;
        try{        
            for(lot__c lc : lotlist){               
                lc.Sales_Rep__c= lc.OwnerId;
                if(lc.isSettled__c == true){
                    lc.Lot_Status__c = 'Settled';
                }else{
                    system.debug('Lot_Status__c at 891'+ lc.Lot_Status__c);
                    lc.Processing_Stage__c = lc.Lot_Status__c; 
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.createFinancialIteamsplit',object_id);             
            
        }
        
    }
    
    /*  //method to update qoutes with LOT
public static void updateQoutes(list<lot__c> lotlist)
{
id object_id;
try{        
Set<ID> setOppId= new Set<ID>();
map<id,id> mapOfOppIdAndLot = new map<id,id>();
for(lot__c lc : lotlist)
{
if(lc.Opportunity__c != null)
{
setOppId.add(lc.Opportunity__c);
mapOfOppIdAndLot.put(lc.Opportunity__c, lc.id);
}

}

if(setOppId.size ()> 0)
{
list<Quote> listOfQoute= [Select id,Lot__c,OpportunityId from Quote where OpportunityId in : setOppId];

for(Quote qq: listOfQoute)
{
qq.Lot__c= mapOfOppIdAndLot.get(qq.OpportunityId);
}

update listOfQoute; 
}

}

catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.updateQoutes',object_id);             

}
}
*/   
    //calculate lot Calculate Settlement By
    
    public static void updateCalculateShare(list<Lot__c> lisOfLot, Map<Id,Lot__c> oldMapOfLot )
    {
        id object_id;
        try{        
            Set<Id> setOfLotId = new Set<Id>();
            
            for (Lot__c lot : lisOfLot) 
            {
                if (lot.Calculate_Settlement_By__c != null && lot.Calculate_Settlement_By__c != oldMapOfLot.get(lot.id).Calculate_Settlement_By__c  ) 
                {
                    setOfLotId.add(lot.id);
                    
                } 
            }
            if(!setOfLotId.isempty())
            {
                list<Asset__c> listOfAsset = new list<Asset__c>();
                listOfAsset = [Select id,Lot_No__c,Lot_Settled__c from Asset__c where Lot_No__c in : setOfLotId ];
                Map<Id,Asset__C> Asset_Map= New Map<Id,Asset__C>();
                if(!listOfAsset.isempty())
                {
                    asset_trigger_cntrl_switch.CountAssetOnLot(listOfAsset,Asset_Map,'FromLot');
                }
                
            }
            
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.updateCalculateShare',object_id);             
            
        }
    }
    
    public static void revertBackStatus(list<Lot__c> lisOfLot, Map<Id,Lot__c> oldMapOfLot)
    {
        id object_id;
        
        list<Lot__c> listOfSelectedLot = new list<Lot__c>();
        
        for(Lot__c lt : lisOfLot)
        {
            //if(lt.isSettled__c == false && lt.isSettled__c !=  oldMapOfLot.get(lt.id).isSettled__c) 
            if( lt.isSettled__c !=  oldMapOfLot.get(lt.id).isSettled__c)
            {
                listOfSelectedLot.add(lt);
            }
            
        }
        
        if(listOfSelectedLot.size() > 0)
        {
            
            try{
                
                
                
                Map<Id, String> lotIdVsStatusMap = new Map<Id, String>();
                Integer intAssetTestingCount;
                Integer intNotCompletedPkgCount;
                
                Map<Id, Integer> mapLotTestingCount = new Map<Id, Integer>();
                Map<Id, Integer> mapLotNotCompletedPkg = new Map<Id, Integer>();
                
                for(Lot__c lotid : listOfSelectedLot){
                    lotIdVsStatusMap.put(lotid.Id, 'Audit');           
                }
                
                if(! lotIdVsStatusMap.isEmpty()){
                    List<AggregateResult> listLotTestingCount = [SELECT Lot_No__c, Count(Id) countval
                                                                 FROM Asset__c
                                                                 WHERE Lot_No__c IN: lotIdVsStatusMap.keySet()
                                                                 AND Asset_Stage__c = 'Testing And Data Destruction'
                                                                 Group By Lot_No__c
                                                                ];
                    
                    for(AggregateResult LotTestingCount: listLotTestingCount){
                        mapLotTestingCount.put((Id)LotTestingCount.get('Lot_No__c'), (Integer)LotTestingCount.get('countval'));
                    }
                    
                    List<AggregateResult> listLotNotCompletedPkg = [SELECT Lot__c, Count(Id)
                                                                    FROM Lot_Package__c
                                                                    WHERE Status__c != 'Completed'
                                                                    AND Lot__c IN: lotIdVsStatusMap.keySet()
                                                                    Group By Lot__c
                                                                   ];
                    
                    for(AggregateResult LotNotCompletedPkg: listLotNotCompletedPkg){
                        mapLotNotCompletedPkg.put((Id)LotNotCompletedPkg.get('Lot__c'), (Integer)LotNotCompletedPkg.get('expr0'));
                    }
                    List<Lot__c> lotList = [SELECT Id, Lot_Status__c,isSettled__c
                                            FROM Lot__c
                                            WHERE Id IN: lotIdVsStatusMap.keySet()
                                            LIMIT 50000];
                    
                    for(Lot__c lotObj : lisOfLot){
                        if( lotObj.isSettled__c !=  oldMapOfLot.get(lotObj.id).isSettled__c)
                        {
                            if(mapLotTestingCount.get(lotObj.Id)==null){
                                intAssetTestingCount = 0;
                            }else
                            {
                                intAssetTestingCount = mapLotTestingCount.get(lotObj.Id);
                            }
                            If(mapLotNotCompletedPkg.get(lotObj.Id) == null){
                                intNotCompletedPkgCount = 0;
                            }else
                            {
                                intNotCompletedPkgCount = mapLotNotCompletedPkg.get(lotObj.Id);                       
                            }
                            
                            if(intNotCompletedPkgCount > 0 ){  
                                lotObj.Lot_Status__c = 'Audit';
                                lotObj.Processing_Stage__c = 'Audit';
                            }
                            
                            else if(intNotCompletedPkgCount == 0 && intAssetTestingCount > 0 ){
                                lotObj.Lot_Status__c = 'Processing';
                                lotObj.Processing_Stage__c = 'Processing';
                            }else if(intNotCompletedPkgCount== 0 && intAssetTestingCount== 0){
                                if(lotObj.isSettled__c == false){
                                    lotObj.Lot_Status__c = 'Complete';
                                }
                                else{
                                    lotObj.Lot_Status__c = 'Settled';
                                    system.debug('Lot_Status__c at 1066 '+ lotObj.Lot_Status__c);
                                    lotObj.Processing_Stage__c = 'Settled';
                                }
                            }
                            
                        }
                        if(lotObj.isSettled__c ==true){
                         lotObj.Lot_Status__c = 'Settled';
                    }
                    }
                    
                    if(lotList.Size() > 0){
                        //  update lotList;
                    }
                }
                
            } catch(Exception ex){
            }
        }
    }
    
    // Converted Process builder Change brokered Lot status to Rreceived tested on update**
    Public static void update_brokered_lot_status_on_update(Map<Id, Lot__c> newMap, Map<Id, Lot__c> oldMap){
        id object_id;
        try{        
            for(Id lotId: newMap.keySet()){
                Lot__c lotObjOld = oldMap.get(lotId);
                Lot__c lotObjNew = newMap.get(lotId);
                
                if( lotObjNew.RecordTypeName__c =='Brokered' 
                   && lotObjOld.Received_Date__c != lotObjNew.Received_Date__c 
                   && lotObjNew.Received_Date__c !=null 
                   && lotObjNew.Lot_Status__c=='Pending'){ 
                       lotObjNew.Lot_Status__c='Received';
                   }
            }
        }
        
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.revertBackStatus',object_id);             
            
        }
    }
    // Converted Process builder Change brokered Lot status to Received tested FOR iNSERT**
    public static void update_brokered_lot_status_on_insert(list<Lot__c> new_list_lot){
        try{        
            for(Lot__c current_lot: new_list_lot){           
                if( current_lot.RecordTypeName__c =='Brokered' 
                   && current_lot.Received_Date__c !=null && current_lot.Lot_Status__c=='Pending'){ 
                       current_lot.Lot_Status__c='Received';
                   }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger.controller.update_brokered_lot_status_on_insert','NA');             
        }
    }
    
    // Converted Process builder Create DataDestruction tested**
    Public static void CreateDataDestruction(map<id,lot__c> newmap,map<id,lot__c> oldmap){
        id object_id;
        try{        
            list<Lot_Service__c> listlotserviceinsert = new list<Lot_Service__c>();
            list<Lot_Service__c> listlotserviceupdate = new list<Lot_Service__c>();
            set<id> setoflotid =new set<id>();
            for(ID lotlistid : newmap.keyset()) {
                lot__c lotobjnew  = newmap.get(lotlistid);
                lot__c lotObjOld = oldMap.get(lotlistid);
                if(lotObjNew.Lot_Status__c=='Complete' 
                   && ( lotObjOld.Lot_Status__c!='Settled')
                   && (lotObjNew.Lot_Status__c!=lotObjOld.Lot_Status__c ) 
                   && lotObjNew.isSettled__c==false 
                   && (lotObjNew.Customer_Expectation__c=='Revenue Share / FMV' || lotObjNew.Customer_Expectation__c=='Fee Based')
                  ){
                      setoflotid.add(lotobjnew.id);
                  }
            }
            map<id,Lot_Service__c> mapoflot =new map<id,Lot_Service__c>();
            List<Lot_Service__c> lot_Services =new List<Lot_Service__c>();
            if(!setoflotid.isEmpty()){
                lot_Services = [select Lot_Services__c,Name from Lot_Service__c where Lot_Services__c =:setoflotid AND Service_Type__c='Certified Data Destruction' ];
            }
            for(Lot_Service__c lotobjfor:lot_Services){
                mapoflot.put(lotobjfor.Lot_Services__c, lotobjfor) ;
            }
            
            for(id lott:newmap.keyset()){
                
                lot__c lotObjOld = oldMap.get(lott);
                lot__c lotObjNew = newMap.get(lott);
                
                Lot_Service__c listlotser = new Lot_Service__c();
                if(lotObjNew.Lot_Status__c=='Complete' 
                   && ( lotObjOld.Lot_Status__c!='Settled')
                   && (lotObjNew.Lot_Status__c!=lotObjOld.Lot_Status__c ) 
                   && lotObjNew.isSettled__c==false 
                   && (lotObjNew.Customer_Expectation__c=='Revenue Share / FMV' || lotObjNew.Customer_Expectation__c=='Fee Based')
                  ){
                      
                      
                      if(mapoflot.get(lotObjNew.id)!=null){
                          listlotser.Id=mapoflot.get(lotObjNew.id).Id; 
                          // listlotser.Lot_Services__c=lott.id;
                          listlotser.Quantity__c=lotObjNew.DataDestructionCount__c;
                          listlotser.Unit_Price__c=5;
                          listlotser.Service_Type__c='Certified Data Destruction';
                          listlotserviceupdate.add(listlotser);
                      }
                      else{
                          listlotser.Lot_Services__c=lotObjNew.id;
                          listlotser.Quantity__c=lotObjNew.DataDestructionCount__c;
                          listlotser.Service_Type__c='Certified Data Destruction';
                          listlotser.Unit_Price__c=5;
                          listlotserviceinsert.add(listlotser);
                      }
                      
                  } 
            }
            if(!listlotserviceupdate.isEmpty()){
                update listlotserviceupdate;
            }
            if(!listlotserviceinsert.isEmpty()){
                insert listlotserviceinsert;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.CreateDataDestruction',object_id);             
            
        }
    }
    
    
    // Converted Process builder Lot number external ID field
    Public static void LotNumberExternal(list<lot__c> lotlisttrigger){
        id object_id;
        try{        
            list<lot__c> lotlistclass = new list<lot__c>();
            for(lot__c lotobj:lotlisttrigger){
                lot__c lotobjfor= new lot__c();
                lotobjfor.Lot_External_ID__c=lotobj.Name;
                lotobjfor.id=lotobj.id;
                lotlistclass.add(lotobjfor);
            } 
            if(!lotlistclass.isEmpty()){
                update lotlistclass;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.LotNumberExternal',object_id);             
            
        }
    }
    
    public static void SettlementAmount(map<id,lot__c> newmap, map<id,lot__c> oldmap){
        id object_id;
        try{ 
            for(ID lotObjId : newmap.keySet()){
                If(newmap.get(lotObjId).isSettled__c ==false){
                    Lot__c lotObject = New Lot__c();
                    lotObject = newmap.get(lotObjId);
                    if(newmap.get(lotObjId).Buyout_Offer__c == null || newmap.get(lotObjId).Buyout_Offer__c == 0  ){
                        lotObject.Cur_Settlement_Amount__c = newmap.get(lotObjId).Total_Acquisition_Cost__c - newmap.get(lotObjId).Lot_Services_Total__c;
                    }
                    else{
                        lotObject.Cur_Settlement_Amount__c = newmap.get(lotObjId).Buyout_Offer__c - newmap.get(lotObjId).Lot_Services_Total__c;
                    }
                }
            }
        }                 
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.SettlementAmount',object_id);             
        }
    }
    
    public static void check_oppo_lot_association(list<lot__c> lotlist){
        id object_id;
        try{        
            set<id> setofoppids= new set<id>();
            set<id> setoflotids= new set<id>();
            
            for(lot__c lot:lotlist){
                if(lot.Opportunity__c != null){
                    setofoppids.add(lot.Opportunity__c);
                    setoflotids.add(lot.Id);
                }
            }
            
            list<lot__c> lottlist=new list<lot__c>();
            
            if(!setoflotids.isEmpty()){
                lottlist = new list<lot__c>([select id,Opportunity__r.name,name,Opportunity__c 
                                             from lot__c where Opportunity__c in :setofoppids 
                                             And id not in :setoflotids]);
            }
            
            map<id,lot__c> lot_map = new map<id,lot__c>();
            
            for(lot__c lott :lottlist){
                lot_map.put(lott.Opportunity__c,lott);
            }
            
            for(lot__c lot :lotlist){
                if((lot.Opportunity__c!=null && lot.isWFHLot__c==false)){ 
                    if(lot_map.containskey(lot.Opportunity__c) ){
                        lot.adderror(lot_map.get(lot.Opportunity__c).Opportunity__r.name+ ' opportunity is already associated with a lot- '+lot_map.get(lot.Opportunity__c).name);
                    }
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.check_oppo_lot_association',object_id);             
            
        }
    }
    
    public static void calculate_settle_by_freeze(List<Lot__c> Lot_list,Map<Id,Lot__c> old_Lot_Map){
        id object_id;
        try{        
            For(Lot__c Lot:Lot_list){
                if(lot.Settled_Freeze__c==true 
                   && lot.Calculate_Settlement_By__c!=old_Lot_Map.get(Lot.Id).Calculate_Settlement_By__c){
                       lot.adderror('Calculate Settlement By Cannot be changed once Lot is Settled');
                   }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.calculate_settle_by_freeze',object_id);             
            
        }
    }
    
    public static void update_customerportal_account_contact(list<Lot__c> lot_list){
        id object_id;
        try{        
            set<id> set_acc =new set<id>();
            set<id> set_con =new set<id>();
            
            for(lot__c lot_obj:lot_list){
                set_acc.add(lot_obj.Account__c);
                set_con.add(lot_obj.Contact__c);
            }
            
            list<Account> list_acc_update=new list<Account>();
            
            list<Account> list_acc=[Select id, CustomerPortalAccess__c from Account 
                                    where Id=:set_acc And CustomerPortalAccess__c=false];
            
            for(Account acc_obj:list_acc){
                Account acc=new Account();
                acc.CustomerPortalAccess__c=true;
                acc.id=acc_obj.id;
                list_acc_update.add(acc);
            }
            
            list<Contact> list_con_update=new list<Contact>();
            list<Contact> list_con=[Select id,Customer_Portal_Access__c from Contact 
                                    where Id=:set_con And Customer_Portal_Access__c=false];
            
            for(Contact con_obj:list_con){
                Contact con=new Contact();
                con.Customer_Portal_Access__c=true;
                con.id=con_obj.id;
                list_con_update.add(con);
            }
            
            if(!list_acc_update.isEmpty()){
                update list_acc_update;
            }
            if(!list_con_update.isEmpty()){
                update list_con_update;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_customerportal_account_contact',object_id);             
            
        }
    }
    
    public static void send_email(list<Lot__c> lot_list,map<Id,Lot__c> mapOflot){
        id object_id;
        try{        
            list<id> lot_id=new list<id>();
            for(Lot__c lot:lot_list){
                if(lot.Trigger_Pickup_Request__c!=mapOflot.get(lot.id).Trigger_Pickup_Request__c 
                   && lot.Trigger_Pickup_Request__c){
                       lot_id.add(lot.id);
                   }
            }
            for(id lot:lot_id){
                //  lot_logistics_information_update.send_logistics_information(lot);
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.send_email',object_id);             
            
        }
    }
    /*  
public static void update_quote_LineIteminsert(list<lot__c> lotlist){
id object_id;
try{        
set<id> oppid = new set<id>();
set<id> quoteid = new set<id>();
list<QuoteLineItem> updated_quote_lineItem_list = new list<QuoteLineItem>();
map<id,id> map_of_lot = new map<id,id>();
map<id,id> map_of_quote = new map<id,id>();

for(lot__c lot:lotlist){
if(lot.Opportunity__c != null ){
oppid.add(lot.Opportunity__c);
map_of_lot.put(lot.Opportunity__c,lot.id);

}
}
list<quote> quotelist =new list<quote>();
if(!oppid.isEmpty()){
quotelist = [select id,lot__c,OpportunityId from quote where OpportunityId in:oppid and IsSyncing = true];
}
for(quote qot:quotelist){
quoteid.add(qot.id);
map_of_quote.put(qot.id,map_of_lot.get(qot.OpportunityId));           
}
list<QuoteLineItem> quote_lineItem_list =new list<QuoteLineItem>();
if(!quoteid.isEmpty()){
quote_lineItem_list = [select id,QuoteId from QuoteLineItem where QuoteId in :quoteid];
}
for(QuoteLineItem qli:quote_lineItem_list){
QuoteLineItem qliObj = new QuoteLineItem();
qliObj.Lot_No__c = map_of_quote.get(qli.QuoteId);
qliObj.id = qli.id;

updated_quote_lineItem_list.add(qliObj);
}

if(updated_quote_lineItem_list.size() > 0){
update updated_quote_lineItem_list;
}
}
catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_quote_LineIteminsert',object_id);             

}
}


public static void update_quote_LineItem(list<lot__c> lotlist,map<id,lot__c> oldmap){
id object_id;
try{        
set<id> oppid = new set<id>();
set<id> quoteid = new set<id>();
list<QuoteLineItem> updated_quote_lineItem_list = new list<QuoteLineItem>();
map<id,id> map_of_lot = new map<id,id>();
map<id,id> map_of_quote = new map<id,id>();

for(lot__c lot:lotlist){
if(lot.Opportunity__c != null && lot.opportunity__c != oldmap.get(lot.id).opportunity__c){
oppid.add(lot.Opportunity__c);
map_of_lot.put(lot.Opportunity__c,lot.id);
}
}
if(!oppid.isEmpty()){
list<quote> quotelist = [select id,lot__c,OpportunityId from quote where OpportunityId in:oppid and IsSyncing = true];

for(quote qot:quotelist){
quoteid.add(qot.id);
map_of_quote.put(qot.id,map_of_lot.get(qot.OpportunityId));
}

list<QuoteLineItem> quote_lineItem_list = [select id,QuoteId from QuoteLineItem where QuoteId in :quoteid];
for(QuoteLineItem qli:quote_lineItem_list){
QuoteLineItem qliObj = new QuoteLineItem();
qliObj.id = qli.id;
qliObj.Lot_No__c = map_of_quote.get(qli.QuoteId);
updated_quote_lineItem_list.add(qliObj);
}
}
if(updated_quote_lineItem_list.size() > 0){
update updated_quote_lineItem_list;
}
}
catch(Exception ex){
error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_quote_LineItem',object_id);             

}
}
*/   
    // converted from process builder but present on AM1 only not in production
    public static void update_lot_in_opportunity(list<lot__c> lotlist,map<id,lot__c> oldmap,string callfrom){
        set<id> lot_set = new set<id>();
        map<id,id> lot_map = new map<id,id>();
        list<opportunity> new_opportunity_list = new list<opportunity>();
        
        for(lot__c lot:lotlist){
            if(callfrom=='Insert'){
                lot_set.add(lot.opportunity__c);
                lot_map.put(lot.Opportunity__c,lot.id); 
            }
            else if(lot.Opportunity__c != oldmap.get(lot.id).Opportunity__c){
                lot_set.add(lot.opportunity__c);
                lot_map.put(lot.Opportunity__c,lot.id);
            }
        }
        list<opportunity> opp_list =new list<opportunity>();
        if(!lot_set.isEmpty()){
            opp_list = [select id from opportunity where id in:lot_set];
        }
        for(opportunity opp:opp_list){
            opportunity oppObj = new opportunity();
            oppObj.id = opp.id;
            oppObj.Lot__c = lot_map.get(opp.Id);
            new_opportunity_list.add(oppObj);
        }
        
        if(new_opportunity_list.size() > 0){
            RecursiveTriggerHandler.skip_all_opportunity_trigger = true;
            update new_opportunity_list;
        }
    }
    
    public static void new_lot_notification(list<lot__c> lotlist){
        id object_id;
        try{    
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            set<id> opportunity_set = new set<id>();
            string label_value;
            list<string> send_to_list = new list<string>();
            for(lot__c lot:lotlist){
                opportunity_set.add(lot.opportunity__c); 
            }
            map<id,opportunity> opportunity_map =new map<id,opportunity>([select id,CreateSource__c from opportunity where id in:opportunity_set]);
            label_value = label.New_Lot_Notification;
            send_to_list =  label_value.split(',');
            for(lot__c lot:lotlist){
                // Skip CM and RS Lots
                if(lot.LotsName__c != null && (lot.LotsName__c.endsWith('CM') || lot.LotsName__c.endsWith('RS'))) {
                    continue; 
                }
                system.debug('new_lot_notification001');
                if(lot.Account__c != '0012E00001yatsYQAQ' && lot.Account__c !='0012E000023zRsAQAU' && lot.Account__c !='0012E00002OsP8hQAF'){
                    
                    system.debug('new_lot_notification002');
                    list<string> send_to = new list<string>();
                    List<String> ccTo = new List<String>();
                    send_to.addAll(send_to_list);
                    send_to.add(lot.Sales_Rep__c);
                    ccto.add(label.Logistics_avail_recovery);
                    /*send_to.add(label.Lot_Pickup_Ana_Email);
					send_to.add(label.Diana_lotLogisticsInfo_mail);
					send_to.add(label.joe_lotLogisticInfo_email);
					send_to.add(label.Christian_email_id);
					send_to.add(lot.Sales_Rep__c);
					*/                 
                    
                    
                    string body = 'Go here to update Pickup Date, Shipping Vendor, and Pickup Address <br/>'; 
                    body+=  'Lot '+label.Lot_received_alert+lot.Id+'>'+lot.Name+'</a><br/>';
                    string Subject = 'Congratulations! Lot '+lot.Name+' for '+lot.Account_Name__c+ ' has been generated';
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setSubject(Subject);
                    mail.setToAddresses(send_to);
                    if(lot.Opportunity__c != null){
                        system.debug('portal value'+opportunity_map.get(lot.Opportunity__c).CreateSource__c);
                        if(opportunity_map.get(lot.Opportunity__c).CreateSource__c=='Portal'){
                            mail.setCcAddresses(ccTo);  
                        }   
                    }
                    
                    mail.setHtmlBody(body);
                    maillist.add(mail);                   
                    
                }
            }
            if(maillist.size() > 0){
                messaging.sendEmail(maillist);
            }
            system.debug('new_lot_notification003');
        }
        
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.new_lot_notification',object_id);             
            
        }
    }
    
    public static void Lot_pickup_request_notification(list<lot__c> lotlist){
        id object_id;
        try{        
            string lot_account;
            string lot_contact;
            set<id> contact_set = new set<id>();
            set<id> account_set = new set<id>();
            set<id> opportunity_set = new set<id>();
            list<string> send_to = new list<string>();
            List<String> ccTo = new List<String>();
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            for(lot__c lot:lotlist){
                
                if(lot.Lot_Status__c == 'Requested' && lot.isWFHLot__c == false && lot.ownerid != '0052E00000Ktf8yQAB' && lot.ownerid !='0052E00000MEUyoQAH'){
                    
                    contact_set.add(lot.Contact__c);
                    account_set.add(lot.Account__c);
                    opportunity_set.add(lot.Opportunity__c);
                    
                }
            }
            map<id,opportunity> opportunity_map =new map<id,opportunity>();
            map<id,contact> contact_map = new map<id,contact>();
            map<id,account> account_map = new map<id,account>();
            
            if(!opportunity_set.isEmpty()){
                for(opportunity opp:[select id,CreateSource__c from opportunity where id in:opportunity_set]){
                    opportunity_map.put(opp.id,opp);
                }
                for(contact opp:[select id,name from contact where id in:contact_set]){
                    contact_map.put(opp.id,opp);
                }
                for(account opp:[select id,name from account where id in:account_set]){
                    account_map.put(opp.id,opp);
                }
            }
            for(lot__c lot:lotlist){    
                lot_contact = lot.Contact__c;
                lot_account = lot.Account__c;
                if(lot.CreatedByPortal__c == true || opportunity_map.get(lot.Opportunity__c).CreateSource__c=='Portal'){
                    if(lot.Lot_Status__c == 'Requested' && lot.isWFHLot__c == false && lot.ownerid != '0052E00000Ktf8yQAB' && lot.ownerid !='0052E00000MEUyoQAH'){
                        
                  //      send_to.add(label.Lot_Pickup_Ana_Email);
                        send_to.add(lot.Sales_Rep__c);
                 //       ccTo.add(label.Lot_Pickup_Diana_Email);
                        ccto.add(label.Logistics_avail_recovery);
                        
                        user user_obj = [select id,name,email from user where id =:lot.OwnerId];
                        
                        string body = '<p>Click here for the Lot record and begin scheduling immediately. Also notify the contact that you are working on it.</p>';
                        body+= 'Lot ' +label.Lot_received_alert+lot.Id+'> '+lot.Name+'</a>';
                        
                        
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setSubject(contact_map.get(lot.Contact__c).name+' at '+account_map.get(lot.account__c).name+'  has requested a Lot pickup through the portal');
                        mail.setToAddresses(send_to);
                        mail.setReplyTo('support@availrecovery.com');
                        mail.setCcAddresses(ccTo);
                        mail.setHtmlBody(body);
                        maillist.add(mail);
               /*         
                        string mail_subject = contact_map.get(lot.Contact__c).name+' at '+account_map.get(lot.account__c).name+'  has requested a Lot pickup through the portal' ;
                        string contact_name = contact_map.get(lot.Contact__c).name;
                       string account_name = account_map.get(lot.account__c).name;
                       string lot_name = lot.name;
                       string lot_id = lot.id; 
                       string email_from = user_obj.email;
                        system.debug('at 1633');
                        customerio_parse.sendToCustomerIo(send_to,mail_subject,body,account_name,contact_name,lot_name,lot_id,email_from);
                  */      
                    }else if(lot.Lot_Status__c == 'Requested' && lot.isWFHLot__c == false && (lot.ownerid == '0052E00000Ktf8yQAB' || lot.ownerid =='0052E00000MEUyoQAH' || test.isRunningTest())){
                        
                        send_to.add(label.Lot_Pickup_Joe_Email);
                        send_to.add(lot.Sales_Rep__c);
               //         ccTo.add(label.Lot_Pickup_Diana_Email);
                        ccto.add(label.Logistics_avail_recovery);
                        
                         user user_obj = [select id,name,email from user where id =:lot.OwnerId];
                        string body = '<p>Click here for the Lot record and begin scheduling immediately. Also notify the contact that you are working on it.</p>';
                        body+= 'Lot'+label.Lot_received_alert+lot.Id+'">'+lot.Name+'</a>';
                        
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setSubject(contact_map.get(lot.Contact__c).name+' at '+account_map.get(lot.account__c).name+ ' has requested a Lot pickup through the portal');
                        mail.setToAddresses(send_to);
                        mail.setReplyTo('support@availrecovery.com');
                        mail.setCcAddresses(ccTo);
                        mail.setHtmlBody(body);
                        maillist.add(mail);
              /*          
                        string mail_subject = contact_map.get(lot.Contact__c).name+' at '+account_map.get(lot.account__c).name+'  has requested a Lot pickup through the portal' ;
                       string contact_name = contact_map.get(lot.Contact__c).name;
                       string account_name = account_map.get(lot.account__c).name;
                       string lot_name = lot.name;
                       string lot_id = lot.id; 
                       string email_from = user_obj.email; 
                        lot_email_wrapper wrap_obj = new lot_email_wrapper();
                        wrap_obj.lot_name = lot.name; 
                        wrap_obj.Lot_id = lot.id;
                        wrap_obj.contact_name = contact_map.get(lot.Contact__c).name; 
                        wrap_obj.account_name = account_map.get(lot.account__c).name;
                        
                          customerio_parse.sendToCustomerIo(send_to,mail_subject,body,account_name,contact_name,lot_name,lot_id,email_from);
                    */
                    }
                }
            }
            if(maillist.size() > 0){
                messaging.sendEmail(maillist);
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.Lot_pickup_request_notification',object_id);             
            
        }
    }
  /*  
     public class lot_email_wrapper{
        @AuraEnabled public String lot_name{get;set;}       
        @AuraEnabled public String Lot_id{get;set;}
        @AuraEnabled public string contact_name{get;set;}
        @AuraEnabled public String account_name{get;set;}
        @AuraEnabled public String email_from{get;set;}
      
    }
 */
    // combined process builder Freight_lot_service_by_lb AND Freight_charge_flat_rate
    public static void freight_charges_lotService_by_lb_n_flatrate(list<lot__c> lotlist
                                                                   , map<id,lot__c> old_map_lot)
    {
        id object_id;
        try{        
            set<id> lot_set = new set<id>();
            map<id,lot__c> lot_map = new map<id,lot__c>();
            map<string,Lot_Service__c> lot_service_map_logistics = new map<string,Lot_Service__c>();
            list<Lot_Service__c> lot_servc_list_insert = new list<Lot_Service__c>();
            list<Lot_Service__c> lot_servc_list_update = new list<Lot_Service__c>();
            list<Lot_Service__c> lot_servc_list_queried = new list<Lot_Service__c>();
            
            for(lot__c lot:lotlist){
                if(lot.Actual_Shipping_Charges__c != Null 
                   && old_map_lot.get(lot.id).Actual_Shipping_Charges__c != lot.Actual_Shipping_Charges__c
                   && lot.Weight__c != null 
                   && lot.Customer_Expectation__c != 'Cost Neutral' 
                   && lot.RecordTypeId == '0122E000001A1pnQAC'){
                       
                       lot_set.add(lot.id);
                       lot_map.put(lot.id,lot);
                   }
            }
            
            if(!lot_set.isEmpty())
            {
                for(Lot_Service__c ls:[select id,Lot_Services__c,Service_Type__c from Lot_Service__c  
                                       where Service_Type__c = 'Logistics' 
                                       AND Lot_Services__c in:lot_set]){
                                           lot_service_map_logistics.put(ls.Lot_Services__c,ls);
                                       }
            }
            
            for(lot__c lot:lotlist){
                if(lot_service_map_logistics.containskey(lot.id) 
                   && lot.Quoted_Per_lb_Rate__c != null  
                   && lot.Weight__c != null
                   && lot.Actual_Shipping_Charges__c != Null 
                   && old_map_lot.get(lot.id).Actual_Shipping_Charges__c != lot.Actual_Shipping_Charges__c){
                       Lot_Service__c lot_servc_obj = new Lot_Service__c();
                       lot_servc_obj.id = lot_service_map_logistics.get(lot.id).id;
                       
                       lot_servc_obj.Quantity__c = lot.Weight__c;
                       lot_servc_obj.Service_Type__c = 'Logistics';
                       lot_servc_obj.Unit_Price__c = lot.Quoted_Per_lb_Rate__c*1.2;
                       lot_servc_obj.Description__c = 'Factored by weight formula'; 
                       lot_servc_list_update.add(lot_servc_obj);
                       
                   }if(lot_service_map_logistics.containskey(lot.id) == false 
                       && lot.Quoted_Per_lb_Rate__c != null 
                       && lot.Weight__c != null
                       && lot.Actual_Shipping_Charges__c != Null 
                       && old_map_lot.get(lot.id).Actual_Shipping_Charges__c != lot.Actual_Shipping_Charges__c){
                           Lot_Service__c lot_servc_obj = new Lot_Service__c();
                           lot_servc_obj.Lot_Services__c = lot.id;
                           lot_servc_obj.Quantity__c = lot.Weight__c;
                           lot_servc_obj.Service_Type__c = 'Logistics';
                           lot_servc_obj.Unit_Price__c = lot.Quoted_Per_lb_Rate__c*1.2;
                           lot_servc_obj.Description__c = 'Factored by weight formula'; 
                           lot_servc_list_insert.add(lot_servc_obj);
                           
                       }
                if(lot_service_map_logistics.containskey(lot.id) 
                   && lot.Quoted_Per_lb_Rate__c == null 
                   && lot.Weight__c != null
                   && lot.Actual_Shipping_Charges__c != Null 
                   && old_map_lot.get(lot.id).Actual_Shipping_Charges__c != lot.Actual_Shipping_Charges__c){
                       Lot_Service__c lot_servc_obj = new Lot_Service__c();
                       lot_servc_obj.id = lot_service_map_logistics.get(lot.id).id;
                       lot_servc_obj.Quantity__c = 1 ;
                       lot_servc_obj.Service_Type__c = 'Logistics';
                       lot_servc_obj.Unit_Price__c = lot.Actual_Shipping_Charges__c *1.2;
                       lot_servc_list_update.add(lot_servc_obj);
                       
                   }if(lot_service_map_logistics.containskey(lot.id) == false 
                       && lot.Quoted_Per_lb_Rate__c == null && lot.Weight__c != null
                       && lot.Actual_Shipping_Charges__c != Null 
                       && old_map_lot.get(lot.id).Actual_Shipping_Charges__c != lot.Actual_Shipping_Charges__c){
                           Lot_Service__c lot_servc_obj = new Lot_Service__c();
                           lot_servc_obj.Lot_Services__c = lot.id;
                           lot_servc_obj.Quantity__c = 1 ;
                           lot_servc_obj.Service_Type__c = 'Logistics';
                           lot_servc_obj.Unit_Price__c = lot.Actual_Shipping_Charges__c *1.2;
                           lot_servc_list_insert.add(lot_servc_obj);
                       }  
                
                
            }
            
            
            if(!lot_servc_list_update.isEmpty()){
 
                update lot_servc_list_update;
            }
            
            if(!lot_servc_list_insert.isEmpty()){
 
                insert lot_servc_list_insert;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.freight_charges_lotService_by_lb_n_flatrate',object_id);             
            
        }
    }
    
    public static void lot_value_when_received(list<lot__c> new_list_lot){
        id object_id;
        try{        
            for(lot__c lot:new_list_lot){
                object_id = lot.id;
                if((lot.Lot_Status__c == 'Received' 
                    && lot.isWFHLot__c == false 
                    && lot.RecordTypeId == '0122E000001A1pnQAC') 
                   && (lot.Lot_Value__c == 0 || lot.Lot_Value__c == null))
                {
                    lot.Lot_Value__c = lot.Quantity__c*750;
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.lot_value_when_received',object_id);             
        }
    }
    
    public static void update_settlement_calculated_by_on_insert(list<lot__c> lotlist){
        id object_id;
        try{        
            for(lot__c lot:lotlist){
                if(lot.Calculate_Settlement_By__c != null && lot.isSettled__c != true){
                    lot.Settlement_Calculated_By__c = lot.Calculate_Settlement_By__c;
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_settlement_calculated_by_on_insert',object_id);             
            
        }
    }
    
    public static void update_settlement_calculated_by_on_update(list<lot__c> lotlist,map<id,lot__c> oldmap){
        id object_id;
        try{        
            for(lot__c lot:lotlist){
                if(lot.Calculate_Settlement_By__c != oldmap.get(lot.id).Calculate_Settlement_By__c 
                   && lot.isSettled__c != true){
                       lot.Settlement_Calculated_By__c = lot.Calculate_Settlement_By__c;
                   }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_settlement_calculated_by_on_update',object_id);             
            
        }
    }
    
    public static void make_lot_contact_iscustomer(list<lot__c> new_list_lot)
    {
        set<id> set_objectid_for_errorlog =new set<id>();
        try{        
            set<id> set_lot_contact = new set<id>();
            list<Contact> list_contact_tobe_updated = new list<contact>();
            
            for(lot__c current_lot:new_list_lot){
                set_lot_contact.add(current_lot.Contact__c);
                set_objectid_for_errorlog.add(current_lot.Contact__c);
            }
            if(!set_lot_contact.isEmpty())
            {
                for(contact con:[select id from contact where id in:set_lot_contact and IsCustomer__c=false]){
                    contact conObj = new contact();
                    conObj.id = con.id;
                    conObj.IsCustomer__c = true;
                    list_contact_tobe_updated.add(conObj);
                }
                
                RecursiveTriggerHandler.skip_all_contact_trigger = true;
                
                if(!list_contact_tobe_updated.isEmpty()){
                    update list_contact_tobe_updated; 
                }
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.make_lot_contact_iscustomer',set_objectid_for_errorlog);             
        }
    }
    
    public static void use_default_customer_expectation(list<lot__c> lotlist){
        id object_id;
        try{        
            set<id> accnt_set = new set<id>();
            map<id, account> accnt_map = new map<id,account>();
            string invoice_email = '';
            list<string> lot_invoice_email_list = new list<string>();
            list<string> account_invoice_email_list = new list<string>();
            map<string,string> email_map = new map<string,string>();
            set<string> email_set = new set<string>();
            
            for(lot__c lot:lotlist){
                accnt_set.add(lot.Account__c);
            }
            
            if(!accnt_set.isEmpty())
            {
                list<account> accntlist = [select id,name,Default_Customer_Expectation__c,Invoice_Email_Recipient__c from account where id in:accnt_set];
                
                for(account acc:accntlist){
                    accnt_map.put(acc.id,acc);
                }
                
                for(lot__c lot:lotlist){
                    if((lot.Customer_Expectation__c == null || lot.Customer_Expectation__c =='To Be Determined') && accnt_map.get(lot.Account__c).Default_Customer_Expectation__c != null){
                        lot.Customer_Expectation__c = accnt_map.get(lot.Account__c).Default_Customer_Expectation__c;  
                    }
        //            if(accnt_map.get(lot.Account__c).Settlement_Email__c != null ){
        //                lot.settlement_email__c = accnt_map.get(lot.Account__c).Settlement_Email__c;
        //            }
                    if(accnt_map.get(lot.Account__c).Invoice_Email_Recipient__c != null ){
                        account_invoice_email_list = accnt_map.get(lot.Account__c).Invoice_Email_Recipient__c.split(';');
                        if(lot.Invoice_Email_Recipient__c != null){
                            lot_invoice_email_list = lot.Invoice_Email_Recipient__c.split(';');
                                                  
                        }else{
                     
                        }
                        
                    }else{
                        if(lot.Invoice_Email_Recipient__c != null){
                            lot_invoice_email_list = lot.Invoice_Email_Recipient__c.split(';');
                   
                        }                        
                    }                    
                }
                system.debug('account_invoice_email_list '+account_invoice_email_list);
                system.debug('lot_invoice_email_list '+lot_invoice_email_list);
                if(!account_invoice_email_list.isEmpty()){
                 for(string acc:account_invoice_email_list){
                    email_map.put(acc,acc);                    
                }    
                }
                system.debug('email_map after account'+email_map);
                if(!lot_invoice_email_list.isEmpty()){
                 for(string lot:lot_invoice_email_list){
                     system.debug('contains '+email_map.containskey(lot));
                     if(!email_map.containskey(lot)){
                           email_map.put(lot,lot); 
                     }                   
                }    
                }
                system.debug('email_map after lot'+email_map);
                if(!email_map.isEmpty()){
                    for(string lot:email_map.values()){
                        email_set.add(lot);
                 }
                }
                system.debug('email_set '+email_set);
                string email_dup_check = '';
                if(!email_map.isEmpty()){
                    for(string lot:email_map.values()){
                        system.debug('email_dup_check '+email_dup_check);
                      
                            if(invoice_email ==''){
                                invoice_email = lot;
                            }else{
                                invoice_email = invoice_email+'; '+lot;
                            }  
                    }  
                }
                system.debug('invoice_email '+invoice_email);
                if(invoice_email != ''){                   
                    for(lot__c lot:lotlist){
                        lot.Invoice_Email_Recipient__c = invoice_email;
                    }
                }
            }
        }
        
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.use_default_customer_expectation','NA');             
        }
    }
    
    public static void Make_Lot_Owner_Opp_Owner(list<lot__c> lotlist){
        id object_id;
        try{        
            set<id> accnt_set = new set<id>();
            list<account> updated_acc_list = new list<account>();
            set<id> user_set = new set<id>();
            map<id,account> acc_map = new map<id,account>();
            map<id,user> user_map = new map<id,user>();
            for(lot__c lot:lotlist){
                accnt_set.add(lot.Account__c);
                user_set.add(lot.OwnerId);
            }
            list<user> user_list = [select id,name,isactive from user where id in:user_set ];
            for(user us:user_list){
                user_map.put(us.id,us);
            }
            list<account> accntlist = [select id,OwnerId from account where id in:accnt_set];
            for(account acc:accntlist){
                acc_map.put(acc.id,acc);
            }
            
            for(lot__c lot:lotlist){
                if(lot.OwnerId != '0052E00000MpfmWQAR' 
                   && lot.OwnerId !='0052T00000AHATnQAP' 
                   && lot.OwnerId !=acc_map.get(lot.Account__c).OwnerId 
                   && user_map.get(lot.OwnerId).isactive == true){
                       
                       account accobj = new account();
                       accobj.id = lot.Account__c;
                       accobj.OwnerId = lot.OwnerId;
                       updated_acc_list.add(accobj);
                   } 
            }
            
            if(!updated_acc_list.isEmpty()){
                RecursiveTriggerHandler.skip_all_account_trigger = true;
                //         update updated_acc_list;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.Make_Lot_Owner_Opp_Owner',object_id);             
            
        }
    }
    
    public static void Lot_created_by_remote_rep(list<lot__c> lotlist){
        id object_id;
        try{        
            map<id,user> user_map = new map<id,user>();
            set<id> user_set = new set<id>();
            set<id> contact_set = new set<id>();
            set<id> accnt_set = new set<id>();
            for(lot__c lot:lotlist){
                user_set.add(lot.OwnerId);
                
                accnt_set.add(lot.Account__c);
            }
            map<id,account> accnt_map = new map<id,account>([select id ,name from account where id in:accnt_set]);
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>(); 
            list<user> user_list = [select id,name,username,email from user where id in:user_set ];
            for(user us:user_list){
                user_map.put(us.id,us);
            }
            system.debug('user_map --'+user_map);
            for(lot__c lot:lotlist){ 
                if(user_map.get(lot.OwnerId).username == label.lot_remote_rep_username || test.isRunningTest()){
                    
                    list<string> send_to = new list<string>();
                    send_to.add(label.Christian_email_id); 
                    send_to.add(lot.OwnerId);
                    
                    
                    string body = 'Access the lot details here:<br/>';
                    body+=  'Lot '+label.Lot_received_alert+lot.Id+'>'+lot.Name+'</a><br/>';
                    
                    string Subject = ' Lot '+Lot.Name+' for '+accnt_map.get(lot.Account__c).name+ ' has been created by '+user_map.get(lot.OwnerId).name;
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setSubject(Subject);
                    mail.setToAddresses(send_to);
                    
                    mail.setHtmlBody(body);
                    maillist.add(mail);
                }
            }
            if(maillist.size() > 0){
                messaging.sendEmail(maillist);
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.Lot_created_by_remote_rep',object_id);             
            
        }
    }
    
    public static void lot_received_email_alert(list<lot__c> lotlist,map<id,lot__c> oldMapOfLot){
        id object_id;
        try{        
            set<id> user_set = new set<id>();
            set<id> accnt_set = new set<id>();
            set<id> opp_set = new set<id>();
            map<id,user> user_map = new map<id,user>();
            list<string> send_to = new list<string>();
            for(lot__c lot:lotlist){
                if((lot.Lot_Status__c == 'Received' && oldMapOfLot.get(lot.id).Lot_Status__c !='Received')){
                    user_set.add(lot.Sales_Rep__c);
                    opp_set.add(lot.Opportunity__c);
                    accnt_set.add(lot.Account__c);
                }
            }
            
            map<id,opportunity> opportunity_map = new map<id,opportunity>();
            map<id,account> accnt_map = new map<id,account>();
            if(!user_set.isEmpty()){
                for(opportunity us:[select id,name from opportunity where id in:opp_set]){
                    opportunity_map.put(us.id,us);
                }
                for(account us:[select id,name from account where id in:accnt_set]){
                    accnt_map.put(us.id,us);
                }
                
                for(user us:[select id,isactive from user where id in:user_set]){
                    user_map.put(us.id,us);
                }
            }
            list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
            for(lot__c lot:lotlist){
                if((lot.Lot_Status__c == 'Received' && oldMapOfLot.get(lot.id).Lot_Status__c !='Received' && user_map.get(lot.Sales_Rep__c).isactive == true) || test.isRunningTest()){
                    send_to.add(lot.Sales_Rep__c);
                    send_to.add(label.lot_received_email_user2);
                    send_to.add(label.lot_received_email_user1);
                    
                    string body = 'You can access your Lot details here:<br/>'; 
                    body+=  'Lot '+label.Lot_received_alert+lot.Id+'>'+lot.Name+'</a><br/>';
                    body+= 'Backing Bids Provided:'+lot.Backing_Bids_Provided_1__c+'<br/>';
                    body+= 'Opportunity '+label.Lot_received_alert+lot.opportunity__c+'>'+opportunity_map.get(lot.Opportunity__c).name+'</a>';  
                    
                    string Subject = 'Your Lot '+lot.Name+' for '+accnt_map.get(lot.Account__c).name+ ' has been Received';
                    
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    
                    mail.setSubject(Subject);
                    mail.setToAddresses(send_to);
                    mail.setHtmlBody(body);
                    maillist.add(mail);
                    
                    
                }
            }
            if(maillist.size() > 0){
                messaging.sendEmail(maillist);
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.lot_received_email_alert',object_id);             
            
        }
    }
    
    public static void update_lot_last_created_on_account(list<lot__c> lotlist){
        id object_id;
        try{        
            set<id> accnt_set = new set<id>();
            map<id,lot__c> lot_map = new map<id,lot__c>();
            list<account> update_acc_list = new list<account>();
            for(lot__c lot:lotlist){
                accnt_set.add(lot.Account__c);
                lot_map.put(lot.Account__c,lot);
            }
            
            list<account> accnt_list = [select id,name from account where id in:accnt_set];
            for(account acc:accnt_list){
                account accObj = new account();
                DateTime dT = lot_map.get(acc.id).CreatedDate;
                Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
                accObj.Lot_Last_Created__c =myDate;
                accObj.id = acc.id;
                update_acc_list.add(accObj);
            }
            
            if(update_acc_list.size()>0){
                RecursiveTriggerHandler.skip_all_account_trigger = true;
                update update_acc_list;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_lot_last_created_on_account',object_id);             
            
        }
    }
    
    public static void update_open_lot_on_contact(list<lot__c> lotlist){
        id object_id;
        try{        
            set<id> contact_set = new set<id>();
            map<id,lot__c> lot_map = new map<id,lot__c>();
            list<contact> contact_list = new list<contact>();
            for(lot__c lot:lotlist){
                contact_set.add(lot.Contact__c);
            }
            
            list<lot__c> lot_list = [select id,Contact__c from lot__c where Lot_Status__c != 'Settled' And Contact__c in:contact_set];
            
            for(lot__c lot:lot_list){
                lot_map.put(lot.Contact__c,lot);
            }
            
            
            for(id con:contact_set){
                contact con_obj = new contact();
                con_obj.id = con;
                if(lot_map.containskey(con)){
                    con_obj.Has_Open_Lot__c = true; 
                }else{
                    con_obj.Has_Open_Lot__c = false; 
                }
                
                contact_list.add(con_obj);  
            }
            
            
            if(!contact_list.isEmpty()){
                RecursiveTriggerHandler.skip_all_contact_trigger = true;
                update contact_list;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.update_open_lot_on_contact',object_id);             
            
        }
    }
    
    
    public static void buyout_offer_calculation(list<lot__c> lotlist)
    {
        id object_id;
        try{        
            set<id> opp_set = new set<id>();
            set<id> lot_set = new set<id>();
            list<Buyout_Offer_Settlement__c> buyout_offer_list = new list<Buyout_Offer_Settlement__c>();
            map<id,Buyout_Offer_Settlement__c> map_buyout = new map<id,Buyout_Offer_Settlement__c>();
            decimal calculation;
            map<id,AggregateResult> quote_calc_map = new map<id,AggregateResult>();
            
            for(lot__c lot:lotlist){
                if(lot.Lot_Status__c == 'Complete' && lot.Opportunity__c != null){
                    opp_set.add(lot.Opportunity__c);
                    lot_set.add(lot.id);
                }
            }
            if(!opp_set.isEmpty()){
                list<AggregateResult> quote_calc_list = [select MAX(id) quote_id
                                                         , AVG(Unit_Value_Manual__c) avg_unit_value
                                                         , master_item__c
                                                         , SUM(Quantity__c) quantity
                                                         , MAX(master_item__r.name) master_item_name
                                                         , MAX(CategoryConfig__c) category_name
                                                         , MAX(Lot__c) lot_no
                                                         from Quote_Calculation__c
                                                         where (CategoryConfig__r.name = 'PC - Laptop' 
                                                                OR CategoryConfig__r.name = 'PC - Desktop' 
                                                                OR CategoryConfig__r.name ='server - server') 
                                                         AND Opportunity__c in :opp_set
                                                         GROUP BY master_item__c];
                
                
                for(AggregateResult qot:quote_calc_list){
                    quote_calc_map.put((id)qot.get('master_item__c'),qot);
                }
            }
            List<AggregateResult> aggregate_asset=new List<AggregateResult>();
            List<Asset__c> asset_server_list=new List<Asset__c>();
            if(!lot_set.isEmpty()){
                aggregate_asset = [SELECT Count(Id) asset_count
                                   ,Model__c
                                   ,max(Lot_No__r.Name) lotname
                                   FROM Asset__c
                                   WHERE Lot_No__c IN :lot_set
                                   AND (Category_Config__r.name = 'PC - Laptop' OR Category_Config__r.name = 'PC - Desktop')
                                   GROUP BY Model__c];
                asset_server_list = [SELECT id
                                     , sold_price__c
                                     , Lot_No__r.Name
                                     , Model__c
                                     , Category_Config__c
                                     , (select id,sold_price__c from assets__r )
                                     FROM Asset__c
                                     WHERE Lot_No__c IN :lot_set
                                     AND (Category_Config__r.name = 'server - server')
                                     order by Model__c];
                
                list<Buyout_Offer_Settlement__c> buyout_list = [select id,Master_Item__c from Buyout_Offer_Settlement__c where lot__c in :lot_set];
                
                for(Buyout_Offer_Settlement__c bo:buyout_list){
                    map_buyout.put(bo.Master_Item__c,bo);
                }
            }
            string masterItem;
            double sum_of_asset;
            integer asset_size;
            
            map<id,Buyout_Offer_Settlement__c> buyout_map = new map<id,Buyout_Offer_Settlement__c>();
            
            for(asset__c ast:asset_server_list){ 
                if(masterItem != ast.Model__c){
                    sum_of_asset = 0;
                    asset_size = 0;
                }
                asset_size = asset_size + 1;
                if(quote_calc_map.containskey(ast.Model__c)){
                    sum_of_asset = sum_of_asset + ast.Sold_Price__c;
                    for(asset__c astchild:ast.assets__r){
                        sum_of_asset = sum_of_asset + astchild.Sold_Price__c;
                    } 
                    Buyout_Offer_Settlement__c buyout_Obj1 = new Buyout_Offer_Settlement__c();
                    if(map_buyout.containskey(ast.Model__c)){
                        buyout_Obj1.id = map_buyout.get(ast.Model__c).id;
                    }
                    buyout_Obj1.Name ='['+ast.Lot_No__r.Name+'] '+ quote_calc_map.get(ast.Model__c).get('master_item_name');
                    buyout_Obj1.Category_Config__c = (id)quote_calc_map.get(ast.Model__c).get('category_name');
                    buyout_Obj1.Master_Item__c = (id)quote_calc_map.get(ast.Model__c).get('master_item__c');
                    buyout_Obj1.Lot__c = (id)quote_calc_map.get(ast.Model__c).get('lot_no');
                    buyout_Obj1.Quote_Calculation__c = (id)quote_calc_map.get(ast.Model__c).get('quote_id');
                    buyout_Obj1.QuoteCalc_Price__c = (decimal)quote_calc_map.get(ast.Model__c).get('avg_unit_value');
                    buyout_Obj1.Count__c = asset_size;
                    buyout_Obj1.Expected_Count__c = (decimal)quote_calc_map.get(ast.Model__c).get('quantity');
                    buyout_Obj1.Total_Value__c = sum_of_asset;
                    buyout_obj1.Discrepancy__c=(decimal)quote_calc_map.get(ast.Model__c).get('quantity')- asset_size;
                    buyout_map.put(ast.Model__c,buyout_Obj1);
                }                 masterItem = ast.Model__c;  
            }
            for(Buyout_Offer_Settlement__c buy:buyout_map.values()){
                buyout_offer_list.add(buy);
            }
            string master_Item;
            
            for(AggregateResult aggr :aggregate_asset){
                if(quote_calc_map.containskey((id)aggr.get('Model__c'))){
                    calculation = (integer) aggr.get('asset_count') * (decimal)quote_calc_map.get((id)aggr.get('Model__c')).get('avg_unit_value') ;
                    
                    if(master_Item != (id)aggr.get('Model__c')){
                        Buyout_Offer_Settlement__c buyout_Obj = new Buyout_Offer_Settlement__c();
                        if(map_buyout.containskey((id)aggr.get('Model__c'))){
                            buyout_Obj.id = map_buyout.get((id)aggr.get('Model__c')).id;
                        }
                        buyout_Obj.Name = '['+aggr.get('lotname')+'] '+quote_calc_map.get((id)aggr.get('Model__c')).get('master_item_name');
                        buyout_Obj.Category_Config__c = (id)quote_calc_map.get((id)aggr.get('Model__c')).get('category_name');
                        buyout_Obj.Master_Item__c = (id)aggr.get('Model__c');
                        buyout_Obj.Lot__c = (id)quote_calc_map.get((id)aggr.get('Model__c')).get('lot_no');
                        buyout_Obj.Quote_Calculation__c = (id)quote_calc_map.get((id)aggr.get('Model__c')).get('quote_id');
                        buyout_Obj.QuoteCalc_Price__c = (decimal)quote_calc_map.get((id)aggr.get('Model__c')).get('avg_unit_value');
                        buyout_Obj.Count__c = (integer) aggr.get('asset_count');
                        buyout_Obj.Expected_Count__c = (decimal)quote_calc_map.get((id)aggr.get('Model__c')).get('quantity');    
                        buyout_Obj.Total_Value__c = calculation;
                        buyout_obj.Discrepancy__c=(decimal)quote_calc_map.get((id)aggr.get('Model__c')).get('quantity') -(integer) aggr.get('asset_count');
                        buyout_offer_list.add(buyout_Obj);
                    }  
                }
                master_Item = (id)aggr.get('Model__c');
            }
            
            if(!buyout_offer_list.isEmpty()){
                upsert buyout_offer_list;
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.buyout_offer_calculation',object_id);             
        }
    }
    Public static void lot_ser_Category_fee(list<lot__c> lot_list,map<id,lot__c> oldmap){
        id object_id;
        try{        
            Set<Id> set_acc_id= New Set<Id>();
            Set<Id> set_All_Lot_id= New Set<Id>();
            list<Lot_Service__c> listlotserviceinsert = new list<Lot_Service__c>();
            list<Lot_Service__c> listlotserviceupdate = new list<Lot_Service__c>();
            string account;
            for(Lot__c Lot:lot_list){
                if(Lot.Lot_Status__c =='Complete' && Lot.Lot_Status__c!=oldmap.get(Lot.id).Lot_Status__c){
                    account=lot.Account__c;
                    set_acc_id.add(Lot.Account__c);
                    set_All_Lot_id.add(Lot.Id);
                }
            }
            list<Contract__c> contracts =new List<Contract__c>();
            if(!set_acc_id.IsEmpty()){
                contracts =[Select Id, Account__c,Calculate_Settlement_by__c
                            , Use_Actual_Sold_Prices__c,Contract_Type__c
                            , Unit_Price__c,Category_Config__r.Name
                            , Logistics_Charge_Parameter__c
                            , Logistic_Percentage_Markup__c
                            , Master_Item__c
                            From Contract__c where Account__c=:set_acc_id
                            Or Default_contract__c=True];
            }
            Map<String,Contract__c> Map_Contract=New Map<String,Contract__c>();
            
            for(Contract__c contract:contracts)
            {
                string Search_String;
                if(contract.Contract_Type__c=='Category Config')
                {
                    Search_String=account+'_'+contract.Category_Config__c;
                }
                
                if(contract.account__c==null && !Map_Contract.containskey(Search_String))
                {
                    Map_Contract.put(Search_String,contract); 
                }
                
                if(contract.account__c!=null)
                {
                    Map_Contract.put(Search_String,contract);
                }
            }
            list<Lot_Service__c> list_lot_serv=new list<Lot_Service__c>();
            if(!set_All_Lot_id.isEmpty()){
                list_lot_serv =[select id, Description__c, Lot_Services__c,Service_Type__c from Lot_Service__c 
                                where Lot_Services__c =:set_All_Lot_id];
            }
            Map<String,String> map_lot_serv_description =new Map<String,String>();
            Map<String,String> map_lot_serv_type =new Map<String,String>();
            
            For(Lot_Service__c lot_serv:list_lot_serv)
            {
                string lot_descrip =lot_serv.Lot_Services__c+'_'+lot_serv.Description__c;
                string lot_serv_type =lot_serv.Lot_Services__c+'_'+lot_serv.Service_Type__c;
                map_lot_serv_description.put(lot_descrip,lot_serv.id);
                map_lot_serv_type.put(lot_serv_type,lot_serv.id);
            }
            List<AggregateResult> asset_agr =new list<AggregateResult>();
            if(!set_All_Lot_id.isEmpty()){
                asset_agr = [Select Count(ID) AssetId_Count,category_config__c,Lot_No__c,Max(AccountID__c) acc
                             from Asset__c
                             Where Lot_No__c =:set_All_Lot_id
                             Group by category_config__c,Lot_No__c];
            }
            List<Lot__c> Lot_List_update = New List<Lot__c>();
            
            For(Lot__c lot:lot_list){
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
                    
                    if(Map_Contract.ContainsKey(acc_Category) && !map_lot_serv_description.containskey(lot_descrip) )
                    {
                        listlotser.Lot_Services__c=lot.Id;
                        listlotser.Quantity__c=(Decimal)ast.get('AssetId_Count');
                        listlotser.Service_Type__c='Category Fee';
                        listlotser.Unit_Price__c=Map_Contract.get(acc_Category).Unit_Price__c;
                        listlotser.Description__c=Map_Contract.get(acc_Category).Category_Config__r.Name;
                        listlotserviceinsert.add(listlotser);
                    }
                    else if(Map_Contract.ContainsKey(acc_Category) && map_lot_serv_description.containskey(lot_descrip))
                    {
                        listlotserupdate1.id=map_lot_serv_description.get(lot_descrip);
                        listlotserupdate1.Quantity__c=(Decimal)ast.get('AssetId_Count');
                        listlotserupdate1.Service_Type__c='Category Fee';
                        listlotserupdate1.Unit_Price__c=Map_Contract.get(acc_Category).Unit_Price__c;
                        listlotserupdate1.Description__c=Map_Contract.get(acc_Category).Category_Config__r.Name;
                        listlotserviceupdate.add(listlotserupdate1);
                    }
                }
            }            
            if(!test.isRunningTest() && !listlotserviceinsert.isEmpty()){ 
                insert listlotserviceinsert;
            }            
            if(!test.isRunningTest() && !listlotserviceupdate.isEmpty())
            {
                update listlotserviceupdate;  
            }
        }
        catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.lot_ser_Category_fee',object_id);             
        }
    } 
    public static void last_update_razor(list<lot__c> lot_list,map<id,lot__c> oldmap, string call_From){
        id object_id;
        try{
            if(call_From == 'Insert'){
                for(lot__c lotobj:lot_list){
                    lotobj.Razor_Last_Updated__c = system.now();
                }   
            }else if(call_From == 'Update'){
                system.debug('at 2245');
                for(lot__c lotobj:lot_list){
                    If(lotobj.Work_Instruction__c !=oldmap.get(lotobj.id).Work_Instruction__c 
                       || lotobj.Shipping_Vendor__c !=oldmap.get(lotobj.id).Shipping_Vendor__c
                       ||lotobj.Pickup_Address__c !=oldmap.get(lotobj.id).Pickup_Address__c
                       ||lotobj.OwnerId !=oldmap.get(lotobj.id).OwnerId
                       ||lotobj.Estimated_Weight_lbs__c !=oldmap.get(lotobj.id).Estimated_Weight_lbs__c
                       ||lotobj.Contact__c !=oldmap.get(lotobj.id).Contact__c
                       ||lotobj.Account__c !=oldmap.get(lotobj.id).Account__c
                       ||lotobj.Calculate_Settlement_By__c !=oldmap.get(lotobj.id).Calculate_Settlement_By__c){
                           system.debug('at 2255');
                           lotobj.Razor_Last_Updated__c = system.now();
                           object_id = lotobj.id;
                       }   
                }
            }   
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.last_update_razor',object_id);
        }
        
    }
    
    public static void update_lot_last_settled_on_account(list<lot__c> lot_list,map<id,lot__c> oldmap){
        set<id> account_set = new set<id>();
        list<Account> account_list = new list<Account>();
        list<Account> updated_account_list = new list<Account>();
        for(lot__c current_lot:lot_list){
            if(current_lot.Lot_Status__c != oldmap.get(current_lot.id).Lot_Status__c 
               && current_lot.Lot_Status__c == 'Settled'){
                   account_set.add(current_lot.Account__c);
               } 
        }
        if(!account_set.isEmpty()){
            account_list = [select id ,name from account where id in:account_set];  
        }
        if(!account_list.isEmpty()){
            for(account acc:account_list){
                account acc_obj = new account();
                acc_obj.id = acc.id;
                acc_obj.Lot_Last_Settled__c = system.today();
                updated_account_list.add(acc_obj);
            }  
        }
        if(!updated_account_list.isEmpty()){
            update updated_account_list;
        }
        
    }
    public static void check_contact_before_insert(list<Lot__c> lot_list){
        Set<Id> Set_Contact =New Set<Id>();
        For(Lot__c current_lot:lot_list){
            Set_Contact.add(current_lot.Contact__c);
        }
        list<AccountContactRelation> list_account_contact =[select AccountId from AccountContactRelation where ContactId in:Set_Contact];
        Map<Id,Id> Map_account_relation=new Map<Id,Id>();
        For(AccountContactRelation acr:list_account_contact){
            Map_account_relation.put(acr.AccountId,acr.AccountId);
        }
        For(Lot__c current_lot:lot_list){
            if(!Map_account_relation.containskey(current_lot.Account__c)){
                current_lot.addError('Contact does not exist or there is no relationship between selected Account and Contact.');
            }
        }
    }
    public static void check_contact_before_update(list<Lot__c> lot_list,map<Id,Lot__c> old_map_lot){
        Set<Id> Set_Contact =New Set<Id>();
        For(Lot__c current_lot:lot_list){
            if(old_map_lot.get(current_lot.id).Contact__c!=current_lot.Contact__c){
                Set_Contact.add(current_lot.Contact__c);
            }
        }
        if(!Set_Contact.IsEmpty()){
            list<AccountContactRelation> list_account_contact =[select AccountId from AccountContactRelation where ContactId in:Set_Contact];
            Map<Id,Id> Map_account_relation=new Map<Id,Id>();
            For(AccountContactRelation acr:list_account_contact){
                Map_account_relation.put(acr.AccountId,acr.AccountId);
            }
            For(Lot__c current_lot:lot_list){
                if(!Map_account_relation.containskey(current_lot.Account__c)){
                    current_lot.addError('Contact does not exist or there is no relationship between selected Account and Contact.');
                }
            }
        }
    }
    public static void first_lot(List<Lot__c> new_lot_list,map<Id,Lot__c> New_Lot_Map){
        set<id>Set_of_account =new set<id>();
        List<Lot__c> new_lot_list_update =new List<Lot__c>();
        map<Id,Id> Map_acc_lot =new map<Id,Id>();
        for(Lot__c current_lot:new_lot_list){
            Set_of_account.add(current_lot.Account__c);
            Map_acc_lot.put(current_lot.Account__c,current_lot.id);
            System.debug('Map_acc_lot'+Map_acc_lot);
        }
        list<Account> list_account_update = new list<Account>();
        list<Account> list_account =[Select id, first_lot__c from Account where id in:Set_of_account And first_lot__c=null];
        list<lot__c> list_acc_lot =[Select id ,name,account__c from lot__c where account__c in:Set_of_account];
        map<Id,Id> map_acc1_lot =new map<Id,Id>();
        for(lot__c current_lot:list_acc_lot){
            if(!New_Lot_Map.containskey(current_lot.id)){
                map_acc1_lot.put(current_lot.Account__c,current_lot.id);
            }
        }
        if(!list_account.isEmpty()){
            for(Lot__c current_lot:new_lot_list){
                if(!map_acc1_lot.containskey(current_lot.Account__c)){
                    lot__c Lot_obj =new Lot__c();
                    Lot_obj.id=current_lot.id;
                    Lot_obj.First_Lot__c=true;
                    new_lot_list_update.add(Lot_obj);
                }
            }
            for(Account For_acc:list_account){
                if(!map_acc1_lot.containskey(For_acc.id)){
                    Account acc =new Account();
                    acc.id =For_acc.id;
                    acc.First_Lot__c =Map_acc_lot.get(For_acc.id);
                    system.debug('acc-----'+acc);
                    list_account_update.add(acc);
                }
            }
            if(!new_lot_list_update.isEmpty()){
                update new_lot_list_update;
            }
            if(!list_account_update.isEmpty()){
                update list_account_update;
            }
        }
    }
    public static void Make_lot_Owner_account_Owner(list<Lot__c> new_list_Lot){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            set<id> contact_set = new set<id>();
            set<id> user_set = new set<id>();
            map<id,id> accnt_map = new map<id,id>();
            map<id,Lot__c> lot_map =new map<id,Lot__c>();
            map<id,user> user_map = new map<id,user>();
            list<account> updated_acc_list = new list<account>();
            list<Contact> updated_con_list = new list<Contact>();
            for(Lot__c current_lot:new_list_Lot){
                accnt_set.add(current_lot.Account__c);
                contact_set.add(current_lot.Contact__c);
                user_set.add(current_lot.OwnerId);
                lot_map.put(current_lot.Account__c,current_lot);
                lot_map.put(current_lot.Contact__c,current_lot);
            }
            
            list<user> user_list = [select id,isactive from user where id in:user_set];
            for(user us:user_list){
                user_map.put(us.id,us);
            }
            for(account acc:[select id,ownerid from account where id in:accnt_set]){
                object_id=acc.id;
                if(lot_map.get(acc.id).ownerid != '0052E00000MpfmWQAR' && lot_map.get(acc.id).ownerid != '0052T00000AHATnQAP' 
                   &&  lot_map.get(acc.id).ownerid !=acc.OwnerId && user_map.get(lot_map.get(acc.id).ownerid).isactive == true){
                       account accobj = new account();
                       accobj.OwnerId = lot_map.get(acc.id).ownerid;
                       accobj.id = acc.id;
                       updated_acc_list.add(accobj);
                   }
            }
            for(Contact con:[select id,ownerid from Contact where id in:contact_set]){
                object_id=con.id;
                if(lot_map.get(con.id).ownerid != '0052E00000MpfmWQAR' && lot_map.get(con.id).ownerid != '0052T00000AHATnQAP' 
                   &&  lot_map.get(con.id).ownerid !=con.OwnerId && user_map.get(lot_map.get(con.id).ownerid).isactive == true){
                       Contact conobj = new Contact();
                       conobj.OwnerId = lot_map.get(con.id).ownerid;
                       conobj.id = con.id;
                       system.debug('at 2496');
                       updated_con_list.add(conobj);
                   }
            }
            
            if(!updated_acc_list.isEmpty()){
                update updated_acc_list;
            }
            if(!updated_con_list.isEmpty()){
                update updated_con_list;
            }
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.Make_lot_Owner_account_Owner',object_id);             
        }
    }
    
    public static void Make_lot_Owner_account_Owner_on_update(list<Lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        id object_id;
        try{
            set<id> accnt_set = new set<id>();
            set<id> contact_set = new set<id>();
            set<id> user_set = new set<id>();
            map<id,Lot__c> lot_map =new map<id,Lot__c>();
            map<id,user> user_map = new map<id,user>();
            list<sobject> updated_sobj_list = new list<sobject>();
            list<Contact> updated_con_list = new list<Contact>();
            for(Lot__c current_lot:new_list_Lot){
                if(current_lot.OwnerId != old_map_of_lot.get(current_lot.id).OwnerId || test.isrunningtest()){
                    accnt_set.add(current_lot.Account__c);
                    contact_set.add(current_lot.Contact__c);
                    user_set.add(current_lot.OwnerId);   
                }
                
                lot_map.put(current_lot.Account__c,current_lot);
                lot_map.put(current_lot.Contact__c,current_lot);
            }
            
            if(!user_set.isEmpty()){           
                list<user> user_list = [select id,isactive from user where id in:user_set];
                for(user us:user_list){
                    user_map.put(us.id,us);
                }
            }
            if(!accnt_set.isEmpty()){
                map<id,Account> accnt_map = new map<id,Account>([select id,ownerid,(select id from lots__r order by createddate desc limit 1) from account where id in:accnt_set]);
                for(lot__c lot:new_list_Lot){
                    //     object_id=acc.id;
                    if(lot.ownerid != '0052E00000MpfmWQAR' && lot.ownerid != '0052T00000AHATnQAP' 
                       &&  accnt_map.get(lot.account__c).ownerid !=lot.OwnerId && lot.id == accnt_map.get(lot.account__c).lots__r[0].id && user_map.get(lot_map.get(lot.account__c).ownerid).isactive == true){
                           account accobj = new account();
                           accobj.OwnerId = lot.ownerid;
                           accobj.id = lot.Account__c;
                           Contact conobj = new Contact();
                           conobj.OwnerId = lot.ownerid;
                           conobj.id = lot.Contact__c;
                           
                           updated_sobj_list.add(accobj);
                           updated_sobj_list.add(conobj);
                       }
                }  
            }
            
            if(!updated_sobj_list.isEmpty()){
                update updated_sobj_list;
            }
            
        }catch(Exception ex){
            error_log_notification.error_log_and_notification(ex,'lot_trigger_controller.Make_lot_Owner_account_Owner',object_id);             
        }
    }
    
    public static void Update_lot_status_based_on_logistics_stage(list<Lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        for(lot__c current_lot:new_list_Lot){
            if(current_lot.Logistics_Stage__c =='Picked Up' && current_lot.Logistics_Stage__c != old_map_of_lot.get(current_lot.id).Logistics_Stage__c){
                current_lot.Lot_Status__c = 'pending'; 
            }
        }
    }
    
    public static void submit_lot_approval(list<Lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        set<id> lot_set = new set<id>();
        list<asset__c> ast_list = new list<asset__c>();
        list<asset__c> asset_discrepancy_list = new list<asset__c>();
        list<lot__c> update_lot_list = new list<lot__c>();
        map<id,string> lot_status_map = new map<id,string>();
        map<id,id> lot_map = new map<id,id>();
        map<id,string> lot_map_for_mail = new map<id,string>();
        list<string> send_to = new list<string>();
        integer row_ctr = 0;
        string label_value;
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        for(lot__c lot: new_list_Lot){
            if(lot.Lot_Status__c != old_map_of_lot.get(lot.id).Lot_Status__c && lot.Lot_Status__c == 'Settled' 
               && lot.Pending_For_Approval__c == false){
                   lot_set.add(lot.id);
                   lot_status_map.put(lot.id,old_map_of_lot.get(lot.id).Lot_Status__c); 
               } 
        }        
        if(!lot_set.isEmpty()){
            ast_list = [Select id,name,Sold_Price__c,FMV_for_Settlement__c,lot_no__c,Lot_No__r.name from asset__c where lot_no__c in:lot_set ]; 
        }
        
        system.debug('ast_list '+ast_list);
        if(!ast_list.isEmpty()){
            for(asset__c ast:ast_list){
                if(ast.Sold_Price__c != ast.FMV_for_Settlement__c){
                  //  if(ast.Sold_Price__c != 0  && ast.Sold_Price__c != null){ //Modified by Pradeep Barla for 1041
                           asset_discrepancy_list.add(ast);
                           lot_map.put(ast.Lot_No__c,ast.Lot_No__c);
                           lot_map_for_mail.put(ast.Lot_No__c,ast.Lot_No__r.name);
                      // }  //Modified by Pradeep Barla for 1041
                } 
            }
        }
        system.debug('lot_map_for_mail '+lot_map_for_mail);
        label_value = label.Lot_Approval_Mail;
        send_to =  label_value.split(',');
        if(!lot_map_for_mail.isEmpty()){
            for(id lot: lot_map.keyset()){
                system.debug('mail ana chahye');
                string email_body = '';
                email_body+=  'To Approve the Lot,Click on the link'+label.Lot_received_alert+'lightning/action/quick/Lot__c.Lot_Approval?objectApiName&context=RECORD_DETAIL&recordId='+lot+'&backgroundContext=%2Flightning%2Fr%2FLot__c%2F'+lot+'%2Fview';
                email_body+='>'+lot_map_for_mail.get(lot)+'</a><br/>';
                
                string Subject = 'Lot Discrepany';       
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();                
                mail.setSubject(Subject);
                mail.setToAddresses(send_to);
                mail.setHtmlBody(email_body);
                maillist.add(mail);
                if(maillist.size() > 0){
                    messaging.sendEmail(maillist);
                }                
            }
        }
        
        system.debug('asset_discrepancy_list '+asset_discrepancy_list);
        if(!lot_set.isEmpty()){
            for(id lot: lot_map.keyset()){
                lot__c lot_obj = new lot__c();
                lot_obj.id = lot;
                lot_obj.Approval_Required__c = true;
                lot_obj.Pending_For_Approval__c = true;
                lot_obj.Lot_Status__c = lot_status_map.get(lot);
                lot_obj.isSettled__c = false;
                update_lot_list.add(lot_obj);
            } 
        }
        
        if(!update_lot_list.isEmpty()){
            update update_lot_list;
            for(lot__c lot:update_lot_list){
                Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
                req1.setComments('Lot Submitted for approval');
                req1.setObjectId(lot.id);
                Approval.ProcessResult approvalResult = Approval.process(req1);
            }
        }
    }
    
    public static void update_AR_AP_contact(list<Lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        
        set<id> contact_set = new set<id>();
        map<string,id> contact_map = new map<string,id>();        
        list<contact>  contact_AR_list = new list<contact>();
        list<contact>  contact_AP_list = new list<contact>();
        list<contact> update_contact_list = new list<contact>();
        for(Lot__c lot:new_list_Lot){
            
            if(lot.AR_Contact__c != old_map_of_lot.get(lot.id).AR_Contact__c && lot.AR_Contact__c != null){
               contact_set.add(lot.AR_Contact__c);
                contact_map.put(lot.AR_Contact__c+'-AR',lot.AR_Contact__c);
            }if(lot.AP_Contact__c != old_map_of_lot.get(lot.id).AP_Contact__c && lot.AP_Contact__c != null){
               contact_set.add(lot.AP_Contact__c);
               contact_map.put(lot.AP_Contact__c+'-AP',lot.AP_Contact__c); 
            }
        }
        
        if(!contact_set.isEmpty()){
           contact_AR_list = [select id,name,Is_AR_Contact__c,Is_AP_Contact__c from contact where id in:contact_set]; 
        }
        
        if(!contact_AR_list.isEmpty()){
            for(contact con:contact_AR_list){
                contact con_obj = new contact();
                if(contact_map.containskey(con.id+'-AR') && con.Is_AR_Contact__c == false){
                    con_obj.Is_AR_Contact__c = true;
                }if(contact_map.containskey(con.id+'-AP') && con.Is_AP_Contact__c == false){
                    con_obj.Is_AP_Contact__c = true;    
                }    
                    con_obj.id = con.id;
                    update_contact_list.add(con_obj);              
            } 
        }
        
        
        if(!update_contact_list.isEmpty()){
           system.debug('update_contact_list '+update_contact_list); 
           update update_contact_list; 
        }
        
    }
    
    public static void update_lot_AR_AP_contact(list<Lot__c> new_list_Lot){
      set<id> accnt_set = new set<id>();
      set<id> contact_set = new set<id>();
      list<contact> contact_list = new list<contact>();
      map<string,contact> contact_map = new map<string,contact>();  
        for(lot__c lot:new_list_Lot){
            if(lot.AR_Contact__c ==null || lot.AP_Contact__c ==null){ 
                 accnt_set.add(lot.Account__c);
                contact_set.add(lot.Contact__c);
            }            
        }
        
        if(!accnt_set.isEmpty()){
            contact_list = [select id,name,AccountId,Is_AP_Contact__c ,Is_AR_Contact__c  from contact 
                            where AccountId in:accnt_set
                            AND id not in:contact_set
                            AND ((Is_AP_Contact__c =true) 
                                 OR (Is_AR_Contact__c =true))
                              ];
            
            for(contact con:contact_list){
                if(con.Is_AP_Contact__c == true){
                   contact_map.put(con.AccountId+'-AP',con);  
                }if(con.Is_AR_Contact__c == true){
                   contact_map.put(con.AccountId+'-AR',con);  
                }
               
            }
            system.debug('contact_map '+contact_map);
        }
        
        if(!contact_map.isEmpty()){
            for(lot__c lot:new_list_Lot){
                if(contact_map.get(lot.Account__c+'-AP').Is_AP_Contact__c == true && lot.AP_Contact__c == null){
                   lot.AP_Contact__c = contact_map.get(lot.Account__c+'-AP').Id;   
                }if(contact_map.get(lot.Account__c+'-AR').Is_AR_Contact__c == true && lot.AR_Contact__c == null){
                   lot.AR_Contact__c = contact_map.get(lot.Account__c+'-AR').Id;   
                }    
            }           
        }
    }
    
    
  /*  
      public static void Lot_financial_and_service_validation(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        for(lot__c current_lot:new_list_Lot){
            if((current_lot.Lot_Status__c == 'Settled' 
               	&& current_lot.Lot_Status__c ==old_map_of_lot.get(current_lot.id).Lot_Status__c)
                || (current_lot.Settled_Freeze__c == true && old_map_of_lot.get(current_lot.id).Settled_Freeze__c ==false)
              	||old_map_of_lot.get(current_lot.id).Lot_Status__c =='Settled'){
                current_lot.adderror('Changes are not allowed as Lot has been Freezed');
            }
        }
    }
   
   */ 
 /*   
    public static void Lot_financial_and_srvice_validation(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        for(lot__c current_lot:new_list_Lot){
            if(old_map_of_lot.get(current_lot.id).Lot_Status__c == 'Settled' && old_map_of_lot.get(current_lot.id).Settled_Freeze__c == true){
                current_lot.adderror('Changes are not allowed as Lot has been Frozen');
            }
        }
    }
  */
       
     public static void update_lot_wfh(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        for(lot__c current_lot:new_list_Lot){
            if(current_lot.Lot_Status__c == 'Settled' 
               && current_lot.Lot_Status__c !=old_map_of_lot.get(current_lot.id).Lot_Status__c){
                   current_lot.isWFHLotActive__c = false;  
               }
        }
    }
 /*  
    public static void update_lot_settlement_email(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        set<id> contact_set = new set<id>();
        list<contact> contact_list = new list<contact>();
        list<lot__c> new_lot_list = new list<lot__c>();
        list<string> pdf_to_send = new list<string>();
         list<string> email_address_list = new list<string>();
        map<id,string> contact_map = new map<id,string>();
        for(lot__c lot:new_list_Lot){
            if(lot.Lot_Status__c != old_map_of_lot.get(lot.id).Lot_Status__c && 
               lot.Lot_Status__c == 'Settled'){
                   new_lot_list.add(lot);
                   system.debug('new_lot_list '+new_lot_list);
                   system.debug('Settlement_Amount__c '+lot.Cur_Settlement_Amount__c);
                   system.debug('Internal_Brand__c '+lot.Internal_Brand__c);
                   if(lot.Cur_Settlement_Amount__c < 0 && lot.Internal_Brand__c =='Avail Recovery'){
                       system.debug('inside settlement ');
                        
                       contact_set.add(lot.Contact__c);
                       contact_set.add(lot.AP_Contact__c);
                       pdf_to_send.add('Avail Disposal Settlement');
                       email_address_list.add(lot.Settlement_Email__c);
                   }else if(lot.Cur_Settlement_Amount__c < 0 && lot.Internal_Brand__c =='Teladvance'){
                       contact_set.add(lot.Contact__c);
                       contact_set.add(lot.AP_Contact__c);                      
                       email_address_list.add(lot.Settlement_Email__c);  
                   }else if(lot.Cur_Settlement_Amount__c >0){
                       contact_set.add(lot.Contact__c);
                       contact_set.add(lot.AP_Contact__c);                      
                       email_address_list.add(lot.Settlement_Email__c);  
                   }else if(lot.Cur_Settlement_Amount__c == 0){
                       contact_set.add(lot.Contact__c);                                          
                       email_address_list.add(lot.Settlement_Email__c);  
                   }   
                   
               }
        }
           system.debug('email_address_list at 2826 '+email_address_list);
        if(!contact_set.isEmpty()){
           contact_list = [select id,name,email from contact where id in:contact_set];
            for(contact con:contact_list){
                email_address_list.add(con.email);
                contact_map.put(con.id,con.Email);
            }
        }
        if(test.isRunningTest()){
           email_address_list.add('xyz@xyz.com'); 
        }
        
       
         if(!new_lot_list.isEmpty()){
                system.debug('batch run');
                system.debug('email_address_list '+email_address_list);
                Database.executebatch(new batch_upload_lot_invoice(new_lot_list,pdf_to_send,email_address_list), 200); 
            }    
    }
    
   
    public static void get_invoice_mail(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        list<lot__c> lotlist = new list<lot__c>();
        for(lot__c lot:new_list_Lot){
            if(lot.Lot_Status__c != old_map_of_lot.get(lot.id).Lot_Status__c && 
               lot.Lot_Status__c == 'Settled'  && lot.Invoice_Email_Date__c == null ){ // 
               lotlist.add(lot);
               }
    }
        if(!lotlist.isEmpty()){
    //       Database.executebatch(new batch_email_lot_reports(lotlist), 200);  
        }
             
    }
 
 */
 /*   
    public static void Lot_financial_and_service_validation(list<lot__c> new_list_Lot,map<id,lot__c> old_map_of_lot){
        set<id> lot_id = new set<id>();
        id loggedin_user_id = UserInfo.getUserId();       
        user user_obj = [select id,name,state from user where id =:loggedin_user_id];
        
        for(lot__c current_lot:new_list_Lot){
            if(current_lot.Lot_Status__c == 'Settled' && current_lot.Settled_Freeze__c == true){
                if(current_lot.Actual_Shipping_Charges__c !=old_map_of_lot.get(current_lot.id).Actual_Shipping_Charges__c 
                  || current_lot.Buyout_Offer__c !=old_map_of_lot.get(current_lot.id).Buyout_Offer__c 
                  ||current_lot.Actual_Shipping_Charges__c !=old_map_of_lot.get(current_lot.id).Actual_Shipping_Charges__c 
                  || current_lot.Total_Acquisition_Cost_RO__c !=old_map_of_lot.get(current_lot.id).Total_Acquisition_Cost_RO__c 
                  || current_lot.Lot_Services_Total__c !=old_map_of_lot.get(current_lot.id).Lot_Services_Total__c 
                  || current_lot.Additional_Service_Cost__c !=old_map_of_lot.get(current_lot.id).Additional_Service_Cost__c 
                  || current_lot.Secondary_Shipping_Vendor_Actual_Charges__c !=old_map_of_lot.get(current_lot.id).Secondary_Shipping_Vendor_Actual_Charges__c
                  || current_lot.Buyout_Offer__c !=old_map_of_lot.get(current_lot.id).Buyout_Offer__c 
                  ||current_lot.New_Settlement_Amount__c !=old_map_of_lot.get(current_lot.id).New_Settlement_Amount__c 
                  || current_lot.Actual_Price_to_Downstream__c !=old_map_of_lot.get(current_lot.id).Actual_Price_to_Downstream__c 
                  || current_lot.Lot_Services_Total__c !=old_map_of_lot.get(current_lot.id).Lot_Services_Total__c 
                  || current_lot.Additional_Service_Cost__c !=old_map_of_lot.get(current_lot.id).Additional_Service_Cost__c 
                  || current_lot.Secondary_Shipping_Vendor_Actual_Charges__c !=old_map_of_lot.get(current_lot.id).Secondary_Shipping_Vendor_Actual_Charges__c){
                    current_lot.adderror('Lot is Settled and has also been freezed thus both Lot Service and Lot Financial neither can be Created nor Updated');
                }
            }
        }                
    }
*/
    
    /*   
public static void Lot_processing_centre_validation(list<lot__c> new_list_Lot){
set<id> lot_id = new set<id>();
id loggedin_user_id = UserInfo.getUserId();       
user user_obj = [select id,name,state from user where id =:loggedin_user_id];

for(lot__c current_lot:new_list_Lot){
if(user_obj.State != null && user_obj.State != current_lot.Processing_Center__c ){
current_lot.adderror('This Lot is not in your Processing Center');
}  
}                
}
*/   
    
    
}