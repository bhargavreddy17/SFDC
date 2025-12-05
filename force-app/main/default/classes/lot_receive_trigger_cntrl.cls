public class lot_receive_trigger_cntrl {
    public static void afterInsert(list<Lot_Receive_Batch__c> new_list_lot_rec, list<Lot_Receive_Batch__c> old_list_lot_rec
                                   , map<id,Lot_Receive_Batch__c> new_map_lot_rec, map<id,Lot_Receive_Batch__c> old_map_lot_rec){
    	update_lot(new_list_lot_rec); 
                                    //   create_lot_package(new_list_lot_rec);                              
    }
    
    /*
    public static void create_lot_package(List<Lot_Receive_Batch__c> new_list_lot_rec)
    {
    	list<Lot_Package__c> lot_package_list = new list<Lot_Package__c>();
        for(Lot_Receive_Batch__c current_lrb:new_list_lot_rec){
            for(integer i=1;i<=current_lrb.Package_Quantity__c;i++){
                Lot_Package__c lp_obj =new Lot_Package__c();
                lp_obj.Lot__c =current_lrb.Lot__c;
                lp_obj.Lot_Receive_Batch__c =current_lrb.id;
                lot_package_list.add(lp_obj);
            }
        }
        if(!lot_package_list.isempty()){
            insert lot_package_list;
        }
    }
*/
    public static void update_lot(List<Lot_Receive_Batch__c> new_list_lot_rec)
    {
        list<Lot__c> lot_list =new list<Lot__c>();
        set<id>set_lot_id =new set<id>();
        for(Lot_Receive_Batch__c current_lrb:new_list_lot_rec){
            set_lot_id.add(current_lrb.Lot__c);
        }
        list<aggregateresult> lot_rec =[select sum(Weight__c) sumofweight,
                                        lot__c,
                                        count(id) num_of_batches,
                                        max(Package_Type__c) lot_package,
                                        max(Package_Quantity__c) package_quantity
                                        from Lot_Receive_Batch__c where lot__c =:set_lot_id
                                        group by lot__c];
        for(aggregateresult current_agr:lot_rec){
            lot__c lot_obj =new lot__c();
            lot_obj.Weight__c =(decimal)current_agr.get('sumofweight');
            if((integer)current_agr.get('num_of_batches')==1){
                lot_obj.Lot_Status__c='Received';
                lot_obj.Package_Type__c=(string)current_agr.get('lot_package');
                lot_obj.Quantity__c=(decimal)current_agr.get('package_quantity');
				lot_obj.Received_Date__c=date.today();                
            }
            lot_obj.Id =(id)current_agr.get('lot__c');
			lot_list.add(lot_obj);            
        }
        update lot_list;
    }
}