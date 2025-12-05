public class FinanceBtnforBrokeredCntrl {
    @AuraEnabled
    public static boolean CheckLotStatus(ID recordId){
        list<Lot__c> lotlist = new list<Lot__c>();
        Boolean Checksts;
        try{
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
        catch(DmlException e) {
            //get DML exception message
            throw new AuraHandledException(e.getMessage());
        }
        
    } 
    
    @AuraEnabled
    public static boolean CheckLotPOsted(ID recordId){
        list<Lot_Financial__c> LOTFFLIST = new list<Lot_Financial__c>();
        Boolean Checksts = true;
        try{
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
        catch(Exception e){
            //get exception message
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
        
    }
    
    
    
    @AuraEnabled
    public static void CreateLotFinancerecords(ID recordId){
        string pickval;
        decimal actualpricetodownstrewm;
        date lotpickdate;
        list<Lot_Financial__c> LFlist = new list<Lot_Financial__c>();
        list<lot__c> lotlist = new list<Lot__c>();
        list<Lot_Financial_Item__c> Lfilist = New list<Lot_Financial_Item__c>();
        list<Lot_Financial__c> LFFlist = new list<Lot_Financial__c>();  
        LFFlist =[Select Id , name from Lot_Financial__c where Lot_No__c =:recordId ];
        list<Lot_Financial__c> LFchecklist = new list<Lot_Financial__c>();
        LFchecklist =[select id , Lot_No__c from Lot_Financial__c where Lot_No__r.id =:recordId limit 1];
        list<Lot_Financial__c> lotFInacial = new list<Lot_Financial__c>();
        list<Lot_Financial_Item__c> LFFlistfordelete = new list<Lot_Financial_Item__c>();
        
        lotlist =[Select Id ,settlement_amount__c,recordtypeId, recordtype.Name,
                  Actual_Price_to_Downstream__c ,Ship_To__c ,PO_No__c,
                  New_Settlement_Amount__c, Pickup_Date__c ,Package_Type__c ,
                  Priority__c, Quantity__c from Lot__C
                  where Id =:recordId];
        
        
        for( lot__c Lt :lotlist){
            
            List<recordtype> rpp = [select Id , Name from recordtype where 
                                    id =:Lt.RecordTypeId];
            pickval =  'Sales Order'; // 'Purchase Order';  
            actualpricetodownstrewm = lt.Actual_Price_to_Downstream__c ;
            lotpickdate = Lt.Pickup_Date__c;
            
            if(LFchecklist.size()> 0){
                
                LFFlistfordelete =[select id ,Lot_Financial__c from Lot_Financial_Item__c where
                                   Lot_Financial__r.Id  IN:LFchecklist];
                Delete LFFlistfordelete;
                for(Lot_Financial__c ld :LFchecklist ){
                    Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
                    lfi.Lot_Financial__c =ld.Id;
                    lfi.Lot_Services__c='Mixed Lot';
                    lfi.Quantity__c =1; 
                    lfi.Unit_Price__c = actualpricetodownstrewm; 
                    ld.Type__c =pickval;
                    ld.Account__c = Lt.Ship_To__c;
                    ld.PO_No__c = Lt.PO_No__c;
                    if(! rpp.isEmpty()){
                        ld.Type_of_Lot__c  = rpp[0].Name;
                    }
                    
                    
                    Lfilist.add(lfi);
                    lotFInacial.add(ld);
                    
                    insert Lfilist;
                    update lotFInacial;
                }
                
            }
            
            else{
                String rppName = '';
                
                if(! rpp.isEmpty()){
                    rppName = rpp[0].Name;
                }
                insertLfList(Lfilist, actualpricetodownstrewm, recordId, lotpickdate, pickval, lt, rppName, LFlist);
            }
            
        }
    }
    
    public static void insertLfList(List<Lot_Financial_Item__c> Lfilist, Decimal actualpricetodownstrewm,
                                    String recordId, Date lotpickdate, String pickval, lot__c lt, 
                                    String rpName, list<Lot_Financial__c> LFlist)
    { 
        try{
            Lot_Financial__c LF = New Lot_Financial__c();
            LF.Lot_No__c= recordId;
            LF.LF_Date__c = lotpickdate;
            LF.Type__c = pickval;
            LF.Account__c = Lt.Ship_To__c;
            LF.PO_No__c = Lt.PO_No__c;
            LF.Type_of_Lot__c  = rpName;
            LFlist.add(LF);
            insert LFlist;
            Lot_Financial_Item__c lfi = new Lot_Financial_Item__c();
            lfi.Lot_Financial__c =LF.Id;
            lfi.Lot_Services__c='Mixed Lot';
            lfi.Quantity__c = 1;   
            lfi.Unit_Price__c =actualpricetodownstrewm;
            Lfilist.add(lfi);
            insert Lfilist;
        } Catch(Exception ex){
            
        }
        
    }
}