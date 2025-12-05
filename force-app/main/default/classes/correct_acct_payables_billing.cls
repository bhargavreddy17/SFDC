public class correct_acct_payables_billing {
    public static void correct_payable_billing(){
        
    }
    
 /*   public static void correct_payable_billing(){
      
        Date myDate = date.newinstance(2021, 01, 15);
		Date myDate2 = date.newinstance(2021, 05, 30);
        list<Lot_Financial__c> lf_list = [select Id,Name,Lot_No__c,Type__c,Account__c,Posted_Date__c,
                                          LotAdjustmentTo__c
                                          from Lot_Financial__c 
                                          where CreatedDate >=: myDate 
                                          and CreatedDate <=:  myDate2 ];
        set<id> lot_ids = new set<id>();
        for(Lot_Financial__c lf_obj:lf_list){
            lot_ids.add(lf_obj.Lot_No__c);
        }
        map<Id,Lot__c> lot_map =New map<Id,Lot__c>([select id,Shipping_Vendor__c,Shipping_Vendor_InvoiceNo__c,Secondary_Shipping_Vendor__c
                                                    , Secondary_Shipping_Vendor_InvoiceNo__c,Name, RecordTypeName__c,
                                                    Secondary_Shipping_Vendor_Service__c 
                                                    from Lot__c Where id IN:lot_ids ]);
        system.debug('lot_map'+lot_map);
        system.debug('lf_list'+lf_list);
         system.debug('lot_map'+lot_map.size());
        system.debug('lf_list'+lf_list.size());
        if(!test.isrunningtest()){
        CreatePayablesAndPayableLine.CreatePayableAndLine(lf_list,lot_map);
        }
    }
*/
}