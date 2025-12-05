/**  ParentTrigger : PreventSOItemdelete    Created Date   : 10/01/2020
Created By :   EMp 1100                Created for : Trigger PreventSOItemdelete              Sobject : Sales_Order_Item__c
testclass Name :PreventSOItemdeleteCntrl_Test
* */
public class PreventSOItemdeleteCntrl {
    // For Before delete Trigger Only  
    public static void BeforedeteleSOitem(List<Sales_Order_Item__c> ListSOItem){
        try{
            Set<ID> AssetIDset = New Set<ID>();
            list<Asset__c> AssetID = new list<Asset__c>();
            list<Asset__c> UpdatedAssetID = new list<Asset__c>();
            for(Sales_Order_Item__c SO :ListSOItem){
                if( SO.id != Null && SO.SO_Package__c  !=null ){
                    So.addError('Cannot be deleted, as it is already in package.');
                }
                else{
                    AssetIDset.add(So.Item__c);
                }
            }
            if(AssetIDset.size()> 0){
                
                AssetID =[SELECT Id , Name, Asset_Stage__c, 
                          Sales_Order_Number__c, Allocated__c
                          FROM Asset__c 
                          WHERE Id IN :AssetIDset];
                
                for(Asset__c Ass : AssetID){
                    Ass.Sales_Order_Number__c =null;
                    Ass.Allocated__c= false;
                    Ass.Asset_Stage__c= 'Resale';
                    UpdatedAssetID.Add(Ass);
                }
                update UpdatedAssetID;
            }
            
        } catch(Exception ex){
            System.debug('exception ' + ex.getMessage());
        }
    }
    
    // TO Rollup REvenuce from salesorder ITEM Amount field
    Public static void RoolupAmountfromSOItem(list<Sales_Order_Item__c> soilist){
        list<ID> lottlist = new list<ID>();
        for(Sales_Order_Item__c soi :soilist){
            lottlist.add(soi.Lot_Number__c);
        }
        
        AggregateResult[] groupedResults = [select  sum(Total_Amount__c) Amounttotal  from Sales_Order_Item__c  where 
                                            Lot_Number__c  IN :lottlist group by Lot_Number__c ];
        
        double sum = (double)groupedResults[0].get('Amounttotal');
        list<Lot__c> ltlist= [Select ID , Revenue__c  from Lot__c
                              where Id In:lottlist ];
        list<Lot__c> updatelist = New list<Lot__c>();
        for(Lot__c Lot :ltlist ){
            Lot.Revenue__c  = sum;
            updatelist.add(Lot);
        }
        update updatelist;               
    }
    
    // Below method run in After undelete and after insert 
    Public static void CalculateRevenue(list<Sales_Order_Item__c> Soilist){
        set<ID> LOTIDSET = New set<ID>();
        for(Sales_Order_Item__c SOI :Soilist ){
            if(SOI.Lot_Number__c != null){
               LOTIDSET.add(SOI.Lot_Number__c) ;
            }
        }
        
        if(!LOTIDSET.isEmpty()){
          AggregateResult[] groupedResults = [select  sum(Total_Amount__c) Amounttotal  from Sales_Order_Item__c  where 
                                            Lot_Number__c  IN :LOTIDSET group by Lot_Number__c ];
              
         double sum = (double)groupedResults[0].get('Amounttotal');
         list<Lot__c> ltlist= [Select ID , Revenue__c  from Lot__c
                              where Id In:LOTIDSET ];
        list<Lot__c> updatelist = New list<Lot__c>();
        for(Lot__c Lot :ltlist ){
            Lot.Revenue__c  = sum;
            updatelist.add(Lot);
        }
            try{
            update updatelist;
            }
                catch(DmlException de){
                    System.debug(de);

         }

        }
    }
    
    // After Update to calculate lot revenue
    Public static void CalcRevOldNewvCompare(list<Sales_Order_Item__c>SolistNew ,Map<Id,Sales_Order_Item__c> oldMapObject ){
    set<ID>lotId = New set<ID>();
        for(Sales_Order_Item__c Soi :SolistNew){
            Sales_Order_Item__c oldSOI = oldMapObject.get(Soi.Id); 
            if(soi.Lot_Number__c !=null && soi.Total_Amount__c != oldSOI.Total_Amount__c ){
                
            }
        }
        
    }
}