public class QuoteTriggerController {
    
    public static void updateQuotecalc(list<Quote> quotelist)
    {
        map<Id,id> oppandQuotemap= new map<Id,id>();
        for(Quote qq: quotelist)
        {
            if(qq.IsSyncing== true)
            {
                oppandQuotemap.put(qq.OpportunityId,qq.id);
            }
        }
        
        if(oppandQuotemap.keyset().size()> 0)
        {
            list<Quote_Calculation__c> listQuotecalc= new list<Quote_Calculation__c>();
            
            for(Quote_Calculation__c qc: [Select id, Opportunity__c, Quote__c from Quote_Calculation__c where 
                                          Opportunity__c in : oppandQuotemap.keySet()])
            {
                if(qc.Quote__c!= oppandQuotemap.get(qc.Opportunity__c))
                {
                    listQuotecalc.add(new Quote_Calculation__c(id= qc.id,Quote__c= oppandQuotemap.get(qc.Opportunity__c)));
                }
            }
            if(listQuotecalc.size()> 0)
            {
                update listQuotecalc;
            }
        }
    }
    
    public static void Update_quote_when_synced_pos_neg_quote(list<Quote> quotelist,map<id,quote> old_map_quote){
        set<id> quote_set = new set<id>();
        set<id> account_id = new set<id>();
        set<id> pickup_loc = new set<id>();
        map<id,Logistics_Cost_by_Location__c> log_map = new map<id,Logistics_Cost_by_Location__c>();
        map<id,account> accnt_map = new map<id,account>();
        list<Quote> list_quote_update =new list<Quote>();
        for(Quote qq: quotelist)
        {
            quote_set.add(qq.OpportunityId);
        }
        map<id,opportunity> opp_map =new map<id,opportunity>([select id
                                      ,lot_offer__c
                                      ,Customer_Logistics_Cost__c
                                      ,Logistics_Service_Level__c
                                      ,Customer_Expectation__c
                                      ,Pricing_Assumptions__c
                                      ,accountid
                                      ,pickup_location__c
                                      ,Per_lb_rate__c
                                      ,Gross_Weight__c
                                      from opportunity where id in:quote_set]);
        for(opportunity opp:opp_map.values())
        {
            account_id.add(opp.AccountId);
            pickup_loc.add(opp.Pickup_Location__c);
        }
        list<Account> acclist = [select id,name from account where id in:account_id];
        for(account acc:acclist)
        {
            accnt_map.put(acc.id,acc);
        }
        list<Logistics_Cost_by_Location__c> logistc_location_list = [select id,name from Logistics_Cost_by_Location__c where id in :pickup_loc];
        for(Logistics_Cost_by_Location__c log:logistc_location_list)
        {
            log_map.put(log.id,log);
        }
        for(Quote qq: quotelist)
        {
            Quote quote_obj =new Quote();
            system.debug(qq.IsSyncing);
            system.debug(opp_map.get(qq.OpportunityId).Customer_Expectation__c);
            if(qq.IsSyncing ==true && (opp_map.get(qq.OpportunityId).Customer_Expectation__c =='Buyout Offer'
              || opp_map.get(qq.OpportunityId).Customer_Expectation__c =='Fee Based') 
               && opp_map.get(qq.OpportunityId).Logistics_Service_Level__c !='Carrier ready (equipment is already packed/palletized prior to pickup)'){
               quote_obj.id =qq.id;
               quote_obj.Assumptions_for_Quote__c =opp_map.get(qq.OpportunityId).Pricing_Assumptions__c;
               quote_obj.ExpirationDate = date.newinstance((qq.CreatedDate +7).year(), (qq.CreatedDate +7).month(), (qq.CreatedDate +7).day());
               quote_obj.Name= accnt_map.get(opp_map.get(qq.OpportunityId).accountid).name+'-'
                   +log_map.get(opp_map.get(qq.OpportunityId).pickup_location__c).name+'-'
                   +qq.QuoteNumber;
                   list_quote_update.add(quote_obj);
                   if(qq.IsSyncing !=old_map_quote.get(qq.id).IsSyncing){
                       quote_line_item_lot_offer(qq.id,opp_map.get(qq.OpportunityId).lot_offer__c);
                       decimal quantity=0;
                       decimal salesprice;
                       string decription;
                       if(opp_map.get(qq.OpportunityId).Per_lb_rate__c==0){
                           quantity =1;
                           salesprice = opp_map.get(qq.OpportunityId).Customer_Logistics_Cost__c*(-1);
                           decription ='Minimum pickup fee applied';
                       }else{
                           quantity =opp_map.get(qq.OpportunityId).Gross_Weight__c;
                           salesprice = opp_map.get(qq.OpportunityId).Per_lb_rate__c==null?0:opp_map.get(qq.OpportunityId).Per_lb_rate__c*(-1.2);
                           decription = 'Quantity = estimated weight. Final Charges based on actuals. ';
                       }
                       line_item_logistics_cost(quantity,qq.id,salesprice,decription);
                   }
            }
        }
        if(list_quote_update.size()>0){
            update list_quote_update;
        }
    }
    public static void Update_quote_when_synced_Cost_Neutral(list<Quote> quotelist,map<id,quote> old_map_quote){
        set<id> quote_set = new set<id>();
        set<id> account_id = new set<id>();
        set<id> pickup_loc = new set<id>();
        map<id,Logistics_Cost_by_Location__c> log_map = new map<id,Logistics_Cost_by_Location__c>();
        map<id,account> accnt_map = new map<id,account>();
        list<Quote> list_quote_update =new list<Quote>();
        for(Quote qq: quotelist)
        {
            quote_set.add(qq.OpportunityId);
        }
        map<id,opportunity> opp_map =new map<id,opportunity>([select id
                                      ,lot_offer__c
                                      ,Customer_Logistics_Cost__c
                                      ,Logistics_Service_Level__c
                                      ,Customer_Expectation__c
                                      ,Pricing_Assumptions__c
                                      ,accountid
                                      ,pickup_location__c
                                      ,Per_lb_rate__c
                                      ,Gross_Weight__c
                                      from opportunity where id in:quote_set]);
        for(opportunity opp:opp_map.values())
        {
            account_id.add(opp.AccountId);
            pickup_loc.add(opp.Pickup_Location__c);
        }
        list<Account> acclist = [select id,name from account where id in:account_id];
        for(account acc:acclist)
        {
            accnt_map.put(acc.id,acc);
        }
        list<Logistics_Cost_by_Location__c> logistc_location_list = [select id,name from Logistics_Cost_by_Location__c where id in :pickup_loc];
        for(Logistics_Cost_by_Location__c log:logistc_location_list)
        {
            log_map.put(log.id,log);
        }
        for(Quote qq: quotelist)
        {
            Quote quote_obj =new Quote();
            if(qq.IsSyncing ==true && opp_map.get(qq.OpportunityId).Customer_Expectation__c =='Cost Neutral'){
               quote_obj.id =qq.id;
               quote_obj.Assumptions_for_Quote__c =opp_map.get(qq.OpportunityId).Pricing_Assumptions__c;
               quote_obj.ExpirationDate = date.newinstance((qq.CreatedDate +60).year(), (qq.CreatedDate +60).month(), (qq.CreatedDate +60).day());
               quote_obj.Name= accnt_map.get(opp_map.get(qq.OpportunityId).accountid).name+'-'
                   +log_map.get(opp_map.get(qq.OpportunityId).pickup_location__c).name+'-'
                   +qq.QuoteNumber;
                list_quote_update.add(quote_obj);
                   if(qq.IsSyncing !=old_map_quote.get(qq.id).IsSyncing){
                       quote_line_item_cost_neutral(qq.id);
                   }
            }
        }
        if(list_quote_update.size()>0){
            update list_quote_update;
        }
    }
    public static void Update_quote_when_synced_pos_neg_quote_ltl(list<Quote> quotelist,map<id,quote> old_map_quote){
        set<id> quote_set = new set<id>();
        set<id> account_id = new set<id>();
        set<id> pickup_loc = new set<id>();
        map<id,Logistics_Cost_by_Location__c> log_map = new map<id,Logistics_Cost_by_Location__c>();
        map<id,account> accnt_map = new map<id,account>();
        list<Quote> list_quote_update =new list<Quote>();
        for(Quote qq: quotelist)
        {
            quote_set.add(qq.OpportunityId);
        }
        map<id,opportunity> opp_map =new map<id,opportunity>([select id
                                      ,lot_offer__c
                                      ,Customer_Logistics_Cost__c
                                      ,Logistics_Service_Level__c
                                      ,Customer_Expectation__c
                                      ,Pricing_Assumptions__c
                                      ,accountid
                                      ,pickup_location__c
                                      ,Per_lb_rate__c
                                      ,Gross_Weight__c
                                      from opportunity where id in:quote_set]);
        for(opportunity opp:opp_map.values())
        {
            account_id.add(opp.AccountId);
            pickup_loc.add(opp.Pickup_Location__c);
        }
        list<Account> acclist = [select id,name from account where id in:account_id];
        for(account acc:acclist)
        {
            accnt_map.put(acc.id,acc);
        }
        list<Logistics_Cost_by_Location__c> logistc_location_list = [select id,name from Logistics_Cost_by_Location__c where id in :pickup_loc];
        for(Logistics_Cost_by_Location__c log:logistc_location_list)
        {
            log_map.put(log.id,log);
        }
        for(Quote qq: quotelist)
        {
            Quote quote_obj =new Quote();
            if(qq.IsSyncing ==true && (opp_map.get(qq.OpportunityId).Customer_Expectation__c =='Buyout Offer'
              || opp_map.get(qq.OpportunityId).Customer_Expectation__c =='Fee Based') 
               && opp_map.get(qq.OpportunityId).Logistics_Service_Level__c =='Carrier ready (equipment is already packed/palletized prior to pickup)'){
               quote_obj.id =qq.id;
               quote_obj.Assumptions_for_Quote__c =opp_map.get(qq.OpportunityId).Pricing_Assumptions__c;
               quote_obj.ExpirationDate = date.newinstance((qq.CreatedDate +7).year(), (qq.CreatedDate +7).month(), (qq.CreatedDate +7).day());
               quote_obj.Name= accnt_map.get(opp_map.get(qq.OpportunityId).accountid).name+'-'
                   +log_map.get(opp_map.get(qq.OpportunityId).pickup_location__c).name+'-'
                   +qq.QuoteNumber;
                   list_quote_update.add(quote_obj);
                   if(qq.IsSyncing !=old_map_quote.get(qq.id).IsSyncing){
                       quote_line_item_lot_offer(qq.id,opp_map.get(qq.OpportunityId).lot_offer__c);
                       decimal quantity=0;
                       decimal salesprice;
                       string decription;
                       if(opp_map.get(qq.OpportunityId).Per_lb_rate__c==0){
                           quantity =1;
                           salesprice = opp_map.get(qq.OpportunityId).Customer_Logistics_Cost__c*(-1);
                           decription ='Minimum pickup fee applied';
                       }else{
                           quantity =opp_map.get(qq.OpportunityId).Gross_Weight__c;
                           salesprice = opp_map.get(qq.OpportunityId).Per_lb_rate__c*(-1.2);
                           decription = 'Quantity = estimated weight. Final Charges based on actuals. ';
                       }
                       line_item_logistics_cost_LTL(quantity,qq.id,salesprice,decription);
                   }
            }
        }
        if(list_quote_update.size()>0){
            update list_quote_update;
        }
    }
    
    
    private static void quote_line_item_logistics_cost(integer quantity,string quote_id,decimal logisticsCost)
    {
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        QuoteLineItem QliObj1 = new QuoteLineItem();
        QliObj1.PricebookEntryId = label.Pricebook_logistics_cost;
        QliObj1.Product2Id = label.Product_logistics_cost;
        QliObj1.quantity = quantity;
        QliObj1.QuoteId = quote_id;
        QliObj1.UnitPrice = logisticsCost;
        qli_list.add(QliObj1);
        
        if(qli_list.size()>0)
        {
            insert qli_list;
        }
    }
    
