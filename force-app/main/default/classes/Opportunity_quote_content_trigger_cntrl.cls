public class Opportunity_quote_content_trigger_cntrl {
    
    public static void integration_send_quote_on_update(list<Opportunity_Quote_Content__c> new_list_quote, map<id,Opportunity_Quote_Content__c>old_map_quote){
        
        set<Id> set_of_Opportunity_id=new set<Id>();
        
        set<Id> quotetoSendIdonFirst= new set<Id>();
        set<Id> quotetoSendIdonSecond= new set<Id>();
        
        
        for(Opportunity_Quote_Content__c opq: new_list_quote){
            
            set_of_Opportunity_id.add(opq.opportunity__c);
        }
        
        list<Opportunity_Quote_Content__c> listofQouteDoc=[Select id,Opportunity__c from Opportunity_Quote_Content__c where opportunity__c in: set_of_Opportunity_id];
        map<Id,list<Opportunity_Quote_Content__c>> mapofQoute= new map<Id,list<Opportunity_Quote_Content__c>>();
        map<id,opportunity> map_of_opportunity = new map<id,opportunity>([select id,Primary_Contact__c from opportunity where id in:set_of_Opportunity_id]);
        
        for(Opportunity_Quote_Content__c qc: listofQouteDoc){
            if(mapofQoute.containskey(qc.Opportunity__c)){
                list<Opportunity_Quote_Content__c> toadd= mapofQoute.get(qc.Opportunity__c);
                toadd.add(qc);
                mapofQoute.put(qc.Opportunity__c,toadd);
            }else{
                list<Opportunity_Quote_Content__c> toadd= new list<Opportunity_Quote_Content__c>();
                toadd.add(qc);
                mapofQoute.put(qc.Opportunity__c,toadd);
            }
        }
        
        for(Opportunity_Quote_Content__c qq: new_list_quote){
            
            if(qq.Push_To_Portal__c== True  && qq.Push_To_Portal__c != old_map_quote.get(qq.id).Push_To_Portal__c ){
                if(mapofQoute.containsKey(qq.Opportunity__c)== false){
                    qq.adderror('No Quote PDF is generated yet');
                }else if(map_of_opportunity.get(qq.opportunity__c).Primary_Contact__c == null){
                    qq.adderror('Please add Contact before pushing to Portal');
                }else{
                    quotetoSendIdonFirst.add(qq.Opportunity__c);
                }
                
            }else if(qq.Push_To_Portal__c== True){
                quotetoSendIdonSecond.add(qq.Opportunity__c);
            }
        }
        if(quotetoSendIdonFirst.size()> 0){
            Opportunity_quote_integration.sendQoute(quotetoSendIdonFirst,true);
        }if(quotetoSendIdonSecond.size() > 0){
            Opportunity_quote_integration.sendQoute(quotetoSendIdonSecond,false);
        }
        
    }
    
    public static void integration_send_quote_on_insert(list<Opportunity_Quote_Content__c> new_list_quote){
        
        set<Id> set_of_Opportunity_id=new set<Id>();
        
        set<Id> quotetoSendIdonFirst= new set<Id>();
        set<Id> quotetoSendIdonSecond= new set<Id>();
        
        
        for(Opportunity_Quote_Content__c opq: new_list_quote){
            
            set_of_Opportunity_id.add(opq.opportunity__c);
        }
          system.debug('set_of_Opportunity_id '+set_of_Opportunity_id);
        
        list<Opportunity_Quote_Content__c> listofQouteDoc=[Select id,Opportunity__c from Opportunity_Quote_Content__c where opportunity__c in: set_of_Opportunity_id];
        map<Id,list<Opportunity_Quote_Content__c>> mapofQoute= new map<Id,list<Opportunity_Quote_Content__c>>();
        map<id,opportunity> map_of_opportunity = new map<id,opportunity>([select id,Primary_Contact__c from opportunity where id in:set_of_Opportunity_id]);
        system.debug('map_of_opportunity '+map_of_opportunity);
        
        for(Opportunity_Quote_Content__c qc: listofQouteDoc){
            if(mapofQoute.containskey(qc.Opportunity__c)){
                list<Opportunity_Quote_Content__c> toadd= mapofQoute.get(qc.Opportunity__c);
                toadd.add(qc);
                mapofQoute.put(qc.Opportunity__c,toadd);
            }else{
                list<Opportunity_Quote_Content__c> toadd= new list<Opportunity_Quote_Content__c>();
                toadd.add(qc);
                mapofQoute.put(qc.Opportunity__c,toadd);
            }
        }
        
        for(Opportunity_Quote_Content__c qq: new_list_quote){
            
            if(qq.Push_To_Portal__c== True){
                if(mapofQoute.containsKey(qq.Opportunity__c)== false){
                    qq.adderror('No Quote PDF is generated yet');
                }else if(map_of_opportunity.get(qq.opportunity__c).Primary_Contact__c == null){
                    qq.adderror('Please add Contact before pushing to Portal');
                }else{
                    quotetoSendIdonFirst.add(qq.Opportunity__c);
                }
                
            }else if(qq.Push_To_Portal__c== True){
                quotetoSendIdonSecond.add(qq.Opportunity__c);
            }
        }
        if(quotetoSendIdonFirst.size()> 0){
            Opportunity_quote_integration.sendQoute(quotetoSendIdonFirst,true);
        }if(quotetoSendIdonSecond.size() > 0){
            Opportunity_quote_integration.sendQoute(quotetoSendIdonSecond,false);
        }
        
    }
    public static void update_push_to_portal_insert(list<Opportunity_Quote_Content__c> new_list_opportunity_quote){
        
        set<id> set_of_opp_quote = new set<id>();
        set<id> set_of_opportunity = new set<id>();
        list<Opportunity_Quote_Content__c> updated_list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        list<Opportunity_Quote_Content__c> list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        for(Opportunity_Quote_Content__c opq:new_list_opportunity_quote){
            if(opq.Push_To_Portal__c== True){
                set_of_opportunity.add(opq.Opportunity__c);
                set_of_opp_quote.add(opq.Id);
            }
        }
        if(!set_of_opportunity.isEmpty()){
            list_of_opp_quote =[Select id,name 
                                from Opportunity_Quote_Content__c 
                                where opportunity__c in: set_of_opportunity
                                AND id not in :set_of_opp_quote
                               AND Push_To_Portal__c = true];  
        }
        system.debug('list_of_opp_quote '+list_of_opp_quote);        
        if(!list_of_opp_quote.isEmpty()){
            for(Opportunity_Quote_Content__c oppq:list_of_opp_quote){
                Opportunity_Quote_Content__c opq_obj = new Opportunity_Quote_Content__c();
                opq_obj.Push_To_Portal__c = false;
                opq_obj.id = oppq.id;
                updated_list_of_opp_quote.add(opq_obj);
            }  
        }     
        if(!updated_list_of_opp_quote.isEmpty()){
            update updated_list_of_opp_quote;
        }  
    }
    
    public static void update_push_to_portal(list<Opportunity_Quote_Content__c> new_list_opportunity_quote, map<id,Opportunity_Quote_Content__c>old_map_opportunity_quote){
        
        set<id> set_of_opp_quote = new set<id>();
        set<id> set_of_opportunity = new set<id>();
        list<Opportunity_Quote_Content__c> updated_list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        list<Opportunity_Quote_Content__c> list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        for(Opportunity_Quote_Content__c opq:new_list_opportunity_quote){
            if(opq.Push_To_Portal__c== True  && opq.Push_To_Portal__c != old_map_opportunity_quote.get(opq.id).Push_To_Portal__c ){
                set_of_opportunity.add(opq.Opportunity__c);
                set_of_opp_quote.add(opq.Id);
            }
        }
        if(!set_of_opportunity.isEmpty()){
            list_of_opp_quote =[Select id,name 
                                from Opportunity_Quote_Content__c 
                                where opportunity__c in: set_of_opportunity
                                AND id not in :set_of_opp_quote
                               AND Push_To_Portal__c = true];  
        }
        system.debug('list_of_opp_quote '+list_of_opp_quote);        
        if(!list_of_opp_quote.isEmpty()){
            for(Opportunity_Quote_Content__c oppq:list_of_opp_quote){
                Opportunity_Quote_Content__c opq_obj = new Opportunity_Quote_Content__c();
                opq_obj.Push_To_Portal__c = false;
                opq_obj.id = oppq.id;
                updated_list_of_opp_quote.add(opq_obj);
            }  
        }     
        if(!updated_list_of_opp_quote.isEmpty()){
            update updated_list_of_opp_quote;
        }   
    }
    
    public static void update_Active_PDF_insert(list<Opportunity_Quote_Content__c> new_list_opportunity_quote){
        
        set<id> set_of_opp_quote = new set<id>();
        set<id> set_of_opportunity = new set<id>();
        list<Opportunity_Quote_Content__c> updated_list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        list<Opportunity_Quote_Content__c> list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        for(Opportunity_Quote_Content__c opq:new_list_opportunity_quote){
            if(opq.Active__c== True){
                set_of_opportunity.add(opq.Opportunity__c);
                set_of_opp_quote.add(opq.Id);
            }
        }
        if(!set_of_opportunity.isEmpty()){
            list_of_opp_quote =[Select id,name 
                                from Opportunity_Quote_Content__c 
                                where opportunity__c in: set_of_opportunity
                                AND id not in :set_of_opp_quote
                               AND Active__c = true];  
        }
        system.debug('list_of_opp_quote '+list_of_opp_quote);        
        if(!list_of_opp_quote.isEmpty()){
            for(Opportunity_Quote_Content__c oppq:list_of_opp_quote){
                Opportunity_Quote_Content__c opq_obj = new Opportunity_Quote_Content__c();
                opq_obj.Active__c = false;
                opq_obj.id = oppq.id;
                updated_list_of_opp_quote.add(opq_obj);
            }  
        }     
        if(!updated_list_of_opp_quote.isEmpty()){
            update updated_list_of_opp_quote;
        }  
    }
    
    public static void update_Active_pdf(list<Opportunity_Quote_Content__c> new_list_opportunity_quote, map<id,Opportunity_Quote_Content__c>old_map_opportunity_quote){
        
        set<id> set_of_opp_quote = new set<id>();
        set<id> set_of_opportunity = new set<id>();
        list<Opportunity_Quote_Content__c> updated_list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        list<Opportunity_Quote_Content__c> list_of_opp_quote = new list<Opportunity_Quote_Content__c>();
        for(Opportunity_Quote_Content__c opq:new_list_opportunity_quote){
            if(opq.Active__c== True  && opq.Active__c != old_map_opportunity_quote.get(opq.id).Active__c ){
                set_of_opportunity.add(opq.Opportunity__c);
                set_of_opp_quote.add(opq.Id);
            }
        }
        if(!set_of_opportunity.isEmpty()){
            list_of_opp_quote =[Select id,name 
                                from Opportunity_Quote_Content__c 
                                where opportunity__c in: set_of_opportunity
                                AND id not in :set_of_opp_quote
                               AND Active__c = true];  
        }
        system.debug('list_of_opp_quote '+list_of_opp_quote);        
        if(!list_of_opp_quote.isEmpty()){
            for(Opportunity_Quote_Content__c oppq:list_of_opp_quote){
                Opportunity_Quote_Content__c opq_obj = new Opportunity_Quote_Content__c();
                opq_obj.Active__c = false;
                opq_obj.id = oppq.id;
                updated_list_of_opp_quote.add(opq_obj);
            }  
        }     
        if(!updated_list_of_opp_quote.isEmpty()){
            update updated_list_of_opp_quote;
        }   
    }    
}