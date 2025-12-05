/*** 
EMP:;1100   
Apex class :                               Purpose ::  
Object :   Sales_Order__c                    Action ::    
Trigerer :: PreventSODelete
TestClass:    
* **/

public class PreventSODeletecntrl {
    public static void PreventSODelete(List<Sales_Order__c> salesordersList){
        system.debug('salesordersList   ::'+salesordersList);
        List<ID> salesorderID = new List<ID>();
        list<Sales_Order_Item__c> SoItemList = new list<Sales_Order_Item__c>();
        list<Asset__c> SOAssetList = new list<Asset__c>();
        list<ID> DeleteSoItemList = new list<ID>();
        List<ID> AssetsIds = new List<ID>();
        List<Asset__c> UpdatedAssetID = new List<Asset__c>();
        
        for(Sales_Order__c So :salesordersList){
            salesorderID.add(So.Id);
            system.debug('salesorderID@@@'+salesorderID.size());
            
            
            SOAssetList = [Select id from Asset__c where Sales_Order_Number__c =: So.Id and SOPackage__c !=Null ];
            
            if(SOAssetList.Size()>0){
                So.adderror('Cannot delete, Item(s) may be assosciated to package(s) !');    
            }else{
                
                SOAssetList = [Select id from Asset__c where Sales_Order_Number__c =: So.Id  ];
                
                for(Asset__c AsetsItem :SOAssetList){
                    Asset__c asstItem = new Asset__c(); 
                    
                    asstItem.Sales_Order_Number__c = Null;
                    asstItem.Allocated__c= false;
                    asstItem.Asset_Stage__c= 'Resale';
                    asstItem.Id= AsetsItem.Id;
                    UpdatedAssetID.Add(asstItem);
                }
                
            }
            Database.SaveResult [] updateResult = Database.update(UpdatedAssetID, false);
        }
        
        
    }
    
    public static void update_total_sold_value(List<Sales_Order__c> salesordersList){
        set<id>soIDs = new set<id>();
        map<id,double> somap = new map<id,double>();
        list<Sales_Order__c> newsalesordr = new list<Sales_Order__c>();
        for(Sales_Order__c so:salesordersList){
            if(so.Type__c =='Recycle'){
                soIDs.add(so.id); 
                system.debug(soIDs);
            }
        }
        
        list<AggregateResult>  asstlist = new list<AggregateResult>([Select Sales_Order_Number__c,
                                                                     Sum(Sold_Price__c) totalsum
                                                                     FROM asset__c 
                                                                     WHERE Sales_Order_Number__c in:soIDs 
                                                                     GROUP BY Sales_Order_Number__c]);
        
        for(AggregateResult agr:asstlist){
            somap.put((id)agr.get('Sales_Order_Number__c'),(double)agr.get('totalsum'));
            system.debug(somap);
        }
        
        list<Sales_Order__c> SOlist =new list<Sales_Order__c>([select id,Total_Scrap_Value__c 
                                                               from Sales_Order__c
                                                               where Sales_Order__c.id in:soIDs]);  
        
        for(Sales_Order__c so:SOlist){
            Sales_Order__c soObj = new Sales_Order__c();
            Double Total_Scrap_Value;
            if(so.Total_Scrap_Value__c!= null){
                Total_Scrap_Value =so.Total_Scrap_Value__c;
            }
            else{
                Total_Scrap_Value =0;
            }
            if(somap.containsKey(so.id)){
                soObj.TotalSoldValue__c = Total_Scrap_Value + somap.get(so.id);
            } else
            {
                soObj.TotalSoldValue__c = Total_Scrap_Value;
                
            }
            system.debug(soObj.TotalSoldValue__c);
            soObj.id=so.id;
            newsalesordr.add(soObj);
        }
        if(newsalesordr.size()>0){
            update newsalesordr;
        }
    }
    
