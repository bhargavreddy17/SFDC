/*
*********************************************************
Apex Class Name    : helix_salesorder
Created Date       : May 20, 2020
@description       : This class used for helix_salesorder
@author            : Adam Gonzalez

Version   Date         Author                               Modification
V1.0   20-05-2020  	Adam Gonzalez		                    Initial Version
V2.0   01-09-2025	Pradeep Barla							Modified Version
*********************************************************
*/
@RestResource(urlMapping='/SalesOrderHelix/*')
global class helix_salesorder {
    
    @HttpPost
    global static string doPost() {
        RestRequest req = RestContext.request;
        Blob body = req.requestBody;
        String requestString = body.toString();
        string result ='';
        if(requestString!=null){
            helix_salesorder_parser SO_detail= helix_salesorder_parser.parse(requestString);
            list<sales_order__c> salesorder_to_create = new list<sales_order__c>();
            map<string,decimal> map_of_asset_price = new map<string,decimal>();
            set<string> asset_id = new set<string>();
            ID SO_id;
            string message;       
            for(helix_salesorder_parser.Sales_Order helix_json_obj :SO_detail.Sales_Order_list){
                if(helix_json_obj.Asset_id!=''){
                    asset_id.add(helix_json_obj.Asset_id);
                }else{
                    asset_id.add(helix_json_obj.Serial_Number);
                    system.debug('helix_json_obj'+helix_json_obj);
                }
            }
            asset_id.remove(null);
            list<asset__c> asset_list = [select id,name,Serial_Number__c,Asset_Stage__c
                                         ,Sold_Price__c,Sales_Order_Number__c
                                         ,Lot_no__r.Internal_Brand__c,Processing_Center__c 
                                         from asset__c 
                                         where (Serial_Number__c in:asset_id 
                                                OR ID in:asset_id) 
                                         AND sales_order_number__c = null
                                        ];
            map<string,asset__c> map_ast =new map<string,asset__c>();
            for(asset__c ast:asset_list){
                map_ast.put(ast.Id,ast);
                map_ast.put(ast.Serial_Number__c,ast);
            }
            map<String,String> Map_toLink_asst_so =new Map<String,String>();
            Map<id,SO_Package__c> so_package_Map =new Map<id,SO_Package__c>();
            if(!asset_list.isEmpty()){
                for(helix_salesorder_parser.Sales_Order helix_json_obj :SO_detail.Sales_Order_list){
                    asset_id.add(helix_json_obj.Serial_Number);
                    system.debug('serial number '+helix_json_obj.Serial_Number);
                    if(helix_json_obj.Asset_id!=''){
                        map_of_asset_price.put(helix_json_obj.Asset_id,helix_json_obj.price);
                    }else{
                        map_of_asset_price.put(helix_json_obj.Serial_Number,helix_json_obj.price); 
                    }
                    Sales_order__c SO_obj = new Sales_order__c();
                    SO_obj.Account__c = helix_json_obj.SF_Account;
                    SO_obj.Invoice_Number__c = helix_json_obj.Invoice;
                    // SO_obj.TotalSoldValue__c = helix_json_obj.Price;
                    SO_obj.Tax__c = helix_json_obj.Tax;
                    SO_obj.SO_Stage__c='Shipped';
                    SO_obj.Type__c='Resale';
                    SO_obj.E_Commerce__c=true;
                    if(helix_json_obj.Asset_id!=''){
                        SO_obj.Internal_Brand__c=map_ast.get(helix_json_obj.Asset_id).Lot_no__r.Internal_Brand__c;
                    }else{
                        SO_obj.Internal_Brand__c=map_ast.get(helix_json_obj.Serial_Number).Lot_no__r.Internal_Brand__c; 
                    }
                    if(helix_json_obj.Asset_id!=''){
                        if(map_ast.get(helix_json_obj.Asset_id).Processing_Center__c=='Texas'){
                            SO_obj.Asset_Location__c='Teladvance Warehouse';
                        }else{
                            SO_obj.Asset_Location__c='Avail Warehouse'; 
                        }
                    }else{
                        if(map_ast.get(helix_json_obj.Serial_Number).Processing_Center__c=='Texas'){
                            SO_obj.Asset_Location__c='Teladvance Warehouse';
                        }else{
                            SO_obj.Asset_Location__c='Avail Warehouse'; 
                        } 
                    }
                    SO_obj.Payment_Received__c =true;
                    SO_obj.Payment_Date__c=date.today();
                    SO_obj.Invoice_Sent_to_Customer__c=date.today();
                    salesorder_to_create.add(SO_obj);
                    
                }
                list<SO_Package__c> so_package_list =new list<SO_Package__c>();
                list<sales_order__c> SO_list =new list<sales_order__c>();
                
                Map<String,sales_order__c> SO_Map =new Map<String,sales_order__c>();
                if(!salesorder_to_create.isEmpty()){
                    insert salesorder_to_create;
                    SO_list = [select id,name,Invoice_Number__c from sales_order__c where id in:salesorder_to_create];
                    for(Sales_order__c soObj:SO_list){
                        SO_Map.put(soObj.Invoice_Number__c,soObj);
                        SO_Package__c so_package =new SO_Package__c();
                        so_package.Name =soObj.Name+'-1';
                        so_package.Sales_Order__c =soObj.id;
                        so_package_list.add(so_package);
                        system.debug('so_package'+so_package);
                    }
                    insert so_package_list;
                    for(SO_Package__c soObj:so_package_list){
                        so_package_Map.put(soObj.Sales_Order__c,soObj);
                    }
                }
                
                
                for(helix_salesorder_parser.Sales_Order helix_json_obj :SO_detail.Sales_Order_list){
                    if(helix_json_obj.Asset_id!=''){
                        Map_toLink_asst_so.put(helix_json_obj.Asset_id,SO_Map.get(helix_json_obj.Invoice).id);
                    }else{
                        Map_toLink_asst_so.put(helix_json_obj.Serial_Number,SO_Map.get(helix_json_obj.Invoice).id);
                    }
                }
                
            }
            system.debug('asset_id size '+asset_id.size());
            asset_id.remove(null);
            if(!asset_list.isEmpty()){
                system.debug('asset_id 2'+asset_id);   
                system.debug('SO_id 2'+SO_id);       
                if(!asset_list.isEmpty()){                                            
                    for(asset__c ast:asset_list){ 
                        if(Map_toLink_asst_so.containskey(ast.id)){
                            ast.Sales_Order_Number__c = Map_toLink_asst_so.get(ast.Id);
                        }else{
                            ast.Sales_Order_Number__c = Map_toLink_asst_so.get(ast.Serial_Number__c);
                        }
                        ast.SOPackage__c=so_package_Map.get(ast.Sales_Order_Number__c).id;
                        if(map_of_asset_price.containskey(ast.id)){
                        	ast.Sold_Price__c = map_of_asset_price.get(ast.Id); 
                        }else{
                            ast.Sold_Price__c = map_of_asset_price.get(ast.Serial_Number__c); 
                        }
                        ast.E_Commerce__c=true;
                        ast.Asset_Stage__c ='Sold';
                        ast.By_Pass_Price_Update__c = true; //V2.0
                    }
                    update asset_list;
                    //V2.0 Code added by Pbarla 1026
                    // Reset the bypass flag
                    for(asset__c ast:asset_list){
                        ast.By_Pass_Price_Update__c = false;
                    }
                    update asset_list;
                    //V2.0 Code Ends by Pbarla 1026
                }else{
                    return message = 'Asset is already associated with Sales Order';
                }
                return Json.serialize(asset_list);
            }
            return 'Asset is already associated with Sales Order';
        }
        return 'No JSON';
    }
}