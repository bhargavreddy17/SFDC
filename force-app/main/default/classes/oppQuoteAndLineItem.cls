public class oppQuoteAndLineItem {
    @AuraEnabled
    public static void createQuote(string recordId){
        system.debug(recordId);
        List<Quote> lstQ = new List<Quote>();		
        //Preparing the new quotes - one for each Opportunity
        List<Opportunity> opps =[select id,Primary_Contact__c,Primary_Contact__r.Email, Primary_Contact__r.Phone
                                 ,Total_Gross_Profit__c, Customer_Logistics_Cost__c,Value_of_Scrap__c,Labor_Cost__c,
                                 Recommended_Routing__c,Customer_Expectation__c,StageName,
                                 Pricing_Assumptions__c,Pickup_Location__c,Lot_Offer__c, 
                                 Name,Type, CloseDate from Opportunity where Id  =:recordid];
        system.debug(opps);
        for (Opportunity o : opps) {
            if(o.StageName=='Downstream Quoted'){
                //====START - Buyout Offer / Fee Based 
                Quote q =new Quote();
                q.name = 'Buyout Offer / Fee Based';
                q.opportunityId = o.id;
                q.Type__c = o.Recommended_Routing__c;
				q.ContactId=o.Primary_Contact__c;
                q.Email = o.Primary_Contact__r.Email;
                q.Phone = o.Primary_Contact__r.Phone;
                // q.Assumptions_for_Quote__c = o.Pricing_Assumptions__c;
                // q.ShippingName = o.Pickup_Location__c;
                lstQ.add(q);				
                //}
                system.debug(lstQ);
                insert lstQ;
                qline1_EstimatedLogisticsCost(q.Id,o.Customer_Logistics_Cost__c);
                qline3_BuyoutPrice(q.Id,o.Lot_Offer__c);
                qline5_CertificateofDisposal(q.Id);
                qline6_Serialized_Certificate_of_DataDestruction(q.Id);
                lstQ.clear();
                //====END -Buyout Offer / Fee Based 

                //====START -Buyout Offer (Exclude Scrap) 
                Quote q1 =new Quote();
                q1.name = 'Buyout Offer (Exclude Scrap)';
                //   q1.ContactId=o.Primary_Contact__c;
                q1.opportunityId = o.id;
                //  q1.Assumptions_for_Quote__c = o.Pricing_Assumptions__c;
                //   q1.ShippingName = o.Pickup_Location__c;
                q1.Type__c = o.Recommended_Routing__c;
                lstQ.add(q1);				
                //}
                system.debug(lstQ);
                
                insert lstQ;
                
                qline2_EstimatedLogisticsCost(q1.Id,o.Customer_Logistics_Cost__c,o.Value_of_Scrap__c);
                qline3_BuyoutPrice(q1.Id,o.Lot_Offer__c);
                qline4_CostNeutralGuarantee(q1.Id);
                qline6_Serialized_Certificate_of_DataDestruction(q1.Id);
                lstQ.clear();
                //====END -Buyout Offer (Exclude Scrap) 

                //====START -Fee Based (No Discount for Value) 
                Quote q2 =new Quote();
                q2.name = 'Fee Based (No Discount for Value)';
                //   q2.ContactId=o.Primary_Contact__c;
                q2.opportunityId = o.id;
                //   q2.Assumptions_for_Quote__c = o.Pricing_Assumptions__c;
                //   q2.ShippingName = o.Pickup_Location__c;
                q2.Type__c = o.Recommended_Routing__c;
                lstQ.add(q2);				
                //}
                system.debug(lstQ);
                
                insert lstQ;
                qline1_EstimatedLogisticsCost(q2.Id,o.Customer_Logistics_Cost__c);
                qline5_CertificateofDisposal(q2.Id);
                qline6_Serialized_Certificate_of_DataDestruction(q2.Id);
                
                lstQ.clear();
                //====START -Fee Based (No Discount for Value) 

                //====START -Cost Neutral
                if((o.Total_Gross_Profit__c+o.Value_of_Scrap__c)>o.Labor_Cost__c ){
                    Quote q3 =new Quote();
                    q3.name = 'Cost Neutral';
                    //    q3.ContactId=o.Primary_Contact__c;
                    q3.opportunityId = o.id;
                    //     q3.Assumptions_for_Quote__c = o.Pricing_Assumptions__c;
                    //     q3.ShippingName = o.Pickup_Location__c;
                    q3.Type__c = o.Recommended_Routing__c;
                    lstQ.add(q3);				
                    //}
                    system.debug(lstQ);
                    
                    insert lstQ;
                    qline4_CostNeutralGuarantee(q3.Id);
                    qline5_CertificateofDisposal(q3.Id);
                    qline6_Serialized_Certificate_of_DataDestruction(q3.Id);
                    lstQ.clear();
                //====END - Cost Neutral

                }
            }
        }
    }
    public static void qline1_EstimatedLogisticsCost(id quoteId,Decimal customerlogistics){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = customerlogistics*(-1);
        qli.Product2Id = label.Estimated_Logistics_Cost_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Estimated_Logistics_Cost_Price;
        
        insert qli;
    }
    public static void qline2_EstimatedLogisticsCost(id quoteId,Decimal customerlogi, Decimal Scrapvalue){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = (customerlogi-Scrapvalue)*(-1);
        qli.Product2Id = label.Estimated_Logistics_Cost_Exclude_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Estimated_Logistics_Cost_Exclude_Price;
        insert qli;	
        
    }
    public static void qline3_BuyoutPrice(id quoteId,Decimal lotoffer){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = lotoffer;
        qli.Product2Id = label.Buyout_Price_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Buyout_Price_Price;
        insert qli;	
        
    }
    public static void qline4_CostNeutralGuarantee(id quoteId){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = 0;
        qli.Product2Id = label.Cost_Neutral_Guarantee_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Cost_Neutral_Guarantee_Price;
        insert qli;	
        
    }
    public static void qline5_CertificateofDisposal(id quoteId){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = 0;
        qli.Product2Id = label.Certificate_of_Disposal_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Certificate_of_Disposal_Price;
        insert qli;	
        
    }
    public static void qline6_Serialized_Certificate_of_DataDestruction(id quoteId){
        QuoteLineItem qli = new QuoteLineItem();
        qli.quoteId = quoteId;
        qli.UnitPrice = 0;
        qli.Product2Id = label.Serialized_Certificate_of_Data_Destruction_Product;
        qli.Quantity = 1;
        qli.PriceBookentryid = label.Serialized_Certificate_of_Data_Destruction_Price;
        insert qli;	
        
    }
    
}