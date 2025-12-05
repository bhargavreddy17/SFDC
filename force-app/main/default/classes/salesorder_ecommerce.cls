@RestResource(urlMapping='/SalesOrderEcommerce/*')
global class salesorder_ecommerce {
		@HttpPost 
        global static string doPost() {
            RestRequest req = RestContext.request;
            Blob body = req.requestBody;
            String requestString = body.toString();
            RestContext.response.responseBody= body ;
            salesorder_ecommerceJson SO_detail= salesorder_ecommerceJson.parse(requestString);
            salesorder_ecommerceJson  responseresult = SO_detail;
            system.debug('responseresult'+responseresult);
            string errorreturn='';
                RestResponse res = RestContext.response;
            set<id> set_asset_id = new set<id>();
            for(salesorder_ecommerceJson.Items current_id:responseresult.Items){
                set_asset_id.add(current_id.SFAssetID);
            }
            list<Asset__c> assetlist=[Select id,Sold_Price__c,Sales_Order_Number__c,Allocated__c,Asset_Stage__c from
                                  Asset__c where id in:set_asset_id order by CreatedDate asc  ];
            for(Asset__c current_asset:assetlist){
                if( current_asset.Sales_Order_Number__c!=null){
                    errorreturn ='Asset already sold, Asset id - '+ current_asset.id;
                }else if(current_asset.Asset_Stage__c!=responseresult.Types){
                    if(errorreturn==''){
                        errorreturn= 'Asset stage is not'+ responseresult.Types+', Asset id - '+ current_asset.id;
                    }else{
                    errorreturn+=', '+ current_asset.id;
                    }
                        } 
            }
            string errorreturn1 ='';
             if(errorreturn!=''){
                    errorreturn1=errorreturn;
                    res.responsebody = Blob.valueOf(JSON.serialize(errorreturn1));
            		res.statusCode = 400;
                 	//error_log_notification.error_log_and_notification('Teladvance Integration', errorreturn, 'Teladvance Integration');
                    return errorreturn1;
                }      
            //Creating Contact 
 //           Contact c= createcontact(SO_detail);
 //           Sales_Order__c so= createSalesOrder(SO_detail,c.Id);
             Sales_Order__c so= createSalesOrder(SO_detail);
            masterItemskuservice(SO_detail,so.Id);
			
            if(!Test.isRunningTest()){
	            RestContext.response.responseBody= body ;
            }  
             return requestString; 
            
        }
  /*  
   public static Contact createcontact(salesorder_ecommerceJson SO_detail){
       system.debug('SO_detail-'+SO_detail);
        Contact c= new Contact(email=SO_detail.customer_email, firstName=SO_detail.customer_firstname,
                               lastName= SO_detail.customer_lastname,ecommcustomerId__c=SO_detail.customer_id,
                               Accountid= label.ebay_Account_Id);
        
        insert c;
        
       return c;
    }
  */  
//    public static Sales_Order__c createSalesOrder(salesorder_ecommerceJson SO_detail,Id contactId){
         public static Sales_Order__c createSalesOrder(salesorder_ecommerceJson SO_detail){
			//	string sodate =SO_detail.SalesOrder_Date;
        Sales_Order__c so= new Sales_Order__c(Account__c= SO_detail.SFAccountID,
                                  //            Contact__c= contactId,
                                  //            Street__c=SO_detail.Billing_address.street[0],   
                                  //            City__c=SO_detail.Billing_address.city,
                                  //            Country_ID__c= SO_detail.Billing_address.country_id,
                                  //            State__c=SO_detail.Billing_address.region_code,
                                  //            SODate__c=system.today());
                                                Type__c = SO_detail.Types,
                                                SO_Stage__c = SO_detail.Stage,
                                               // SODate__c= date.parse(sodate)
                                             SODate__c=SO_detail.SalesOrder_Date);
        
        insert so;
        
        
        return so;
    }
    
    public static void masterItemskuservice(salesorder_ecommerceJson SO_detail, Id salesorderId){
        map<Id,list<salesorder_ecommerceJson.Items>> mapofmasterItemandorder= new  map<Id,list<salesorder_ecommerceJson.Items>>();
        map<Id,list<Asset__c>> mapofasset= new  map<Id,list<Asset__c>>();
        for(salesorder_ecommerceJson.Items order : SO_detail.Items){
            if(mapofmasterItemandorder.containskey(order.SFAssetID)){
                list<salesorder_ecommerceJson.Items> orderlist= mapofmasterItemandorder.get(order.SFAssetID);
                orderlist.add(order);
                mapofmasterItemandorder.put(order.SFAssetID,orderlist);
            }else{
                list<salesorder_ecommerceJson.Items> orderlist= new list<salesorder_ecommerceJson.Items>();
                orderlist.add(order);
                mapofmasterItemandorder.put(order.SFAssetID,orderlist);
           }
        }
        
        list<Asset__c> assetlist=[Select id,Sold_Price__c,Sales_Order_Number__c,Allocated__c,Asset_Stage__c from
                                  Asset__c where Asset_Stage__c =: 'Resale' and id in:mapofmasterItemandorder.keyset() order by CreatedDate asc  ];
        system.debug('assetlist ' + assetlist);
        for(Asset__c asset: assetlist){
            if(mapofasset.containskey(asset.id)){
                list<Asset__c> listofAsset= mapofasset.get(asset.Master_Item_SKU__c);
                listofAsset.add(asset);
                mapofasset.put(asset.id,listofAsset);
            }else{
                list<Asset__c> listofAsset= new list<Asset__c>();
                listofAsset.add(asset);
                mapofasset.put(asset.id,listofAsset);
            }
        }
        list<Asset__c> listtoUpdate= new list<Asset__c>();

        for(Id masteritem: mapofmasterItemandorder.keyset()){
            for(salesorder_ecommerceJson.Items item: mapofmasterItemandorder.get(masteritem)){
                Boolean dontrun= false;
                Integer count= 0;
                if(dontrun==false){
                system.debug('mapofasset.get(masteritem) ' + masteritem);
                system.debug('mapofasset.get(masteritem) ' + mapofasset.get(masteritem));
                for(Asset__c asset: mapofasset.get(masteritem) ){  
                    
                    if(count== Item.Quantity ){
                        dontrun= true;
                        break ;
                    }else{
                        asset.Asset_Stage__c='Sold';
                        asset.Sold_Price__c=(Decimal) item.SoldPrice;
                        asset.Sales_Order_Number__c =salesorderId;
                        asset.Allocated__c=true;
                        listtoUpdate.add(asset);
                        
                    }
                    count ++;
                }}
            }
        }
        
        if(listtoUpdate.size()> 0){
          //  commisionCalculationService.skipAssetTrigger=false;
            update listtoUpdate;
            //AssetTriggerController.assetSOTotalSoldValue(listtoUpdate);
        }
    }
        
}