public class CreateLotFinancecntrl {
    @AuraEnabled
    public static boolean CheckLotStatus(ID recordId){
        list<Lot__c> lotlist = new list<Lot__c>();
        Boolean Checksts;
        lotlist =[select id , name , Lot_Status__c , New_Settlement_Amount__c from Lot__c where id =:recordId limit 1];
        for(Lot__c lt :lotlist ){
            if(lt.Lot_Status__c =='Settled' || lt.New_Settlement_Amount__c ==0){
                Checksts = false;
            }
            else{
                Checksts = true;   
            }
        }
        return Checksts;
    }
    
    @AuraEnabled
    public static boolean CheckLotPOsted(ID recordId){
        list<Lot_Financial__c> LOTFFLIST = new list<Lot_Financial__c>();
        Boolean Checksts = true;
        LOTFFLIST =[select id , Name ,Lot_No__c ,  Is_Posted__c
                    from Lot_Financial__c where Lot_No__r.ID =:recordId
                    limit 1];
        for(Lot_Financial__c lf :LOTFFLIST){
            if(lf.Is_Posted__c==True){
                Checksts = false; 
            }
            else{
                Checksts = true;  
            }
        }
        return Checksts;
    }
    
    
    @AuraEnabled
    public static void CreateLotFinancerecords(ID recordId){
        String LFType, LFDownStreamType, recordType;
        Decimal unitPrice,ActualShippingCharges,ActualPriceDownstream;
        Date LFDate;
        Boolean isLFExists;
        
        
        lot__c Lt = new Lot__c();
        list<Lot_Financial__c> LFlist = new list<Lot_Financial__c>();
        list<Lot_Financial_Item__c> Lfilist = New list<Lot_Financial_Item__c>();
        
        //list<Lot_Financial__c> LFFlist = new list<Lot_Financial__c>();
        //LFFlist =[Select Id , Name from Lot_Financial__c where Lot_No__c =:recordId ];
        
        list<Lot_Financial__c> LFcheck4Upstream = new list<Lot_Financial__c>();
        
        
        LFcheck4Upstream =[SELECT Id 
                           , Lot_No__c 
                           FROM Lot_Financial__c 
                           WHERE Lot_No__r.id =:recordId
                           AND LotAdjustmentTo__c = 'Upstream'
                           LIMIT 1];
        
        system.debug('LFcheck4Upstream'+LFcheck4Upstream);
        
        list<Lot_Financial__c> LFcheck4ShippingVendor = new list<Lot_Financial__c>();
        LFcheck4ShippingVendor = [SELECT id 
                                  , Lot_No__c 
                                  FROM Lot_Financial__c 
                                  WHERE Lot_No__r.id =:recordId
                                  AND LotAdjustmentTo__c = 'Shipping Vendor'
                                  limit 1];
        
        system.debug('LFcheck4ShippingVendor'+LFcheck4ShippingVendor);
        
        list<Lot_Financial__c> LFcheck4DownStream = new list<Lot_Financial__c>();
        
        LFcheck4DownStream =[SELECT id 
                             , Lot_No__c 
                             FROM Lot_Financial__c 
                             WHERE Lot_No__r.id =:recordId
                             AND LotAdjustmentTo__c = 'Downstream'
                             limit 1];
        
        system.debug('LFcheck4DownStream'+LFcheck4ShippingVendor);
        
        list<Lot_Financial__c> lotFinacial = new list<Lot_Financial__c>();
        list<Lot_Financial_Item__c> LFFlistfordelete = new list<Lot_Financial_Item__c>();
        
        Lt =[SELECT Id 
             , settlement_amount__c
             , New_Settlement_Amount__c
             , Pickup_Date__c 
             , Package_Type__c
             , Account__c 
             , PO_No__c
             , RecordTypeId
             , Priority__c
             , Quantity__c
             , RecordType.Name
             , Actual_Shipping_Charges__c
             , Actual_Price_to_Downstream__c
             , Shipping_Vendor__c
             , Ship_To__c
             FROM Lot__C
             WHERE Id =:recordId LIMIT 1];
        
        LFType = (Lt.New_Settlement_Amount__c > 0 ? 'Purchase Order': 'Sales Order');
        unitPrice = (Lt.New_Settlement_Amount__c > 0 ? lt.New_Settlement_Amount__c : (lt.New_Settlement_Amount__c)*-1);
        LFDate = Lt.Pickup_Date__c;
        ActualShippingCharges = Lt.Actual_Shipping_Charges__c;
        ActualPriceDownstream = Lt.Actual_Price_to_Downstream__c;// (Lt.Actual_Price_to_Downstream__c > 0 ? Lt.Actual_Price_to_Downstream__c : (Lt.Actual_Price_to_Downstream__c)*-1);
        system.debug('5');
        LFDownStreamType = (ActualPriceDownstream > 0 ? 'Sales Order': 'Purchase Order');
        system.debug('6');
        recordType = Lt.RecordType.Name;
        system.debug('7');
        
        
        system.debug('LFType'+LFType);
        system.debug('unitPrice'+unitPrice);
        
        //=============START - Settlement to Upstream (Lot In-House & Lot Brokered)
        if(LFcheck4Upstream.size() > 0){
            Lot_Financial__c LF = New Lot_Financial__c();
            //LF.Lot_No__c= recordId;
            LF.LF_Date__c = LFDate;
            LF.Type__c = LFType;
            //LF.Account__c = Lt.Account__c;
            LF.PO_No__c = Lt.PO_No__c;
            //LF.Type_of_Lot__c  = Lt.RecordType.Name;
            LF.LotAdjustmentTo__c = 'Upstream';
            LF.Id = LFcheck4Upstream[0].Id;
            UPDATE LF;
            
            /*LFlist.add(LF);
UPDATE LFlist;
*/
            
            list<Lot_Financial_Item__c> LFItemDownStream = new list<Lot_Financial_Item__c>();
            
            LFItemDownStream =[SELECT Id 
                               , Name 
                               FROM Lot_Financial_Item__c 
                               WHERE  Lot_Financial__c =: LFcheck4Upstream[0].Id
                               limit 1];
            
            Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
            lfi.Lot_Financial__c = LF.Id ;
            lfi.Lot_Services__c='Lot Commercial - Upstream';
            lfi.Quantity__c = 1; 
            lfi.Unit_Price__c =unitPrice;
            
            if(LFItemDownStream.Size() > 0){
                lfi.id = LFItemDownStream[0].Id;
                UPDATE lfi;
            } else{
                INSERT lfi;
                    }
            
        } else {
            Lot_Financial__c LF = New Lot_Financial__c();
            LF.Lot_No__c= recordId;
            LF.LF_Date__c = LFDate;
            LF.Type__c = LFType;
            LF.Account__c = Lt.Account__c;
            LF.PO_No__c = Lt.PO_No__c;
            LF.Type_of_Lot__c  = Lt.RecordType.Name;
            LF.LotAdjustmentTo__c = 'Upstream';
            LFlist.add(LF);
            INSERT LFlist;
            
            Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
            
            lfi.Lot_Financial__c = LF.Id ;
            lfi.Lot_Services__c='Lot Commercial - Upstream';
            lfi.Quantity__c = 1; 
            lfi.Unit_Price__c =unitprice; 
            Lfilist.add(lfi);
            
            INSERT Lfilist;
        }
        //=============END - Settlement to Upstream
        
        //=============START - Settlement to Shipping Vendor (Lot In-House & Lot Brokered)
        if(ActualShippingCharges > 0){
            if(LFcheck4ShippingVendor.size() > 0){
                Lot_Financial__c LF = New Lot_Financial__c();
                LF.Lot_No__c= recordId;
                LF.LF_Date__c = LFDate;
                LF.Type__c = 'Purchase Order';
                LF.Account__c = Lt.Shipping_Vendor__c;
                LF.PO_No__c = Lt.PO_No__c;
                LF.Type_of_Lot__c  = Lt.RecordType.Name;
                LF.LotAdjustmentTo__c = 'Shipping Vendor';
                LF.Id = LFcheck4ShippingVendor[0].Id;
                Update LF;
                //LFlist.add(LF);
                
                //UPDATE LFlist;
                list<Lot_Financial_Item__c> LFItemShipping = new list<Lot_Financial_Item__c>();
                
                LFItemShipping =[SELECT Id 
                                 , Name 
                                 FROM Lot_Financial_Item__c 
                                 WHERE  Lot_Financial__c =: LFcheck4ShippingVendor[0].Id
                                 limit 1];
                
                Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
                lfi.Lot_Financial__c = LF.Id ;
                lfi.Lot_Services__c='Lot Commercial - Shipping Vendor';
                lfi.Quantity__c = 1; 
                lfi.Unit_Price__c =ActualShippingCharges;
                if(LFItemShipping.Size() > 0){
                    lfi.id = LFItemShipping[0].Id;
                    //Lfilist.add(lfi);
                    UPDATE lfi;
                }
                else {
                    INSERT lfi;
                    
                }
                
            } else {
                Lot_Financial__c LF = New Lot_Financial__c();
                LF.Lot_No__c= recordId;
                LF.LF_Date__c = LFDate;
                LF.Type__c = 'Purchase Order';
                LF.Account__c = Lt.Shipping_Vendor__c;
                LF.PO_No__c = Lt.PO_No__c;
                LF.Type_of_Lot__c  = Lt.RecordType.Name;
                LF.LotAdjustmentTo__c = 'Shipping Vendor';
                Insert LF;
                
                //LFlist.add(LF);
                //INSERT LFlist;
                
                Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
                
                lfi.Lot_Financial__c = LF.Id ;
                lfi.Lot_Services__c='Lot Commercial - Shipping Vendor';
                lfi.Quantity__c = 1; 
                lfi.Unit_Price__c =ActualShippingCharges; 
                INSERT lfi;
                //Lfilist.add(lfi);
                
                //INSERT Lfilist;
            }
            
        }
        
        //=============END - Settlement to Shipping Vendor (Lot In-House & Lot Brokered)
        
        //=============START - Settlement to Downstream (Only Lot Brokered)
        If(ActualPriceDownstream > 0 && recordType == 'Brokered'){
            if(LFcheck4DownStream.size() > 0 ){
                Lot_Financial__c LF = New Lot_Financial__c();
                LF.Lot_No__c= recordId;
                LF.LF_Date__c = LFDate;
                LF.Type__c = LFDownStreamType;
                LF.Account__c = Lt.Ship_To__c;
                LF.PO_No__c = Lt.PO_No__c;
                LF.Type_of_Lot__c  = Lt.RecordType.Name;
                LF.LotAdjustmentTo__c = 'Downstream';
                LF.Id = LFcheck4DownStream[0].Id;
                UPDATE LF;
                
                /*LFlist.add(LF);
UPDATE LFlist;*/
                list<Lot_Financial_Item__c> LFItemDownStream = new list<Lot_Financial_Item__c>();
                
                LFItemDownStream =[SELECT Id 
                                   , Name 
                                   FROM Lot_Financial_Item__c 
                                   WHERE  Lot_Financial__c =: LFcheck4DownStream[0].Id
                                   limit 1];
                
                
                Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
                lfi.Lot_Financial__c = LF.Id ;
                lfi.Lot_Services__c='Lot Commercial - Downstream';
                lfi.Quantity__c = 1; 
                lfi.Unit_Price__c =ActualPriceDownstream;
                if(LFItemDownStream.Size() > 0){
                    lfi.Id = LFItemDownStream[0].Id;
                    UPDATE lfi;
                } else
                {
                    INSERT lfi;
                }
                
                /*Lfilist.add(lfi);
UPDATE Lfilist;*/
                
            } else {
                Lot_Financial__c LF = New Lot_Financial__c();
                LF.Lot_No__c= recordId;
                LF.LF_Date__c = LFDate;
                LF.Type__c = LFDownStreamType;
                LF.Account__c = Lt.Ship_To__c;
                LF.PO_No__c = Lt.PO_No__c;
                LF.Type_of_Lot__c  = Lt.RecordType.Name;
                LF.LotAdjustmentTo__c = 'Downstream';
                INSERT LF;
                
                /*LFlist.add(LF);
INSERT LFlist;*/
                
                Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
                
                lfi.Lot_Financial__c = LF.Id ;
                lfi.Lot_Services__c = 'Lot Commercial - Downstream';
                lfi.Quantity__c = 1; 
                lfi.Unit_Price__c = ActualPriceDownstream; 
                INSERT lfi;
                
                //Lfilist.add(lfi);
                //INSERT Lfilist;
            }
        }
        //=============END - Settlement to Upstream
        
    }
    
}