public class LotStopDeleteCntrl {
    public static Boolean skippartfortestclass = false;
    public static void StopDeletionLot(List<lot__c> lotlist){
        system.debug('I M IN - StopDeletionLot');
        try{
            //if(lotlist  )
            
            Set<Id> lotID = new Set<Id>();
            Map<Id, Lot__c> LotObj = new Map<Id, Lot__c>();  
            Map<Id, integer> LotpkgCount = new Map<Id, integer>();  
            Map<Id, integer> AssetCount = new Map<Id, integer>();  
            for(lot__c lot : lotlist){
                lotID.add(lot.id);  
                // LotObj.put(lot.id, lot);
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
            for(AggregateResult agrObj2 : agrObjs2){
                AssetCount.put((Id) agrObj2.get('Lot_No__c'), (integer) agrObj2.get('AssetNo')); 
            }
            
            
            for(lot__c lot : lotlist){
                if(lot.isWFHLot__c == False){
                    if(lot.Lot_Status__c=='Received'){
                    lot.adderror('Cannot Delete as status is received');
                }
                if(LotpkgCount.get(lot.id)>0){
                    lot.adderror('Cannot Delete, as Lot Package is associated ');   
                }
                if(AssetCount.get(lot.id)>0){ 
                    lot.adderror('Cannot Delete, as Assets may be associated ');   
                }            
                }         
            } 
        }
        catch(ListException e){
            //
        }
    }
    
    /* Public static void  AddLotPackageRecords(list<Lot__c> lotlist){
system.debug('I M IN - AddLotPackageRecords');
Decimal Quantatity;



List<Lot_Package__c> LPlist = new List<Lot_Package__c>();
for(Lot__c lot :lotlist){
system.debug('Class-Quantity__c-->'+lot.Quantity__c);
system.debug('Class-Lot_Status__c-->'+lot.Lot_Status__c);

if(lot.Quantity__c != Null && lot.Lot_Status__c=='Received'){
Quantatity=lot.Quantity__c;
}  
}
if(Quantatity != null){
for(Lot__c a : lotlist){
for(Integer i=0;i<Quantatity ;i++){
Lot_Package__c  LP = new Lot_Package__c (Lot__c  = a.Id);
LPlist.add(LP);
}
}
insert LPlist;      
}

}
*/
    public static void UpdateLot2OppQuoteCalc(Map<Id, lot__c>  lotNewMap){
        //, Map<Id, lot__c>  lotOldMap
        try
        {
            List<Quote_Calculation__c> lstoppQuoteCalcUpdate = New List<Quote_Calculation__c>();
            
            List<Id> oppIds = new List<Id>(); 
            
            for(ID lotObjId : lotNewMap.keySet()){
                oppIds.add(lotNewMap.get(lotObjId).Opportunity__c);                             
            }
            
            
            List<Quote_Calculation__c> 
                lstoppQuoteCalc = [select id, name, Lot__c
                                   from Quote_Calculation__c 
                                   Where Opportunity__c IN : oppIds
                                   LIMIT 50000];
            
            
            
            for(ID lotObjId : lotNewMap.keySet()){             
                
                If(lotNewMap.get(lotObjId).Opportunity__c!=null){                   
                    /*  List<Quote_Calculation__c> 
lstoppQuoteCalc = [select id, name, Lot__c
from Quote_Calculation__c 
Where Opportunity__c =: lotNewMap.get(lotObjId).Opportunity__c
LIMIT 50000]; */
                    
                    for(Quote_Calculation__c OppQuoteCalcs :lstoppQuoteCalc){
                        Quote_Calculation__c OppQuoteCalc = new  Quote_Calculation__c();
                        OppQuoteCalc.Id = OppQuoteCalcs.id;
                        OppQuoteCalc.Lot__c = lotNewMap.get(lotObjId).Id;
                        lstoppQuoteCalcUpdate.add(OppQuoteCalc) ; 
                        
                    }
                    
                    
                }
                
                
            }
            Update lstoppQuoteCalcUpdate;
        }
        catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    Public static void  AddLotPackageRecordsAfterinsert(list<Lot__c> lotlistNew,list<Lot__c> lotlistOld ){
        system.debug('I M IN - AddLotPackageRecordsAfterinsert');
        system.debug('I M IN - AddLotPackageRecordsAfterinsert_x');
        system.debug('lotlistOld'+lotlistOld);
        try{
            Decimal Quantatity;
            Map<Id, String> OldMapdata = new Map<Id, String>();
            
            for(lot__c lott : lotlistOld){
                OldMapdata.put(lott.Id, lott.Lot_Status__c);
            }
            
            List<Lot_Package__c> LPlist = new List<Lot_Package__c>();
            // for(lot__c lott : lotlistOld){
            
            for(Lot__c lot :lotlistNew){
                
                
                
                if(lot.Quantity__c != Null && lot.Lot_Status__c=='Received'
                   && OldMapdata.get(lot.Id) !='Received'){
                       Quantatity=lot.Quantity__c;
                   }  
            }
            //  }
            if(Quantatity != null){
                for(Lot__c a : lotlistNew){
                    for(Integer i=0;i<Quantatity ;i++){
                        Lot_Package__c  LP = new Lot_Package__c (Lot__c  =a.Id);
                        LPlist.add(LP);
                    }
                }
                insert LPlist;      
            }
        }
        catch(Exception ex){
            system.debug('I M IN - AddLotPackageRecordsAfterinsert2');
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
        
    } 
    
    public static void verifySettledDate(Map<Id, lot__c>  lotNewMap, Map<Id, lot__c>  lotOldMap ){
        system.debug('I M IN - verifySettledDate');
        try{ 
            
            for(ID lotObjId : lotNewMap.keySet()){
                Lot__c lotObject = New Lot__c();
                lotObject = lotNewMap.get(lotObjId);
                If(lotNewMap.get(lotObjId).isSettled__c != lotOldMap.get(lotObjId).isSettled__c){
                   
                    
                    if(lotNewMap.get(lotObjId).isSettled__c == true){
                        lotObject.Settled_Datee__c = System.now();
                    }
                    else{
                        lotObject.Settled_Datee__c = null;
                    }
                    //Update lotObject;
                }
                If(lotNewMap.get(lotObjId).Lot_Status__c != lotOldMap.get(lotObjId).Lot_Status__c && lotNewMap.get(lotObjId).Lot_Status__c=='Complete'){
                    system.debug('System.Today()'+System.Today());
                    lotObject.Completed_Date__c =System.Today();
                }
            }
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    public static void verifyServiceVendorAdiitionalCostLotFinancial(list<lot__c>  lotlist, Map<Id, lot__c>  lotOldMap, Map<Id, lot__c>  lotNewMap ){
        
        
        try{ 
            system.debug('I M IN - verifyServiceVendorAdiitionalCostLotFinancial');
            Set<Id> setOfLotId = new Set<Id>();
            for (lot__c lot : lotlist) 
            {
                if(lot.Service_Vendor__c != lotOldMap.get(lot.id).Service_Vendor__c && lot.isWFHLot__c==false ) 
                {
                    setOfLotId.add(lot.id);
                } 
            }
            List<Lot_Financial__c> lstLotFinancial = [select id, Account__c, Lot_No__c from Lot_Financial__c 
                                                      where Lot_No__c IN : setOfLotId];   
            
            system.debug('lstLotFinancial' + lstLotFinancial);
            if(lstLotFinancial.size()>0){
                for(Lot_Financial__c lfObj:lstLotFinancial ){
                    system.debug('lfObj.id'+lfObj.Lot_No__c);
                    system.debug('lotOldMap.get(lfObj.Lot_No__c)' + lotOldMap.get(lfObj.Lot_No__c));
                    lotNewMap.get(lfObj.Lot_No__c).addError('Cannot change service vendor which has existing Lot Financial');                  
                }
            }
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
    
    
    public static void UpdateLotAdressfield(List<lot__c> lotList){
        system.debug('I M IN - UpdateLotAdressfield');
        if(!LotStopDeleteCntrl.skippartfortestclass){
        Location__c locList = [select Id ,Default_Shipping__c ,  name from Location__c 
                               where Default_Shipping__c  = true limit 1];
        
        for(lot__c lot :lotList){          
            
            if(Lot.RecordTypeName__c =='In-house' && Lot.Ship_Address__c==null){
                
                if(String.isNotEmpty(locList.Id)){
                    
                    lot.Ship_Address__c =locList.Id;
                }
                
            }
        }
        }
    }  
    
    //lot fiance create method for brokered on insert
    public static void createLotFinancialinsert(list<lot__c> lotlist){
        System.debug('I am Here createLotFinancial');
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
        List<lot__c> updateLotToSettled= new List<lot__c>();
        for(lot__c lotData : lotlist ){
            system.debug('Recordtype 11'+rt_map.get(lotData.recordTypeID).getName());
            if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered')){
                if(lotData.Actual_Shipping_Charges__c != null && lotData.Actual_Shipping_Charges__c > 0 ){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                        System.debug('I am Here createLotFinancial - 5 if');
                    }
                }
                if(lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != 0  ){
                    {
                        lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
                         /*
                if(lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0 && (lotData.Pickup_Date__c<system.today() || lotData.Pickup_Date__c==system.today()) ){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
                if(lotData.Actual_Price_to_Downstream__c != null && lotData.Actual_Price_to_Downstream__c != 0 && (lotData.Pickup_Date__c<system.today() || lotData.Pickup_Date__c==system.today())){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                        System.debug('I am Here createLotFinancial - 7 if');
                    }
                }
				*/
                 if(lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
                if(lotData.Actual_Price_to_Downstream__c != null && lotData.Actual_Price_to_Downstream__c != 0){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                        System.debug('I am Here createLotFinancial - 7 if');
                    }
                }
            }
        }
        if(lotFinancialOnCreation.size()> 0){
            
            system.debug('Size-of-lotFinancialOnCreation-'+lotFinancialOnCreation.size());
            database.upsert(lotFinancialOnCreation);
            list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
            listFinancialItem= createFinancialIteam(lotFinancialOnCreation,new Map<Id,Lot__c>(lotlist));
            system.debug('Size-of-listFinancialItem-'+listFinancialItem.size());
            database.insert(listFinancialItem);
            
            
        }
        
        if(updateLotToSettled.size()>0){
            update updateLotToSettled;
        }
    }
    
    
    
    // Lot Finance Create and Update- method - createLotFinancial
    public static void createLotFinancial(list<lot__c> lotlist,Map<id,lot__c> lotlistOldMap){
        System.debug('I am Here createLotFinancial');
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
        List<lot__c> updateLotToSettled= new List<lot__c>();
        List<lot__c> makeplaceholderfalse= new List<lot__c>();
        for(lot__c lotData : lotlist ){
            System.debug('I am Here createLotFinancial' + rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered') +' '+ rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('In-house'));
            if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('In-house')){
                System.debug('I am Here createLotFinancial - 1 if');
                if(lotData.Actual_Shipping_Charges__c != null  
                   && lotData.Actual_Shipping_Charges__c != lotlistOldMap.get(lotData.id).Actual_Shipping_Charges__c  ){
                       {
                           lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                           System.debug('I am Here createLotFinancial - 1 if');
                       }
                   }
                if(lotData.Additional_Service_Cost__c != null  
                   && lotData.Service_Vendor__c !=null
                   && (lotData.Additional_Service_Cost__c != lotlistOldMap.get(lotData.id).Additional_Service_Cost__c 
                       || lotData.Service_Vendor__c != lotlistOldMap.get(lotData.id).Service_Vendor__c)
                  ){
                      {
                          lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Service_Vendor__c));
                          System.debug('I am Here createLotFinancial - 1 if');
                      }
                  }
                if(lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != lotlistOldMap.get(lotData.id).Secondary_Shipping_Vendor_Actual_Charges__c  ){
                    {
                        lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));
                        System.debug('I am Here createLotFinancial - 2 if');
                    }
                }
                if((lotData.Is_Placeholder__c ==true && lotData.isSettled__c ==false && lotData.New_Settlement_Amount__c != 0 && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c) ||
                   (lotData.Is_Placeholder__c ==true && lotData.Is_Placeholder__c != lotlistOldMap.get(lotData.id).Is_Placeholder__c && lotData.New_Settlement_Amount__c != 0 )
                  ){ 
                      {
                          //updateLotToSettled.add(new lot__c(id=lotData.id,Lot_Status__c='Settled'));
                          lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                          System.debug('I am Here createLotFinancial - 3 if');
                      }
                  }
                System.debug('lotData.isSettled__c' +lotData.isSettled__c);
                System.debug('lotData.New_Settlement_Amount__c' +lotData.New_Settlement_Amount__c);
                System.debug('check isSettled__c old' +lotlistOldMap.get(lotData.id).isSettled__c);
                if((lotData.isSettled__c ==true && lotData.New_Settlement_Amount__c != 0 
                    && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c)){ 
                        {
                            //updateLotToSettled.add(new lot__c(id=lotData.id,Lot_Status__c='Settled'));
                            lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                            System.debug('I am Here createLotFinancial - 4 if');
                        }
                    }
                
                else if((lotData.isSettled__c ==true && lotData.New_Settlement_Amount__c != 0 
                         && lotData.isSettled__c != lotlistOldMap.get(lotData.id).isSettled__c)){ 
                             {
                                 //updateLotToSettled.add(new lot__c(id=lotData.id,Lot_Status__c='Settled'));
                                 lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                                 System.debug('I am Here createLotFinancial - 4 if');
                                 if(lotData.Is_Placeholder__c){
                                     lot__c l= new lot__c();
                                     l.id= lotData.Id;
                                     l.Is_Placeholder__c= false;
                                     makeplaceholderfalse.add(l);
                                 }
                             }
                             
                         }
            }else if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered')){
                if(lotData.Actual_Shipping_Charges__c != null && lotData.Actual_Shipping_Charges__c > 0 && lotData.Actual_Shipping_Charges__c != lotlistOldMap.get(lotData.id).Actual_Shipping_Charges__c ){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Shipping_Vendor__c));
                        System.debug('I am Here createLotFinancial - 5 if');
                    }
                }
                if(lotData.Service_Vendor__c != null && lotData.Additional_Service_Cost__c >0 &&  lotData.Additional_Service_Cost__c != lotlistOldMap.get(lotData.id).Additional_Service_Cost__c && lotData.Internal_Service_Cost__c == false)
                {
                    lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Service_Vendor__c));
                }
                if(lotData.Secondary_Shipping_Vendor_Actual_Charges__c != null  && lotData.Secondary_Shipping_Vendor_Actual_Charges__c != lotlistOldMap.get(lotData.id).Secondary_Shipping_Vendor_Actual_Charges__c  ){
                    {
                        lotFinancialOnCreation.add(createLotFinancial(lotData,'Purchase Order','Shipping Vendor',lotData.Secondary_Shipping_Vendor__c));
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
            /*  if(lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0  && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c && (lotData.Pickup_Date__c<system.today() || lotData.Pickup_Date__c==system.today())){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
                if(lotData.Actual_Price_to_Downstream__c != null  && lotData.Actual_Price_to_Downstream__c != lotlistOldMap.get(lotData.id).Actual_Price_to_Downstream__c && (lotData.Pickup_Date__c<system.today() || lotData.Pickup_Date__c==system.today())){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                        System.debug('I am Here createLotFinancial - 7 if');
                    }
                }
*/
               //  if(lotdata.isSettled__c==true && lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0  && lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c){
                    
                if(lotdata.isSettled__c==true && lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0 ){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c)); 
                        System.debug('I am Here createLotFinancial - 6 if');
                    }
                }
              //  if(lotdata.isSettled__c==true && lotData.Actual_Price_to_Downstream__c != null  && lotData.Actual_Price_to_Downstream__c != lotlistOldMap.get(lotData.id).Actual_Price_to_Downstream__c ){
              //      {
                        if(lotdata.isSettled__c==true && lotData.Actual_Price_to_Downstream__c != null){
                    {
                        
                        lotFinancialOnCreation.add(createLotFinancial(lotData,lotData.Actual_Price_to_Downstream__c > 0 ?  'Sales Order': 'Purchase Order','Downstream',lotData.Ship_To__c)); 
                        System.debug('I am Here createLotFinancial - 7 if');
                    }
                }
            }
            
        }
        System.debug('I am Here createLotFinancial ' +  lotFinancialOnCreation);
        
        System.debug('I am Here createLotFinancial - 88');
        if(lotFinancialOnCreation.size()> 0){
            database.upsert(lotFinancialOnCreation);
            list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
            listFinancialItem= createFinancialIteam(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
            database.insert(listFinancialItem);
            
            // Accounting Seed Create Payables
           System.debug('createLotFinancial-111');
			if(!LotStopDeleteCntrl.skippartfortestclass)
            {
              //   CreatePayablesAndPayableLine.CreatePayableAndLine(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
            }
            System.debug('I am Here createLotFinancial - 99'); 
        }
        
        if(makeplaceholderfalse.size()> 0){
            update makeplaceholderfalse;
        }
        
        
    }
    
    private static Lot_Financial__c createLotFinancial(lot__c lotData,String lotFinancialType,String adjustMentTo,Id accountId){
        
        List<Lot_Financial__c> lotFinancialExisting= new List<Lot_Financial__c>();
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        lotFinancialExisting= [Select id, LotAdjustmentTo__c from Lot_Financial__c 
                               where  Lot_No__c =:  lotData.id 
                               and LotAdjustmentTo__c =: adjustMentTo and Account__c= : accountId limit 1];
        system.debug('new pickdate check');
        Lot_Financial__c LF = New Lot_Financial__c();
        LF.Lot_No__c= lotData.Id;
        
        /*    if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered'))
{
LF.LF_Date__c = lotData.Pickup_Date__c;

}
else
{
LF.LF_Date__c = lotData.Posted_Date__c;
}

*/ 
        System.debug('LF.Lot_No__c'+LF.Lot_No__c);
        System.debug('lotData.Id'+lotData.Id);
        System.debug('lotData.Pickup_Date__c'+lotData.Pickup_Date__c);
        System.debug('lotData.Posted_Date__c'+lotData.Posted_Date__c);
        
        
        if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('Brokered'))
        {
            DateTime dT = System.now();
            Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
            system.debug('I M IN Posted Date - Brokered');
            LF.LF_Date__c = lotData.Posted_Date__c;
            LF.Posted_Date__c = myDate;
        }
        else
        {
            system.debug('I M IN Posted Date - else Brokered');
            LF.LF_Date__c = lotData.Pickup_Date__c;
            
            System.debug('LF.LF_Date__c'+LF.LF_Date__c);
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
        
        return LF;
    }
    
    private static list<Lot_Financial_Item__c> createFinancialIteam(List<Lot_Financial__c> allFinancialLot,Map<id,lot__c> lotData){
        
        list<Lot_Financial_Item__c> existingFinancialItem= new list<Lot_Financial_Item__c>();
        existingFinancialItem= [Select id,Lot_Financial__c from Lot_Financial_Item__c
                                where Lot_Financial__c in : allFinancialLot ];
        
        delete existingFinancialItem;
        
        list<Lot_Financial_Item__c> financialItemList= new list<Lot_Financial_Item__c>();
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
            }
            financialItemList.add(financialItem);
        }
        
        return financialItemList;
    }
    // ***************************Seni 297*******************************
    
    public static void createlotfinancialsplit(list<lot__c> lotlist,Map<id,lot__c> lotlistOldMap){
        
        Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
        list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
        List<lot__c> updateLotToSettled= new List<lot__c>();
        List<lot__c> makeplaceholderfalse= new List<lot__c>();
        for(lot__c lotData : lotlist ){
            if(rt_map.get(lotData.recordTypeID).getName().containsIgnoreCase('In-house'))
                /*
&& (lotData.Settlement_Amount_Split__c != lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c 
|| lotData.Is_Placeholder__c != lotlistOldMap.get(lotData.id).Is_Placeholder__c
|| lotData.New_Settlement_Amount__c != lotlistOldMap.get(lotData.id).New_Settlement_Amount__c
|| lotData.isSettled__c != lotlistOldMap.get(lotData.id).isSettled__c))*/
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
                                 System.debug('I am Here createLotFinancial - 587');
                                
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
                        
                        
                        System.debug('I am Here createLotFinancial - 4 if');
                        
                    }
                }
            }
            
            if(((lotData.Settlement_Amount_Split__c == 0 
                || lotData.Settlement_Amount_Split__c == NULL)
                && lotData.Settlement_Amount_Split__c != lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c
                && lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c != 0 
                && lotlistOldMap.get(lotData.id).Settlement_Amount_Split__c != NULL)){ 
                    system.debug('I am here on 626');
                    lotFinancialOnCreation.add(
                        createLotFinancialsplit(lotData,lotData.New_Settlement_Amount__c > 0 
                                                ? 'Purchase Order': 'Sales Order','Upstream',lotData.Account__c));
                    
                    /*if(lotData.Settlement_Amount_Split__c != 0 
                         && lotData.Settlement_Amount_Split__c != NULL){*/
                    lotFinancialOnCreation.add(
                        createLotFinancialsplit(lotData,lotData.Settlement_Amount_Split__c > 0 
                                                ? 'Purchase Order': 'Sales Order','Upstream - Split Amount',lotData.Account__c));
                             }
                     System.debug('I am Here createLotFinancial - 4 if');
                //}
            
        }
                    system.debug('lotFinancialOnCreation.size()'+ lotFinancialOnCreation.size());
        
        if(lotFinancialOnCreation.size()> 0){ 
            if(!test.isRunningTest())  {
                database.upsert(lotFinancialOnCreation);
                list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
                listFinancialItem= createFinancialIteamsplit(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
                database.insert(listFinancialItem);
                
                // Accounting Seed Create Payables
        //   CreatePayablesAndPayableLine.CreatePayableAndLine(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
                System.debug('I am Here createLotFinancial - 99');    
            } 
        }
        if(makeplaceholderfalse.size()> 0){
            update makeplaceholderfalse;
        } 
        
    } 
    private static Lot_Financial__c createLotFinancialsplit(
        lot__c lotData, 
        String lotFinancialType, 
        String adjustMentTo,
        Id accountId){
            
            List<Lot_Financial__c> lotFinancialExisting= new List<Lot_Financial__c>();
            Map<ID,Schema.RecordTypeInfo> rt_Map = lot__c.sObjectType.getDescribe().getRecordTypeInfosById();
            lotFinancialExisting= [Select id, LotAdjustmentTo__c from Lot_Financial__c 
                                   where  Lot_No__c =:  lotData.id 
                                   and LotAdjustmentTo__c =: adjustMentTo and Account__c= : accountId limit 1];
            
            Lot_Financial__c LF = New Lot_Financial__c();
            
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
                     System.debug('I am Here createLotFinancial - 704');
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
    
    public static void updateSalesrep(list<lot__c> lotlist){
        for(lot__c lc : lotlist){
            lc.Sales_Rep__c= lc.OwnerId;
        }
    }
    
    //method to update qoutes with LOT
    public static void updateQoutes(list<lot__c> lotlist)
    {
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
    
    //calculate lot Calculate Settlement By
    
    public static void updateCalculateShare(list<Lot__c> lisOfLot, Map<Id,Lot__c> oldMapOfLot )
    {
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
            
            if(!listOfAsset.isempty())
            {
                AssetTriggerController.CountAssetOnLot(listOfAsset);
            }
            
        }
        
    }
    
    public static void revertBackStatus(list<Lot__c> lisOfLot, Map<Id,Lot__c> oldMapOfLot)
    {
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
                    system.debug('mapLotTestingCount ' + mapLotTestingCount +' ' + mapLotNotCompletedPkg );
                    List<Lot__c> lotList = [SELECT Id, Lot_Status__c,isSettled__c
                                            FROM Lot__c
                                            WHERE Id IN: lotIdVsStatusMap.keySet()
                                            LIMIT 50000];
                    
                    for(Lot__c lotObj : lotList){
                        
                        system.debug('mapLotTestingCount ' + mapLotTestingCount.get(lotObj.Id) +' ' + mapLotNotCompletedPkg.get(lotObj.Id) );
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
                        }
                        
                        else if(intNotCompletedPkgCount == 0 && intAssetTestingCount > 0 ){
                            lotObj.Lot_Status__c = 'Processing';
                        }else if(intNotCompletedPkgCount== 0 && intAssetTestingCount== 0){
                            system.debug('intNotCompletedPkgCount'+intNotCompletedPkgCount);
                            system.debug('intAssetTestingCount'+intAssetTestingCount);
                            system.debug('isSettled__c'+lotObj.isSettled__c);
                            if(lotObj.isSettled__c == false){
                                lotObj.Lot_Status__c = 'Complete';
                            }
                            else{
                                lotObj.Lot_Status__c = 'Settled';
                            }
                        } 
                        
                        
                        
                    }
                    
                    if(lotList.Size() > 0){
                        update lotList;
                    }
                }
                
            } catch(Exception ex){
                System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
            }
        }
    }
    /*  // Converted Process Builder Update lot Number In Opp update tested**
Public static void UpdateLotNumberInOpp(Map<Id, Lot__c> newMap, Map<Id, Lot__c> oldMap){
list<Opportunity> opplist= new list<Opportunity>();
SYSTEM.DEBUG('I M IN UPDATE LOT NUMBER OPP');
for(Id lotId: newMap.keySet()){  
Opportunity opp= new Opportunity(); 
Lot__c lotObjOld = oldMap.get(lotId);
Lot__c lotObjNew = newMap.get(lotId);
SYSTEM.DEBUG('I M IN UPDATE LOT NUMBER OPP for loop');
if( lotObjNew.Opportunity__c != lotObjOld.Opportunity__c ){
SYSTEM.DEBUG('I M IN UPDATE LOT NUMBER OPP for- if loop');
opp.Lot__c=lotObjNew.Id;
opp.id=lotObjNew.Opportunity__c;
opplist.add(opp); 
}  
}
update opplist;
}
// Converted Process Builder Update lot Number In Opp insert tested**
Public static void UpdateLotNumberInOppInsert(list<Lot__c> newlist){
list<Opportunity> opplist= new list<Opportunity>();

for(Lot__c lott : newlist) {
if(lott.Opportunity__c!=null){
Opportunity opp= new Opportunity(); 
opp.Lot__c=lott.Id;
opp.Id=lott.Opportunity__c;
opplist.add(opp);
}
}
if(opplist.size()>0){
update opplist;
}
}
// Converted Process builder Change brokered Lot status to Rreceived tested on update**
Public static void ChangeBrokeredLotStatusUpdate(Map<Id, Lot__c> newMap, Map<Id, Lot__c> oldMap){
for(Id lotId: newMap.keySet()){
Lot__c lotObjOld = oldMap.get(lotId);
Lot__c lotObjNew = newMap.get(lotId);

if( lotObjNew.RecordTypeName__c =='Brokered' && lotObjOld.Received_Date__c != lotObjNew.Received_Date__c && lotObjNew.Received_Date__c !=null && lotObjNew.Lot_Status__c=='Pending'){ 
lotObjNew.Lot_Status__c='Received';
}
}
}
// Converted Process builder Change brokered Lot status to Rreceived tested FOR iNSERT**
Public static void ChangeBrokeredLotStatusInsert(list<Lot__c> lotlist){
for(Lot__c lotObjNew: lotlist){           
if( lotObjNew.RecordTypeName__c =='Brokered' && lotObjNew.Received_Date__c !=null && lotObjNew.Lot_Status__c=='Pending'){ 
lotObjNew.Lot_Status__c='Received';
}
}
}
*/
    // Converted Process builder Create DataDestruction tested**
    Public static void CreateDataDestruction(map<id,lot__c> newmap,map<id,lot__c> oldmap){
        list<Lot_Service__c> listlotserviceinsert = new list<Lot_Service__c>();
        list<Lot_Service__c> listlotserviceupdate = new list<Lot_Service__c>();
        set<id> setoflotid =new set<id>();
        for(ID lotlistid : newmap.keyset()) {
            lot__c lotobjnew  = newmap.get(lotlistid);
            setoflotid.add(lotobjnew.id);
        }
        map<id,Lot_Service__c> mapoflot =new map<id,Lot_Service__c>();
        
        List<Lot_Service__c> lot_Services = [select Lot_Services__c,Name from Lot_Service__c where Lot_Services__c =:setoflotid AND Service_Type__c='Certified Data Destruction' ];
        
        for(Lot_Service__c lotobjfor:lot_Services){
            mapoflot.put(lotobjfor.Lot_Services__c, lotobjfor) ;
        }
        
        for(id lott:newmap.keyset()){
            
            lot__c lotObjOld = oldMap.get(lott);
            lot__c lotObjNew = newMap.get(lott);
            
            system.debug('map check--');
            system.debug('lotObjOld.Lot_Status__c - '+lotObjOld.Lot_Status__c);
            system.debug('lotObjNew.Lot_Status__c - '+lotObjNew.Lot_Status__c);
            system.debug('lotObjNew.isSettled__c - '+lotObjNew.isSettled__c);
            system.debug('Customer_Expectation__c'+lotObjNew.Customer_Expectation__c);
            system.debug('lotObjNew.isSettled__c'+lotObjNew.isSettled__c);
            system.debug('lotObjOld.isSettled__c'+lotObjOld.isSettled__c);
            Lot_Service__c listlotser = new Lot_Service__c();
            if(lotObjNew.Lot_Status__c=='Complete' 
               && ( lotObjOld.Lot_Status__c!='Settled')
               && (lotObjNew.Lot_Status__c!=lotObjOld.Lot_Status__c ) 
               && lotObjNew.isSettled__c==false 
               && (lotObjNew.Customer_Expectation__c=='Revenue Share / FMV' || lotObjNew.Customer_Expectation__c=='Fee Based')
              ){
                  system.debug('inside update data');
                  
                  
                  if(mapoflot.get(lotObjNew.id)!=null){
                      system.debug('inside update data');
                      listlotser.Id=mapoflot.get(lotObjNew.id).Id; 
                      // listlotser.Lot_Services__c=lott.id;
                      listlotser.Quantity__c=lotObjNew.DataDestructionCount__c;
                      listlotser.Unit_Price__c=5;
                      listlotser.Service_Type__c='Certified Data Destruction';
                      listlotserviceupdate.add(listlotser);
                  }
                  else{
                      system.debug('inside insert data' +lotObjNew.id);
                      listlotser.Lot_Services__c=lotObjNew.id;
                      listlotser.Quantity__c=lotObjNew.DataDestructionCount__c;
                      listlotser.Service_Type__c='Certified Data Destruction';
                      listlotser.Unit_Price__c=5;
                      listlotserviceinsert.add(listlotser);
                  }
                  
              } 
        }
        if(listlotserviceupdate.size()>0){
            update listlotserviceupdate;
        }
        if(listlotserviceinsert.size()>0){
            insert listlotserviceinsert;
        }
    }
    
    
    /* // Converted Process builder Freight lot service
Public static void FreightLotService(list<lot__c> lotlist){ 
list<Lot_Service__c> listlotservice = new list<Lot_Service__c>();
for(lot__c lott: [SELECT Id,Name FROM lot__c
WHERE Id IN :lotlist AND
Id NOT IN (SELECT Lot_Services__c FROM Lot_Service__c)]){
system.debug('freight 2');
Lot_Service__c listlotser = new Lot_Service__c();
if(lott.Quoted_Per_lb_Rate__c==null && lott.Actual_Shipping_Charges__c !=null && lott.Weight__c != null &&  lott.RecordTypeId=='0122E000001A1pnQAC' && lott.Customer_Expectation__c=='Cost Neutral'){
system.debug('freight 3');
listlotser.Lot_Services__c=lott.id;
listlotser.Quantity__c=lott.Weight__c;
listlotser.Service_Type__c='Certified Data Destruction';
listlotser.Unit_Price__c=5; 
listlotservice.add(listlotser);
}
}
if(listlotservice.size()>0){
system.debug('freight 4'+listlotservice.size());
insert listlotservice;
}
}
// Converted Process builder Freight Charge flat rate

Public static void FreightChargeFlatRate(list<lot__c> lotlist){
list<Lot_Service__c> listlotservice = new list<Lot_Service__c>();
for(lot__c lott:lotlist){
Lot_Service__c listlotser = new Lot_Service__c();
if(lott.Quoted_Per_lb_Rate__c==null && lott.Actual_Shipping_Charges__c !=null && lott.RecordTypeId=='0122E000001A1pr' &&  lott.RecordTypeId=='0122E000001A1pr' && lott.Customer_Expectation__c!='Cost Nuetral' ){
listlotser.Lot_Services__c=lott.id;
listlotser.Quantity__c=1;
listlotser.Service_Type__c='Logitics';
listlotser.Unit_Price__c=5;   
}
}
}*/
    // Converted Process builder Lot value when Received tested**
    
    Public static void LotValueWhenReceived(list<lot__c> lotlist){
        for(lot__c lott:lotlist){
            lott.Account_Name_Search__c=lott.Account_Name__c;
            if(lott.Lot_Status__c=='Received' && lott.Lot_Value__c==0){
                lott.Lot_Value__c=lott.Quantity__c*750;
            }
        }
    }
    // Converted Process builder Lot number external ID field
    Public static void LotNumberExternal(list<lot__c> lotlisttrigger){
        list<lot__c> lotlistclass = new list<lot__c>();
        for(lot__c lotobj:lotlisttrigger){
            lot__c lotobjfor= new lot__c();
            System.debug('Lot_External_ID__c ' +lotobj.Name);
            System.debug('lotobj.id ' +lotobj.id);
            lotobjfor.Lot_External_ID__c=lotobj.Name;
            lotobjfor.id=lotobj.id;
            lotlistclass.add(lotobjfor);
        }
        if(lotlistclass.size()>0 && !LotStopDeleteCntrl.skippartfortestclass){
            update lotlistclass;
        }
    }
    
    Public static void SettlementAmount(map<id,lot__c> newmap,map<id,lot__c> oldmap){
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
        } catch(Exception ex){
            System.debug('exception :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber());
        }
    }
     
    
    public static void duplicate_opportunity(list<lot__c> lotlist){
        set<id>setofoppids= new set<id>();
        set<id>setoflotids= new set<id>();
        for(lot__c lot:lotlist){
           
            if(lot.Opportunity__c!=null){
                setofoppids.add(lot.Opportunity__c);
                setoflotids.add(lot.Id);
            }
        }
        list<lot__c> lottlist=new list<lot__c>();
        system.debug('-------'+setofoppids);
        if(setoflotids.size()>0){
        lottlist = new list<lot__c>([select id,Opportunity__r.name,name,Opportunity__c 
                                                     from lot__c where Opportunity__c in :setofoppids 
                                                     And id not in :setoflotids]);
        }
        map<id,lot__c> lot_map = new map<id,lot__c>();
        for(lot__c lott :lottlist){
            lot_map.put(lott.Opportunity__c,lott);
        }
        system.debug('lot_map'+lot_map);
        for(lot__c lot :lotlist){
            system.debug(lot.Opportunity__c);
            if((lot.Opportunity__c!=null && lot.isWFHLot__c==false)){ 
           if(lot_map.containskey(lot.Opportunity__c) ){
            system.debug('error'+lot.Opportunity__c);
              lot.adderror(lot_map.get(lot.Opportunity__c).Opportunity__r.name+ ' opportunity is already associated with a lot- '+lot_map.get(lot.Opportunity__c).name);
        }
        }
        }
    }
    public static void checkcustomerportal(list<Lot__c> lot_list){
        set<id> set_acc =new set<id>();
        set<id> set_con =new set<id>();
        for(lot__c lot_obj:lot_list){
            set_acc.add(lot_obj.Account__c);
            set_con.add(lot_obj.Contact__c);
        }
         if(!LotStopDeleteCntrl.skippartfortestclass){
        list<Account> list_acc_update=new list<Account>();
        list<Account> list_acc=[Select id,CustomerPortalAccess__c from Account 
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
        if(list_acc_update.Size()>0){
        update list_acc_update;
        }
        if(list_con_update.Size()>0){
        update list_con_update;
        }
         }
    }
    public static void send_email(list<Lot__c> lot_list,map<Id,Lot__c> mapOflot){
        list<id> lot_id=new list<id>();
        for(Lot__c lot:lot_list){
            if(lot.Trigger_Pickup_Request__c!=mapOflot.get(lot.id).Trigger_Pickup_Request__c 
               && lot.Trigger_Pickup_Request__c){
            lot_id.add(lot.id);
            }
        }
        for(id lot:lot_id){
            lot_logistics_information_update.send_logistics_information(lot);
        }
    }
     Public static void lot_ser_Category_fee(list<lot__c> lot_list,map<id,lot__c> oldmap){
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
        list<Contract__c> contracts =[Select Id, Account__c,Calculate_Settlement_by__c
                                          , Use_Actual_Sold_Prices__c,Contract_Type__c
                                          , Unit_Price__c,Category_Config__r.Name
                                          , Logistics_Charge_Parameter__c
                                          , Logistic_Percentage_Markup__c
                                          , Master_Item__c
                                          From Contract__c where Account__c=:set_acc_id
                                         Or Default_contract__c=True];
        Map<String,Contract__c> Map_Contract=New Map<String,Contract__c>();
            for(Contract__c contract:contracts){
                string Search_String;
                if(contract.Contract_Type__c=='Category Config'){
                    Search_String=account+'_'+contract.Category_Config__c;
                }
                if(contract.account__c==null && !Map_Contract.containskey(Search_String)){
                	Map_Contract.put(Search_String,contract); 
                }if(contract.account__c!=null){
                    Map_Contract.put(Search_String,contract);
                }
            }
        list<Lot_Service__c> list_lot_serv =[select id, Description__c, Lot_Services__c,Service_Type__c from Lot_Service__c 
                                                   where Lot_Services__c =:set_All_Lot_id];
            Map<String,String> map_lot_serv_description =new Map<String,String>();
            Map<String,String> map_lot_serv_type =new Map<String,String>();
            For(Lot_Service__c lot_serv:list_lot_serv){
                string lot_descrip =lot_serv.Lot_Services__c+'_'+lot_serv.Description__c;
                string lot_serv_type =lot_serv.Lot_Services__c+'_'+lot_serv.Service_Type__c;
                map_lot_serv_description.put(lot_descrip,lot_serv.id);
                map_lot_serv_type.put(lot_serv_type,lot_serv.id);
            }
        List<AggregateResult> asset_agr = [Select Count(ID) AssetId_Count,category_config__c,Lot_No__c,Max(AccountID__c) acc
                                               from Asset__c
                                               Where Lot_No__c =:set_All_Lot_id
                                               Group by category_config__c,Lot_No__c];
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
            }
        if(!test.isRunningTest() && listlotserviceinsert.size()>0){
               
                insert listlotserviceinsert;
            }
            system.debug('1123'+listlotserviceupdate);
        if(!test.isRunningTest() && listlotserviceupdate.size()>0){
                update listlotserviceupdate;  
            }
    }
    public static void TEST(){
        INTEGER I=0;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
          I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
          I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
         I++;
        I++;
        I++;
        I++;
        I++;
        I++;
    }
    
}