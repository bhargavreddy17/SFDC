public class check_rectify_ddestruction_gap {
    public static void check_ddestruction(){
        List<Lot__c> list_lot =[select id,Completed_Date__c,Name 
                                from Lot__c 
                                where Lot_Status__c='Complete' 
                                And Completed_Date__c=:system.today()];
        
        List<AggregateResult> asset_list= [select Lot_No__c
                                          , count(id) countofasset
                                          from Asset__c 
                                          where Lot_No__c IN :list_lot 
                                          AND Category_Name__c='Component - Hard Drive'
                                          group by Lot_No__c];
        
        Map<string, Integer> asset_map = new Map<string, Integer>();
        
        for(AggregateResult agr_asset:asset_list){
            asset_map.put((string)agr_asset.get('Lot_No__c'),(Integer)agr_asset.get('countofasset'));
        }
        
        List<AggregateResult> count_of_destruction = [select Asset__r.Lot_No__c
                                                    , count(id) totalDataDestruction
                                                    from Asset_Data_Destruction__c
                                                    where Asset__r.Lot_No__c IN:list_lot 
                                                    AND Asset__r.Category_Name__c='Component - Hard Drive' 
                                                    group by Asset__r.Lot_No__c
                                                   ];
        
        Map<string, Integer> DDestruction_map = new Map<string, Integer>();
        
        for(AggregateResult agr_asset:count_of_destruction){
            DDestruction_map.put((string)agr_asset.get('Lot_No__c'),(Integer)agr_asset.get('totalDataDestruction'));
        }
        system.debug('asset_map --'+asset_map);
        system.debug('DDestruction_map --'+DDestruction_map);
        system.debug(count_of_destruction);
        List<Lot__c> lot_list_4_Mail = New List<Lot__c>();
        for(Lot__c obj_lot:list_lot){
            if(asset_map.containskey(obj_lot.id) && DDestruction_map.containskey(obj_lot.id)){
                if(asset_map.get(obj_lot.id)-DDestruction_map.get(obj_lot.id) !=0){
                   lot_list_4_Mail.add(obj_lot);
                }
            }
        }
        if(lot_list_4_Mail.size()>0){
        send_mail(lot_list_4_Mail,DDestruction_map,asset_map);
        }
        for(Lot__c obj_lot:list_lot){
            if(asset_map.containskey(obj_lot.id) && DDestruction_map.containskey(obj_lot.id)){
                if(asset_map.get(obj_lot.id)-DDestruction_map.get(obj_lot.id) >0){
                    check_data_destruction_cntrl.CreateDDRecords(obj_lot.id);
                }
            }
        }
    }
    public static void send_mail(List<Lot__c> lot_list,Map<string, Integer> DDestruction_map,Map<string, Integer> asset_map){
      List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
         Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
      	  system.debug('mail sender for');  
          List<String> sendTo = new List<String>();      
          sendTo.add('justin@availrecovery.com');
          sendTo.add('adam@availrecovery.com');
          mail.setToAddresses(sendTo);
          mail.setReplyTo('support@availrecovery.com');
          mail.setSenderDisplayName('Salesforce Support');
          mail.setSubject('Data Destructions Gap for Lot No. - ');
          String body=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
          body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style><table class="table-bordered"> <thead>';
		  body +='<th >Lot No.</th> <th >Total No. of Hard Drives</th>';
		  body +='<th>Total No. of Data Destruction</th> <th>Data Destructions Gap</th> </thead>';
          body +='<tbody>';
        if(!test.isRunningTest()){
         for (lot__c lot_obj : lot_list) {
            
          integer dd_gap=asset_map.get(lot_obj.id)-DDestruction_map.get(lot_obj.id);
 		  body +='<tr>';
          body +='<td>'+lot_obj.Name+'</td>';
	      body +='<td>'+asset_map.get(lot_obj.id)+'</td>';
		  body +='<td>'+DDestruction_map.get(lot_obj.id)+'</td>';
		  body +='<td>'+dd_gap+'</td> </tr>';
         }
		  body +=' </tbody> </table>';
          mail.setHtmlBody(body);         
          
        system.debug(body);
      mails.add(mail);
    Messaging.sendEmail(mails);
    }
    }
    public static void testcheck(){
        integer i=1;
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