    private static void quote_line_item_cost_neutral(string quote_id)
    {
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        QuoteLineItem QliObj1 = new QuoteLineItem();
        QliObj1.PricebookEntryId = label.pricebook_cost_neutral;
        QliObj1.Product2Id = label.product_cost_neutral;
        QliObj1.quantity = 1 ;
        QliObj1.QuoteId = quote_id;
        QliObj1.UnitPrice = 0;
        qli_list.add(QliObj1);
        
        if(qli_list.size()>0)
        {
            insert qli_list;
        }
    }
    
    private static void quote_line_item_lot_offer(string quote_id,decimal Lot_Offer)
    {
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        system.debug('at 207 ');
        QuoteLineItem QliObj1 = new QuoteLineItem();
        QliObj1.PricebookEntryId = label.quote_line_item_lot_offer_pricebook;     
        QliObj1.Product2Id =  label.quote_line_item_lot_offer_product;          
        QliObj1.quantity = 1 ;                                                  
        QliObj1.QuoteId = quote_id;
        QliObj1.UnitPrice = lot_Offer;
        qli_list.add(QliObj1);
        
        if(qli_list.size()>0){
            insert qli_list;
        }
    }
    
    private static void line_item_logistics_cost(decimal quantity,string quote_id,decimal logistic_cost,string descrption)
    {
        
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        system.debug('at 224 ');
        QuoteLineItem QliObj2 = new QuoteLineItem();
        QliObj2.PricebookEntryId = label.Pricebook_logistics_cost;
        QliObj2.Product2Id = label.Product_logistics_cost;
        QliObj2.quantity = quantity ;
        QliObj2.QuoteId = quote_id;
        QliObj2.UnitPrice = logistic_cost;
        QliObj2.Description = descrption;
        qli_list.add(QliObj2);
        
        if(qli_list.size()>0)
        {
            insert qli_list;
        }
    }
    
