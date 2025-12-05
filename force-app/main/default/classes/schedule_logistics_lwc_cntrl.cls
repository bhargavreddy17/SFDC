public class schedule_logistics_lwc_cntrl {
    @AuraEnabled
    public static string get_pickup_address(string lot_id,list<string> document_ids, date pickupdate ){
        system.debug('document_ids '+document_ids);
  //      system.debug('document_ids '+pickupdate.format());
        set<id> ContentDocumentids  = new set<id>();
        List<Lot__c> lot_list=[Select id,name,Pickup_Address__c,Pickup_Address__r.Full_Address__c,
                               Weight__c,Estimated_Weight_lbs__c,Estimated_No_of_Assets__c,Opportunity__c,Account__r.Name,
                               Lot_Value__c,Special_Instructions_to_Logistics_Compan__c,OwnerId,Requested_services__c
                               ,Account__c,Processing_Center__c,Pickup_Address__r.name,Internal_brand__c
                               from Lot__c where id =:lot_id];
        list<Account_Address__c> pickup_add=[Select id, Name,Address_1__c,Address_2__c,City__c,State__c,Zip_Postal_Code__c,Country__c from Account_Address__c where id=:lot_list[0].Pickup_Address__c ];
        list<ContentVersion > attch_list = [SELECT title, 
                                          PathOnClient, 
                                          FileType,
                                          versiondata,
                                          FileExtension
                                          FROM contentversion 
                                          WHERE ContentDocumentId IN :document_ids];
        system.debug('attch_list '+attch_list);
        
        String pick_up_address;
        if(pickup_add[0].Address_1__c!=null){
            pick_up_address=pickup_add[0].Address_1__c;
        }
        if(pickup_add[0].Address_2__c!=null)
        {
            pick_up_address +=', '+pickup_add[0].Address_2__c;
        }
        if(pickup_add[0].City__c!=null)
        {
            pick_up_address +=', '+pickup_add[0].City__c;
        }
        if(pickup_add[0].State__c!=null)
        {
            pick_up_address +=', '+pickup_add[0].State__c;
        }
        if(pickup_add[0].Zip_Postal_Code__c!=null)
        {
            pick_up_address +=', '+pickup_add[0].Zip_Postal_Code__c;
        }
        if(pickup_add[0].Country__c!=null)
        {
            pick_up_address +=', '+pickup_add[0].Country__c;
        }
        system.debug('Pickup_Address__r.Full_Address__c'+pick_up_address);
        set<id> set_acc_id =new set<Id>();
        set<id> set_acc_add_id =new set<Id>();
        for(Lot__c lot:lot_list){
            set_acc_id.add(lot.Account__c);
            set_acc_add_id.add(lot.Pickup_Address__c);
        }
        if(!set_acc_add_id.isEmpty()){
            
            
            List<Account_Address__c> acc_address_list = [select id,COI_Required__c,Maximum_Truck_Size__c,Loading_Dock_Available__c,account__c
                                                         ,Building_Type__c,Union_Labor_Required__c,Afterhours_Required__c
                                                         ,Floor_Protection_Required__c,Elevator_Availability__c
                                                         ,Default_Service_Level__c,Site_Contact__c,Site_Contact__r.name
                                                         ,Site_Contact__r.phone,Site_Contact__r.email,Full_Address__c,Approximate_Employee_Count__c,Notes__c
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
            
            String Site_Contact=acc_address_list[0].Site_Contact__r.name== Null ? 'None':acc_address_list[0].Site_Contact__r.name;        
            String Site_Contact_phone =acc_address_list[0].Site_Contact__r.phone== Null ? 'None':acc_address_list[0].Site_Contact__r.phone; 
            String Site_Contact_email =acc_address_list[0].Site_Contact__r.email== Null ? 'None':acc_address_list[0].Site_Contact__r.email; 
            String Requested_services=lot_list[0].Requested_services__c ==null ? 'None':lot_list[0].Requested_services__c;
            Decimal Estimated_Weight_lbs=lot_list[0].Estimated_Weight_lbs__c ==null ? 0:lot_list[0].Estimated_Weight_lbs__c;
            String Special_Instructions_to_Logistics_Compan=lot_list[0].Special_Instructions_to_Logistics_Compan__c ==null ? 'None':lot_list[0].Special_Instructions_to_Logistics_Compan__c;
            String Internal_brand =lot_list[0].internal_brand__c ==null ? 'None':lot_list[0].internal_brand__c;
            String Default_Service_Level=acc_address_list[0].Default_Service_Level__c ==null ? 'None':acc_address_list[0].Default_Service_Level__c;
            Decimal Approximate_Employee_Count=acc_address_list[0].Approximate_Employee_Count__c ==null ? 0:acc_address_list[0].Approximate_Employee_Count__c;
            
            string notes;
            if(acc_address_list[0].notes__c == '' || acc_address_list[0].notes__c == null){
                if(Afterhours_Required == 'yes'){
                    notes = 'Contact Site Personnel for Pickup window';
                }else{
                    notes = 'Pickup between 9AM-4PM Local Time.'; 
                }
            }else{
                 notes = acc_address_list[0].notes__c;
            }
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
            List<Messaging.Emailfileattachment> attachment_list = new List<Messaging.Emailfileattachment>();
            Messaging.SingleEmailMessage mail =new Messaging.SingleEmailMessage(); 
             
            
            for ( ContentVersion cversion : attch_list){
                Messaging.Emailfileattachment efa1 = new Messaging.Emailfileattachment();
                blob WOCFbody = cversion.versiondata;
                system.debug('body : '+WOCFbody+'-----------'+cversion.title);
                efa1 = new Messaging.Emailfileattachment();
                efa1.setFileName(cversion.title + '.' + cversion.FileExtension);
                efa1.setBody(WOCFbody);
                attachment_list.add(efa1);
               
            }            
            
            system.debug('mail sender for'); 
            string label_value;
            List<String> sendTo = new List<String>(); 
            label_value = label.joe_lotLogisticInfo_email;
            sendTo =  label_value.split(',');
            // sendTo.add('ana.carrillo@availrecovery.com');
            //        if(lot_list[0].OwnerId==label.Zach_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.Diana_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.justin_lotLogisticsInfo_mail || lot_list[0].OwnerId==label.Chris_lotLogisticsInfo_mail){
            //   sendTo.add(label.Lot_Logistics_Information_email);
            //      sendTo.add('sandeepsingh@keenagile.com');
            //   sendTo.add('keenagile@gmail.com');
            //      }else{
            //         sendTo.add(label.joe_lotLogisticInfo_email);
            //         sendTo.add(label.Lot_Logistics_Information_email);
            // sendTo.add('vishalshrotriya@keenagile.com'); 
            //   sendTo.add('keenagile@gmail.com'); 
            //        }
            mail.setToAddresses(sendTo);
            //   mail.setReplyTo('support@availrecovery.com');
            mail.setSenderDisplayName('Salesforce Support');
            List<String> ccTo = new List<String>();
            //     ccTo.add(user_list[0].email);
            //       mail.setCcAddresses(ccTo);
            mail.setSubject('[Pickup Request] - for '+lot_list[0].Account__r.Name+', Lot No.'+lot_list[0].Name);
            String body=' <style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
            body +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
            body +='<table border="0" cellpadding="0" cellspacing="0" style="width: 100%;"><tbody style="color:#555555;font-size: 14px;">';
             body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Pickup Location Name</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Pickup_Address__r.name+'</td></tr>';
            body +='<tr><td style="width: 20%;"><strong>Pickup Date</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+pickupdate.format()+'</td></tr>';
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Processing Center</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Processing_Center__c+'</td></tr>';
            body +='<tr><td style="width: 20%;"><strong>Lot No.</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Name+'</td></tr>';     
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Internal Brand</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Internal_brand+'</td></tr>';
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
            body +='<tr><td style="width: 20%;"><strong>Site Contact Phone </strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Site_Contact_phone+'</td></tr>';
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Site Contact Email</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Site_Contact_email+'</td></tr>'; 
            body +='<tr><td style="width: 20%;"><strong>Notes </strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+notes+'</td></tr>';
            
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Estimate Number of Assets</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Estimated_No_of_Assets__c+'</td></tr>';   
            body +='<tr><td style="width: 20%;"><strong>Approximate Employee Count </strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Approximate_Employee_Count+'</td></tr>';
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Address</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+pick_up_address+'</td></tr>';
            body +='<tr><td style="width: 20%;"><strong>Estimated Weight:</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Estimated_Weight_lbs+'</td></tr>';
            
            
            //       body +='<tr><td style="width: 20%;"><strong>Estimated Value</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+lot_list[0].Lot_Value__c+'</td></tr>';
            body +='<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 20%;"><strong>Special Instruction to Logistic Company</strong></td><td style="width: 1%;">:</td><td style="width: 60%;">'+Special_Instructions_to_Logistics_Compan+'</td></tr>';
            body +='</tbody></table>';
            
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
            mail.setFileAttachments(attachment_list);
           
            system.debug(body);
            mails.add(mail);
            
            Messaging.sendEmail(mails);
            return 'Success';
        }else{
            return 'No Pick-Up Address Found';    
        } 
        
    }
    
    @AuraEnabled
    public static date get_pickup_date(){
        Datetime dt = DateTime.newInstance(Date.today()+3, Time.newInstance(0, 0, 0, 0));
        system.debug('Today date '+system.today());
        date date_var = system.today().addDays(3);
        string dayOfWeek = dt.format('EEEE');
        if(dayOfWeek == 'Saturday'){
          date_var = date_var.addDays(2); 
        }if(dayOfWeek == 'Sunday'){
          date_var = date_var.addDays(1); 
        }
        system.debug('date_var '+date_var);
        return date_var;
    
    }
    
 /*   
    @AuraEnabled
    public static void update_attachment(string lot_id, String filedata){
        
        if(String.isNotBlank(FileData)) {
                List<FileDataWP> files = (List<FileDataWP>) JSON.deserialize(filedata, List<FileDataWP>.class);
                System.debug(files);
 
                List<ContentVersion> cvList = new List<ContentVersion>();
                for(FileDataWP file : files) {
                    ContentVersion conVer = new ContentVersion();
                    conVer.ContentLocation = 'S'; // S = Salesforce, E = External Files
                    conVer.VersionData = EncodingUtil.base64Decode(file.fileContent);
                    conVer.Title = file.fileName;
                    conVer.PathOnClient = file.fileName;
                    cvList.add(conVer);
                }
                Insert cvList;
 
                List<ContentDocumentLink> cdList = new List<ContentDocumentLink>();
                for(ContentVersion cv : [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cvList]) {
                    ContentDocumentLink conDocLink = New ContentDocumentLink();
                    conDocLink.LinkedEntityId = lot_id;
                    conDocLink.ContentDocumentId = cv.ContentDocumentId;
                    conDocLink.Visibility = 'AllUsers';
                    conDocLink.shareType = 'V'; // V = Viewer, C = Collaborator, I = Inferred
                    cdList.add(conDocLink);
                }
                Insert cdList;
      }
        
    }
    public class FileDataWP {
        public String fileName;
        public String fileContent;
    }
 */
}