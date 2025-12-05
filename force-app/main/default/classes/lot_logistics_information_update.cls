public class lot_logistics_information_update {
    @AuraEnabled
    public static void send_logistics_information(string recordId){
        List<Lot__c> lot_list=[Select id, name,Pickup_Address__c,Pickup_Address__r.Full_Address__c,
                               Weight__c,Estimated_Weight_lbs__c,Estimated_No_of_Assets__c,Opportunity__c,Account__r.Name,
                               Lot_Value__c,Special_Instructions_to_Logistics_Compan__c,OwnerId,Requested_services__c
                               ,Account__c
                               from Lot__c where id =:recordId];
        set<id> set_acc_id =new set<Id>();
        set<id> set_acc_add_id =new set<Id>();
        for(Lot__c lot:lot_list){
            set_acc_id.add(lot.Account__c);
            set_acc_add_id.add(lot.Pickup_Address__c);
        }
        List<Account_Address__c> acc_address_list = [select id,COI_Required__c,Maximum_Truck_Size__c,Loading_Dock_Available__c,account__c
                                                                                    ,Building_Type__c,Union_Labor_Required__c,Afterhours_Required__c
                                                                                    ,Floor_Protection_Required__c,Elevator_Availability__c
                                                                                    ,Default_Service_Level__c,Site_Contact__c
                                                                                    ,Full_Address__c,Approximate_Employee_Count__c
                                                                                   from Account_Address__c where
                                                                                   id=:set_acc_add_id];
         map<id,Account_Address__c> pick_address_map=new map<id,Account_Address__c>();
        for(Account_Address__c accadd:acc_address_list){
            pick_address_map.put(accadd.account__c,accadd);
        }
        String COI_Required=acc_address_list[0].COI_Required__c ? 'Yes':'No';
        String Union_Labor_Required=acc_address_list[0].Union_Labor_Required__c ? 'Yes':'No';
        String Floor_Protection_Required=acc_address_list[0].Floor_Protection_Required__c ? 'Yes':'No';
        String Afterhours_Required=acc_address_list[0].Afterhours_Required__c ? 'Yes':'No';
        String Maximum_Truck_Size=acc_address_list[0].Maximum_Truck_Size__c== Null? 'None':acc_address_list[0].Maximum_Truck_Size__c;
        String Loading_Dock_Available=acc_address_list[0].Loading_Dock_Available__c== Null ? 'None':acc_address_list[0].Loading_Dock_Available__c;
        String Building_Type=acc_address_list[0].Building_Type__c== Null? 'None':acc_address_list[0].Building_Type__c;
        String Elevator_Availability=acc_address_list[0].Elevator_Availability__c== Null ? 'None':acc_address_list[0].Elevator_Availability__c;
 		
        String Site_Contact=acc_address_list[0].Site_Contact__c== Null ? 'None':acc_address_list[0].Site_Contact__c;        
        
        String Requested_services=lot_list[0].Requested_services__c ==null ? 'None':lot_list[0].Requested_services__c;
        Decimal Estimated_Weight_lbs=lot_list[0].Estimated_Weight_lbs__c ==null ? 0:lot_list[0].Estimated_Weight_lbs__c;
        String Special_Instructions_to_Logistics_Compan=lot_list[0].Special_Instructions_to_Logistics_Compan__c ==null ? 'None':lot_list[0].Special_Instructions_to_Logistics_Compan__c;
        String Default_Service_Level=acc_address_list[0].Default_Service_Level__c ==null ? 'None':acc_address_list[0].Default_Service_Level__c;
        Decimal Approximate_Employee_Count=acc_address_list[0].Approximate_Employee_Count__c ==null ? 0:acc_address_list[0].Approximate_Employee_Count__c;
        
        system.debug('pick_address_map'+pick_address_map);
         List<AggregateResult>  agr_quote_cal =[select CategoryConfig__r.Name categconfig,
                                                sum(Extended_Weight__c) ext_weight,
                                                sum(Extended_Value__c) ext_value,
                                                sum(Quantity__c) quantity
                                                from Quote_Calculation__c 
                                                where Opportunity__c =:lot_list[0].Opportunity__c
                                               group by CategoryConfig__r.Name];
        list<user> user_list=[select email from user where id =:lot_list[0].OwnerId];
        
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
                 Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
                  system.debug('mail sender for');  
                  List<String> sendTo = new List<String>();      
                 // sendTo.add('ana.carrillo@availrecovery.com');
        		  if(lot_list[0].OwnerId==label.Zach_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.Diana_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.justin_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.Chris_lotLogisticsInfo_mail){
                  sendTo.add(label.Lot_Logistics_Information_email);
                 // sendTo.add('sandeepsingh@keenagile.com');
                   //   sendTo.add('keenagile@gmail.com');
                  }else{
                     sendTo.add(label.joe_lotLogisticInfo_email);
                 // sendTo.add('sandeepsingh@keenagile.com'); 
                   //   sendTo.add('keenagile@gmail.com'); 
                  }
                  mail.setToAddresses(sendTo);
                  mail.setReplyTo('support@availrecovery.com');
                  mail.setSenderDisplayName('Salesforce Support');
        		  List<String> ccTo = new List<String>();
      			  ccTo.add(user_list[0].email);
      			  mail.setCcAddresses(ccTo);
                  mail.setSubject('[Pickup Request] - for '+lot_list[0].Account__r.Name+', Lot No.'+lot_list[0].Name);
                  String body=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
                  body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
                  body +='<table border="0" cellpadding="0" cellspacing="0" style="width: 100%;"><tbody style="color:#555555;font-size: 14px;">';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Lot No.</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Name+'</td></tr>';
				  body +='<tr><td style="width: 20%;"><strong>Account</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Account__r.Name+'</td></tr>';
        		  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Requested Services</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Requested_services+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>COI Required</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+COI_Required+'</td></tr>';
               	  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Maximum Truck Size</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Maximum_Truck_Size+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Loading Dock Available</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Loading_Dock_Available+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Building Type</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Building_Type+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Union Labor Required</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Union_Labor_Required+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Afterhours Required</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Afterhours_Required+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Floor Protection Required</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Floor_Protection_Required+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Elevator Availability</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Elevator_Availability+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Default Service Level</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Default_Service_Level+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Site Contact</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Site_Contact+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Approximate Employee Count </strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Approximate_Employee_Count+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Address</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Pickup_Address__r.Full_Address__c+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Estimated Weight:</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Estimated_Weight_lbs+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Estimate Number of Assets</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Estimated_No_of_Assets__c+'</td></tr>';
                  body +='<tr><td style="width: 20%;"><strong>Estimated Value</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Lot_Value__c+'</td></tr>';
                  body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Special Instruction to Logistic Company</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Special_Instructions_to_Logistics_Compan+'</td></tr>';
                  body +='</tbody></table>';
                  body +='<h3>Summary of Quote Calculation</h3><table style="width: 45%;"><thead><tr>';
         		  body +='<th style="text-align: left; background-color:#ddd;">Category</th><th style="text-align: right; background-color:#ddd;">Quantity</th></tr></thead><tbody>';
         		 // body +='<th style="width: 24.5586%; text-align: right;">Extended Weight</th>';
           		 // body +='<th style="width: 25.2555%; text-align: right;">Extended Value</th></tr></thead><tbody>';
        integer ctr=0;
        
        for(AggregateResult agr:agr_quote_cal){
            system.debug(math.mod(ctr, 2));
            if(math.mod(ctr, 2) == 0){
                system.debug('22222222222)');
                body +='<tr><td style="width: 25.0000%;">'+agr.get('categconfig')+'</td><td style="width: 25.0000%;">';
                body +='<div style="text-align: right;">'+agr.get('quantity')+'</div></td>';
            }else{
                system.debug('11111111)');
                body +='<tr style="background-color:#f2f2f2;"><td style="width: 25.0000%;">'+agr.get('categconfig')+'</td><td style="width: 25.0000%;">';
                body +='<div style="text-align: right;">'+agr.get('quantity')+'</div></td>';
            }
            ctr++;
        }
        body +='</tbody></table>';
                  mail.setHtmlBody(body);         
                  
                system.debug(body);
              mails.add(mail);
       
            Messaging.sendEmail(mails);
        
         
    }
}