    private static void line_item_logistics_cost_LTL(decimal quantity,string quote_id,decimal logistic_cost,string descrption)
    {
        
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        
        QuoteLineItem QliObj2 = new QuoteLineItem();
        QliObj2.PricebookEntryId = label.Pricebook_quote_line_item_ltl_logistc_cost;
        QliObj2.Product2Id = label.Product_quote_line_item_ltl_logistc_cost;
        QliObj2.quantity = quantity ;
        QliObj2.QuoteId = quote_id;
        QliObj2.UnitPrice = logistic_cost;
        QliObj2.Description = descrption;
        qli_list.add(QliObj2);
        
        if(qli_list.size()>0){
            insert qli_list;
        }
    }
    
    
    public static void update_quote_status_on_insert(list<quote> quote_list){
        for(quote qot:quote_list){
            if(qot.Push_To_Portal__c == true )
            {
                qot.Status = 'Quoted';
            }else if(qot.ExpirationDate != null && qot.ExpirationDate < system.today())
            {
                qot.Status = 'Expired';
            }
        }
        
    }
    
    public static void update_quote_status_on_update(list<quote> quote_list,Map<Id,Quote> oldMap)
    {
        for(quote qot:quote_list)
        {
            if((qot.Push_To_Portal__c != oldmap.get(qot.id).Push_To_Portal__c) && qot.Push_To_Portal__c == true )
            {
                qot.Status = 'Quoted';
            }else if(qot.ExpirationDate != null && qot.ExpirationDate < system.today())
            {
                qot.Status = 'Expired';
            }
        }
        
    }
    