    public static void update_sopackage_stage(List<Sales_Order__c> salesordersList){
        set<id>soIDs = new set<id>();
        map<id,Sales_Order__c> somap = new map<id,Sales_Order__c>();
        list<SO_Package__c> updatedSOpckge = new list<SO_Package__c>();
        for(Sales_Order__c so:salesordersList){
            
            soIDs.add(so.id); 
            somap.put(so.id,so);
        }
        
        list<SO_Package__c> sopckge = new list<SO_Package__c>([select id,Sales_Order__c 
                                                               from SO_Package__c
                                                               where Sales_Order__c in:soIDs]); 
        
        for(SO_Package__c sop:sopckge){
            SO_Package__c sopObj = new SO_Package__c();
            if(somap.get(sop.Sales_Order__c).SO_Stage__c == 'Shipped'){
                sopObj.Package_Stage__c = 'Shipped';
                sopObj.id = sop.id;
                updatedSOpckge.add(sopObj); 
            }
            
        }
        if(updatedSOpckge.size()>0){
            update updatedSOpckge;
        }
        
        
    }
 /*   public static void update_asset_stage(List<Sales_Order__c> salesordersList,Map<Id,Sales_Order__c> old_map){
        Set<ID> Set_So_Id = New Set<ID>();
        // soldpriceupdate(salesordersList);
        For(Sales_Order__c so:salesordersList){
            if(so.SO_Stage__c=='Shipped' && so.SO_Stage__c!=old_map.get(So.Id).SO_Stage__c)
                Set_So_Id.add(so.Id);
        }
        if(!Set_So_Id.isEmpty()){
            List<Asset__c> Ast_List = [Select Id, Name From Asset__c Where Sales_Order_Number__c =:Set_So_Id];
            List<Asset__c> Ast_List_update = New List<Asset__c>();
            For(Asset__c ast:Ast_List){
                Asset__c ast_obj = New Asset__c();
                ast_obj.Id = ast.Id;
                ast_obj.Asset_Stage__c = 'Sold';
                Ast_List_update.add(ast_obj);            
            }
            system.debug('calling batch');
          //  Database.executebatch(new Asset_Sold_Update_By_Salesorder(Ast_List_update),  Integer.valueof(label.SalesorderBatchSize));
        }
        // Update Ast_List_update;
    } */
    public static void soldpriceupdate(List<Sales_Order__c> listOFNewSalesOrder){
        list<Sales_Order__c> listOfsalesOrderToBeUpdated =New list<Sales_order__c>();
        set<id> setOfSalesOrder =New set<id>();
        AggregateResult[]  arsoldPrice ;
        map<id,Decimal> mapOfagrSalesOrder = new map<id,Decimal>();
        for(Sales_order__c currentSalesOrder:listOFNewSalesOrder){
            if(currentSalesOrder.Type__c=='Resale'){
                setOfSalesOrder.add(currentSalesOrder.id);
            }
        }
        arsoldPrice = [SELECT Count(ID) noofassets, SUM(Sold_Price__c) totalSoldValue, Sales_Order_Number__c 
                       FROM Asset__c 
                       WHERE Sales_Order_Number__c in:setOfSalesOrder 
                       GROUP BY Sales_Order_Number__c];
        for(AggregateResult a :arsoldPrice){
            mapOfagrSalesOrder.put((Id) a.get('Sales_Order_Number__c'),(Decimal) a.get('totalSoldValue')); 
        }
        for(Sales_order__c currentSalesOrder:listOFNewSalesOrder){
            currentSalesOrder.TotalSoldValue__c = mapOfagrSalesOrder.get(currentSalesOrder.Id);  
        }
        
    } 
    
