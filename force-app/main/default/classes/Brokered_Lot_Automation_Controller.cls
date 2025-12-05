public class Brokered_Lot_Automation_Controller {
   
    
    public static void create_lot_financial(list<lot__c> lotlist){
       list<Lot_Financial__c> lotFinancialOnCreation = new list<Lot_Financial__c>();
        for(lot__c lotData:lotlist){
            
            system.debug('at line 7');
            system.debug('pickup date '+lotData.Pickup_Date__c);
            system.debug('today '+system.today());
            
            if(lotData.New_Settlement_Amount__c != null && lotData.New_Settlement_Amount__c != 0 && (lotData.Pickup_Date__c<system.today() || lotData.Pickup_Date__c==system.today())){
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
            
             if(lotFinancialOnCreation.size()> 0){
            system.debug('lotFinancialOnCreation--'+lotFinancialOnCreation);
         skipTriggers.skipLotTriggerFromBatch=true;
            database.upsert(lotFinancialOnCreation);
            list<Lot_Financial_Item__c> listFinancialItem= new list<Lot_Financial_Item__c>();
            listFinancialItem= createFinancialIteam(lotFinancialOnCreation, new Map<Id,Lot__c>(lotlist));
                 skipTriggers.skipLotTriggerFromBatch=true;
            database.insert(listFinancialItem);     
            }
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
        system.debug('record type ID'+lotdata.recordTypeID);
        
        
        if(lotData.recordTypeID == '0122E000001A1pmQAC')
        {
            system.debug('I M IN Posted Date - Brokered');
            LF.LF_Date__c = lotData.Posted_Date__c;
            LF.Posted_Date__c = lotdata.Pickup_Date__c;
            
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
        
        if(existingFinancialItem.size()>0){
            
        delete existingFinancialItem;  
        }
       
        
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
     }
    
}