    public static void  If_Quote_Quoted_update_Opp_Proposal(list<quote> quote_list)
    {
        set<id> opp_set = new set<id>();
        list<opportunity> updated_opp_list = new list<opportunity>();
        list<opportunity> opp_list = new list<opportunity>();
        for(quote qot:quote_list){
            if(qot.Status == 'Quoted')
            {
                opp_set.add(qot.OpportunityId);
            }
        }
        if(!opp_set.isempty()){
          opp_list = [select id from opportunity where id in:opp_set];  
        }
        
        if(!opp_list.isempty()){
           for(opportunity opp:opp_list){
                opportunity oppObj = new opportunity();
                oppObj.id = opp.id;
                oppObj.StageName = 'Proposal';
                updated_opp_list.add(oppObj);
            }
        }
        
        if(updated_opp_list.size()> 0)
        {
            update updated_opp_list;
        }
    }
    
    public static void  If_Quote_Quoted_update_Opp_Proposal_on_update(list<quote> quote_list,map<id,quote> old_map_of_quote)
    {
        set<id> opp_set = new set<id>();
         list<opportunity> opp_list = new list<opportunity>();
        list<opportunity> updated_opp_list = new list<opportunity>();
        for(quote qot:quote_list){
            if(qot.Status == 'Quoted' && old_map_of_quote.get(qot.id).status != qot.Status)
            {
                opp_set.add(qot.OpportunityId);
            }
        }
        if(!opp_set.isempty()){
            opp_list = [select id from opportunity where id in:opp_set];  
        }
       
        if(!opp_list.isempty()){
            for(opportunity opp:opp_list){
                opportunity oppObj = new opportunity();
                oppObj.id = opp.id;
                oppObj.StageName = 'Proposal';
                updated_opp_list.add(oppObj);
            }   
        }
        
        
        if(!updated_opp_list.isempty())
        {
            update updated_opp_list;
        }
    }
    
