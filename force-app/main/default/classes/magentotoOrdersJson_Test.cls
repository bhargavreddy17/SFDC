@isTest
public class magentotoOrdersJson_Test {
   
	
	 static testMethod void testEx1() 
	 {	
         magentotoOrdersJson mgntOrder = new magentotoOrdersJson();
         
         mgntOrder.applied_rule_ids = 'asdsf';
         mgntOrder.base_currency_code = 'sdfsdfsdf';
         mgntOrder.base_discount_amount = 1;
         mgntOrder.base_discount_tax_compensation_amount = 2;
         mgntOrder.base_grand_total = 1;
         mgntOrder.base_shipping_amount = 22;
         mgntOrder.base_shipping_discount_amount = 1;
         mgntOrder.base_shipping_discount_amount = 2;   
         String myJSON = JSON.serialize(mgntOrder);
		String jsonVal ='' ; 
		magentotoOrdersJson.parse(myJSON);
		
	 }

    

}