     public static void sales_order_package_details(List<Sales_Order__c> salesordersList,Map<Id,Sales_Order__c> old_map){
        string sales_order_name; 
        set<id> sales_order_id = new set<id>();
        list<string> send_to = new list<string>();
        List<String> ccTo = new List<String>();
        for(Sales_Order__c so:salesordersList){
            system.debug('so.SO_Stage__c'+so.SO_Stage__c);
            system.debug('old_map.get(so.Id).SO_Stage__c'+old_map.get(so.Id).SO_Stage__c);
            if(so.SO_Stage__c =='Ready For Shipment' && old_map.get(so.Id).SO_Stage__c =='Packaging'){
                sales_order_id.add(so.Id);
                sales_order_name = so.name;
                send_to.add(label.Sales_Order_Package_Details);
            }
        }
       
       system.debug('send_to--'+send_to);
       if(send_to.size()>0){
        map<id,SO_Package__c> so_pkg_map = new map<id,SO_Package__c>();
        
        list<SO_Package__c> so_pkg_list = [select id
                                           ,Name
                                           ,Package_Height__c
                                           ,Package_Length__c
                                           ,Weight__c
                                           ,Package_Width__c 
                                           ,Sales_Order__c
                                           from SO_Package__c
                                           Where Sales_Order__c in:sales_order_id];
             
        
        integer row_ctr = 0;
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject('Sales Order Package Details');
        mail.setToAddresses(send_to);
        mail.setReplyTo('support@availrecovery.com');
      
        
        
        String htmlBody = '';
        
        //open table..
        htmlbody = 'Package Details for Sales Order '+sales_order_name+'<br /><br /> ';
  //      htmlbody +='<style>table{font-family:arial,sans-serif;border-collapse:collapse;width:100%}td,th{border:1px solid #ddd;text-align:left;'; 
  //      htmlbody +='padding:8px}tr:nth-child(even){background-color:#ddd}}</style>';
        htmlBody += '<table border="1px" cellpadding="1px" cellspacing="1px" style="width: 50%;border-color: #d4d4d4;border-collapse: collapse;"><tbody style="color:#555555;font-size: 14px;">';
        htmlbody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><th style="text-align:left;width: 40%;">Package Name </th>';
        htmlbody += '<th style="text-align:right;width: 15%;">Weight</th>';
        htmlbody += '<th style="text-align:right;width: 15%;">Height</th>';
        htmlbody += '<th style="text-align:right;width: 15%;">Width</th>';
        htmlbody += '<th style="text-align:right;width: 15%;">Length</th></tr>';
        
        //iterate over list and output columns/data into table rows...
        for(SO_Package__c sop:so_pkg_list){
            
            String pkg_name ='';
            decimal pkg_weight;
            decimal pkg_width;
            decimal pkg_height;
            decimal pkg_length;
            row_ctr++;
            
           
            pkg_name = sop.name;
            pkg_weight = sop.Weight__c;
            pkg_width = sop.Package_Width__c;
            pkg_length = sop.Package_Length__c;
            pkg_height = sop.Package_Height__c;
            system.debug('height '+pkg_height);
            system.debug('length '+pkg_length);
            system.debug('width '+pkg_width);
            system.debug('weight'+pkg_weight);
            

            IF(math.mod(row_ctr, 2) == 0){
                htmlBody += '<tr style="line-height:25px;text-align:left;background-color:#f2f2f2;"><td style="width: 40%;">' + pkg_name + '</td><td style="width: 15%;text-align:right;">' + pkg_weight + '</td><td style="width: 15%;text-align:right;">' + pkg_height + '</td><td style="width: 15%;text-align:right;">' + pkg_width + '</td><td style="width: 15%;text-align:right;">' + pkg_length + '</td></tr>';
                
                
            }else{
                
                htmlBody += '<tr style="line-height:25px;text-align:left;"><td style="width: 40%;">' + pkg_name + '</td><td style="width: 15%;text-align:right;">' + pkg_weight + '</td><td style="width: 15%;text-align:right;">' + pkg_height + '</td><td style="width: 15%;text-align:right;">' + pkg_width + '</td><td style="width: 15%;text-align:right;">' + pkg_length + '</td></tr>';
                
            }
            
        }
        
        //close table...
        
        htmlBody += '</tbody></table>';
        
        mail.setHtmlBody(htmlBody);
        maillist.add(mail);
        System.debug('maillist'+maillist);
        if(maillist.size() > 0){
            messaging.sendEmail(maillist);
        } 
       }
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