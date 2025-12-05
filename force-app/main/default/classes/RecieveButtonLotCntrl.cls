/**Class controlled By : lightning comopenent     Name : RecieveButtonLot
Created By : Emp 1100           Creatd Date :  
Test class: RecieveButtonLotCntrl
* */

public with sharing class RecieveButtonLotCntrl {
    
    @AuraEnabled
    public static boolean  GetRecord(Id RecordId ){
        boolean LotStatusisAudit ;
        list<Lot__c> lotlist = new list<Lot__c>();
        lotlist =[select id ,Lot_Status__c, name from Lot__c where id =:RecordId ];
        for(Lot__c lc :lotlist){
            if(lc.Lot_Status__c =='Pending' || lc.Lot_Status__c =='Requested'){
                system.debug('if');
                LotStatusisAudit= True ;
            }
            else{
                LotStatusisAudit= False;
            }
        }
        return LotStatusisAudit;
    }
    @AuraEnabled
    public static void  updatestatus(string RecordId ){
        system.debug('Enter'+RecordId);
        try{
            
        list<Lot__c> lotlist = new list<Lot__c>();
        lotlist =[select id ,Lot_Status__c from Lot__c where id =:RecordId ];
        for(Lot__c lc :lotlist){
            lc.Lot_Status__c ='Received';
        }  
        update lotlist;
        
    }
    
    catch(DmlException e) {
            //get DML exception message
            throw new AuraHandledException(e.getMessage());
        }catch(Exception e){
            //get exception message
            throw new AuraHandledException(e.getMessage());
        }
        finally {
        }
    } 
    @AuraEnabled
    public static Lot__c  GetLotRecord(Id RecordId ){
        boolean LotStatusisAudit ;
        
       	Lot__c lotlist =[select id ,Lot_Status__c, name, Contact__c, Alternate_Contact__c, Account__c 
                         from Lot__c where id =:RecordId limit 1 ];
        
        return lotlist;
    }
    
    
}