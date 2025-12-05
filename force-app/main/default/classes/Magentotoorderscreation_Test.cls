@isTest(SeeAllData=true)
private class Magentotoorderscreation_Test {
    
      static testMethod void methodName() {
         test.startTest(); 
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
         Magentotoorderscreation mgntoOrders = new Magentotoorderscreation();
          
        //String jsonitem = '{ "applied_rule_ids": "1","customer_email": "jdoe0228@exsdfsdfample.com","customer_firstname": "Jane6",  "customer_group_id": 1,  "customer_id": 3,  "customer_is_guest": 0,  "customer_lastname": "Dofde0ss8",  "customer_note_notify": 1, "billing_address": {  "address_type": "billing",  "city": "Purchase",    "country_id": "US",    "email": "jdoe@asdasdas.com",  "entity_id": 6,    "firstname": "Jane",    "lastname": "Doe",    "parent_id": 3,    "postcode": "10577",    "region": "New York",    "region_code": "NY",    "region_id": 43,    "street": [      "123 Oak Ave"    ],    "telephone": "512-555-1111"  },"Items": [ {"sfdc_id":"a1i2h000001dQgaAAE","name": "Radiant Tee-M-Orange", "no_discount": 0, "order_id": 3, "original_price": 22, "price": 22, "price_incl_tax": 22, "product_id": 1553, "product_type": "simple",  "qty_canceled": 0, "qty_invoiced": 0, "qty_ordered":1, "qty_refunded": 0, "qty_shipped": 0, "quote_item_id": 6, "row_invoiced": 0,   "row_total": 22,      "row_total_incl_tax": 22,  "row_weight": 1,  "sku": "WS12-M-Orange", "store_id": 1,  "tax_amount": 0,  "tax_invoiced": 0,      "tax_percent": 0, "updated_at": "2017-08-21 22:22:19",   "weight": 1   }]  }';
        String jsonitem = '{ "applied_rule_ids": "1","customer_email": "jdoe0228@exsdfsdfample.com","customer_firstname": "Jane6",  "customer_group_id": 1,  "customer_id": 3,  "customer_is_guest": 0,  "customer_lastname": "Dofde0ss8",  "customer_note_notify": 1, "billing_address": {  "address_type": "billing",  "city": "Purchase",    "country_id": "US",    "email": "jdoe@asdasdas.com",  "entity_id": 6,    "firstname": "Jane",    "lastname": "Doe",    "parent_id": 3,    "postcode": "10577",    "region": "New York",    "region_code": "NY",    "region_id": 43,    "street": [      "123 Oak Ave"    ],    "telephone": "512-555-1111"  },"Items": [ {"sfdc_id":"a1i2E0000058Km1QAE","name": "Radiant Tee-M-Orange", "no_discount": 0, "order_id": 3, "original_price": 22, "price": 22, "price_incl_tax": 22, "product_id": 1553, "product_type": "simple",  "qty_canceled": 0, "qty_invoiced": 0, "qty_ordered":1, "qty_refunded": 0, "qty_shipped": 0, "quote_item_id": 6, "row_invoiced": 0,   "row_total": 22,      "row_total_incl_tax": 22,  "row_weight": 1,  "sku": "WS12-M-Orange", "Master_Item_SKU__c": "WS12-M-Orange", "store_id": 1,  "tax_amount": 0,  "tax_invoiced": 0,      "tax_percent": 0, "updated_at": "2017-08-21 22:22:19",   "weight": 1   }]  }';
      
          
      //  mgorder.ebay_Account_Id = acc.id;   	          
       //  String myJSON = JSON.serialize(mgorder);
        //  system.debug('myJSON-'+myJSON);		              
              
              RestRequest request = new RestRequest();
             // request.requestUri ='https://availrecovery--sandboxam1.lightning.force.com/services/apexrest/mSalesOrdermagento';
              request.httpMethod = 'POST';
              request.requestBody = Blob.valueof(jsonitem);
              
              RestContext.request = request;
              Magentotoorderscreation.doPost();
           	  test.stopTest();
          	 // Magentotoorderscreation.masterItemskuservice(myJSON, );
              
              
                 
     }

}