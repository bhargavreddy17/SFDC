@RestResource(urlMapping='/mSalesOrdermagento/*')
global class Magentotoorderscreation {

        @HttpPost
        global static void doPost() {
            RestRequest req = RestContext.request;
            Blob body = req.requestBody;
            String requestString = body.toString();
            magentotoOrdersJson ordermagento= magentotoOrdersJson.parse(requestString);
            
            //Creating Contact
            Contact c= createcontact(ordermagento);
            Sales_Order__c so= createSalesOrder(ordermagento,c.Id);
            masterItemskuservice(ordermagento,so.Id);
			
            if(!Test.isRunningTest()){
	            RestContext.response.responseBody= body ;
            }  
              
            
        }
    
   public static Contact createcontact(magentotoOrdersJson ordermagento){
       system.debug('ordermagento-'+ordermagento);
        Contact c= new Contact(email=ordermagento.customer_email, firstName=ordermagento.customer_firstname,
                               lastName= ordermagento.customer_lastname,ecommcustomerId__c=ordermagento.customer_id,
                               Accountid= label.ebay_Account_Id);
        
        insert c;
        
       return c;
    }
    
    public static Sales_Order__c createSalesOrder(magentotoOrdersJson ordermagento,Id contactId){
        Sales_Order__c so= new Sales_Order__c(Account__c= label.ebay_Account_Id,
                                              Contact__c= contactId,
                                             Street__c=ordermagento.Billing_address.street[0],
                                              City__c=ordermagento.Billing_address.city,
                                             Country_ID__c= ordermagento.Billing_address.country_id,
                                              State__c=ordermagento.Billing_address.region_code,
                                              SODate__c=system.today());
        
        insert so;
        
        return so;
    }
    
    public static void masterItemskuservice(magentotoOrdersJson ordermagento, Id salesorderId){
        map<Id,list<magentotoOrdersJson.Items>> mapofmasterItemandorder= new  map<Id,list<magentotoOrdersJson.Items>>();
        map<Id,list<Asset__c>> mapofasset= new  map<Id,list<Asset__c>>();
        for(magentotoOrdersJson.Items order : ordermagento.Items){
            if(mapofmasterItemandorder.containskey(order.sfdc_id)){
                list<magentotoOrdersJson.Items> orderlist= mapofmasterItemandorder.get(order.sfdc_id);
                orderlist.add(order);
                mapofmasterItemandorder.put(order.sfdc_id,orderlist);
            }else{
                list<magentotoOrdersJson.Items> orderlist= new list<magentotoOrdersJson.Items>();
                orderlist.add(order);
                mapofmasterItemandorder.put(order.sfdc_id,orderlist);
           }
        }
        
        list<Asset__c> assetlist=[Select id,Sold_Price__c,Sales_Order_Number__c,Allocated__c,Asset_Stage__c,Master_Item_SKU__c from
                                  Asset__c where Asset_Stage__c =: 'Resale' and Master_Item_SKU__c in: mapofmasterItemandorder.keyset() order by CreatedDate asc  ];
        system.debug('assetlist ' + assetlist);
        for(Asset__c asset: assetlist){
            if(mapofasset.containskey(asset.Master_Item_SKU__c)){
                list<Asset__c> listofAsset= mapofasset.get(asset.Master_Item_SKU__c);
                listofAsset.add(asset);
                mapofasset.put(asset.Master_Item_SKU__c,listofAsset);
            }else{
                list<Asset__c> listofAsset= new list<Asset__c>();
                listofAsset.add(asset);
                mapofasset.put(asset.Master_Item_SKU__c,listofAsset);
            }
        }
        list<Asset__c> listtoUpdate= new list<Asset__c>();

        for(Id masteritem: mapofmasterItemandorder.keyset()){
            for(magentotoOrdersJson.Items item: mapofmasterItemandorder.get(masteritem)){
                Boolean dontrun= false;
                Integer count= 0;
                if(dontrun==false){
                system.debug('mapofasset.get(masteritem) ' + masteritem);
                system.debug('mapofasset.get(masteritem) ' + mapofasset.get(masteritem));
                for(Asset__c asset: mapofasset.get(masteritem) ){  
                    
                    if(count== item.qty_ordered ){
                        dontrun= true;
                        break ;
                    }else{
                        asset.Asset_Stage__c='Sold';
                        asset.Sold_Price__c=(Decimal) item.price;
                        asset.Sales_Order_Number__c =salesorderId;
                        asset.Allocated__c=true;
                        listtoUpdate.add(asset);
                        
                    }
                    count ++;
                }}
            }
        }
        
        if(listtoUpdate.size()> 0){
            update listtoUpdate;
        }
    }
        
        
    
    }