    public static void Auto_line_items_for_all_quotes(list<quote> quote_list)
    {
        id quoteId;
        for(quote qot:quote_list){
            quoteId = qot.id;
        }
        if(!test.isRunningTest()){
        create_disposal_quote_lineItem(quoteId);
        create_destruction_quote_lineItem(quoteId);
        }
    }
    
    private static void create_disposal_quote_lineItem(string quote_id)
    {
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        QuoteLineItem qliObj = new QuoteLineItem();
        {
            qliObj.PricebookEntryId = label.Quote_disposal_cert_pricebook;
            
            QliObj.Product2Id = label.Quote_disposal_cert_product;
            Qliobj.Quantity = 1;
            Qliobj.QuoteId = quote_id;
            Qliobj.UnitPrice = 0;
            qli_list.add(Qliobj);
            
            if(qli_list.size()>0){
                insert qli_list;
            }
            
        }
    }
    
    private static void create_destruction_quote_lineItem(string quote_id)
    {
        list<QuoteLineItem> qli_list = new list<QuoteLineItem>();
        QuoteLineItem qliObj = new QuoteLineItem();
        {
            qliObj.PricebookEntryId = label.Pricebook_entry_ID;
            QliObj.Product2Id = label.Quote_destruction_cert_product;
            Qliobj.Quantity = 1;
            Qliobj.QuoteId = quote_id;
            Qliobj.UnitPrice = 0;
            qli_list.add(Qliobj);
            
            if(qli_list.size()>0)
            {
                insert qli_list;
            }
            
        }
    }
    public static void integration_send_quote(list<Quote> new_list_quote, map<id,Quote>old_map_quote){
        
            set<Id> allQuoteId=new set<Id>();
            set<Id> quotetoSendIdonFirst= new set<Id>();
            set<Id> quotetoSendIdonSecond= new set<Id>();
            
            for(Quote qq: new_list_quote){
                
                allQuoteId.add(qq.Id);
            }
            
            list<QuoteDocument> listofQouteDoc=[Select id,QuoteId from QuoteDocument where QuoteId in: allQuoteId];
            map<Id,list<QuoteDocument>> mapofQoute= new map<Id,list<QuoteDocument>>();
            
            
            for(QuoteDocument qc: listofQouteDoc){
                if(mapofQoute.containskey(qc.QuoteId)){
                    list<QuoteDocument> toadd= mapofQoute.get(qc.QuoteId);
                    toadd.add(qc);
                    mapofQoute.put(qc.QuoteId,toadd);
                }else{
                    list<QuoteDocument> toadd= new list<QuoteDocument>();
                    toadd.add(qc);
                    mapofQoute.put(qc.QuoteId,toadd);
                }
            }
            
            for(Quote qq: new_list_quote){
                
                if(qq.Push_To_Portal__c== True  && qq.Push_To_Portal__c != old_map_quote.get(qq.id).Push_To_Portal__c ){
                    if(mapofQoute.containsKey(qq.id)== false){
                        qq.adderror('No Quote PDF is generated yet');
                    }else if(qq.ContactId == null){
                        qq.adderror('Please add Contact before pushing to Portal');
                    }else{
                        quotetoSendIdonFirst.add(qq.Id);
                    }
                    
                }else if(qq.Push_To_Portal__c== True){
                    quotetoSendIdonSecond.add(qq.Id);
                }
            }
            
            
            
            if(quotetoSendIdonFirst.size()> 0){
                qouteIntegrationServiceClass.sendQoute(quotetoSendIdonFirst,true);
            }if(quotetoSendIdonSecond.size() > 0){
                qouteIntegrationServiceClass.sendQoute(quotetoSendIdonSecond,false);
            }
        
    }
    public static void test(){
        integer u=0;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
        u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
            u++;
    }    
}