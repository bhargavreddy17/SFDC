public class Opportunity_lot_offer_summary {
    @AuraEnabled
    public static list<quote_cal_summary_wrapper_list> calculate_lot_offer(id oppid,decimal revenue_percent){
        system.debug('oppid '+oppid);
        system.debug('revenue_percent '+revenue_percent);
        list<quote_cal_summary_wrapper> list_quote_cal_summary = new list<quote_cal_summary_wrapper>();
        opportunity opp_obj = [select id
                               ,Calculate_Offer_By__c
                               ,For_New_Unit_Offer_Price_Formula__c from opportunity where id =:oppid];
        
        list<Quote_Calculation__c> quote_cal_list = [select id
                                                     ,name
                                                     ,Quantity__c
                                                     ,Unit_Value_Manual__c 
                                                     ,CategoryConfig__r.Scrap_Value__c
                                                     ,CategoryConfig__r.Assumed_Weight__c
                                                     ,CategoryConfig__r.Resale_Cost__c
                                                     ,CategoryConfig__r.fee__c
                                                     from Quote_Calculation__c where Opportunity__c =:oppid];
        system.debug('size '+quote_cal_list.size());
        quote_cal_summary_wrapper quote_cal_obj = new quote_cal_summary_wrapper();
        for(Quote_Calculation__c qot:quote_cal_list){
            
            if(opp_obj.For_New_Unit_Offer_Price_Formula__c){
                system.debug('id '+qot.id);
                system.debug('resale '+qot.CategoryConfig__r.Resale_Cost__c);
                system.debug('weight '+qot.CategoryConfig__r.Assumed_Weight__c);
                system.debug('scrap '+qot.CategoryConfig__r.Scrap_Value__c);
                if(revenue_percent != null){
                    if((qot.Unit_Value_Manual__c - (qot.CategoryConfig__r.Resale_Cost__c/2) - qot.CategoryConfig__r.Assumed_Weight__c * qot.CategoryConfig__r.Scrap_Value__c - (qot.Unit_Value_Manual__c*(revenue_percent/100)))>0){
                        if(quote_cal_obj.summary_dynamic == 0){
                            system.debug('inside dynamic');
                            quote_cal_obj.summary_dynamic = (qot.Unit_Value_Manual__c*(revenue_percent/100) -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                            system.debug('summary_dynamic 1'+quote_cal_obj.summary_dynamic);
                        }else{
                            if(quote_cal_obj.summary_dynamic != 0){
                                system.debug('inside dynamic non zero');
                                quote_cal_obj.summary_dynamic = quote_cal_obj.summary_dynamic + (qot.Unit_Value_Manual__c*(revenue_percent/100) -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                               system.debug('summary_dynamic 2'+quote_cal_obj.summary_dynamic);
                            }
                        }
                    }else{
                        quote_cal_obj.summary_dynamic = 0;
                    }    
                }
                if((qot.Unit_Value_Manual__c - (qot.CategoryConfig__r.Resale_Cost__c/2) - qot.CategoryConfig__r.Assumed_Weight__c * qot.CategoryConfig__r.Scrap_Value__c - (qot.Unit_Value_Manual__c*0.5))>0){
                    if(quote_cal_obj.summary_50 == 0){
                        system.debug('inside zero 50');
                        quote_cal_obj.summary_50 = (qot.Unit_Value_Manual__c*0.5 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                    }else{
                        if(quote_cal_obj.summary_50 != 0){
                            system.debug('inside non zero 50');
                            quote_cal_obj.summary_50 = quote_cal_obj.summary_50 + (qot.Unit_Value_Manual__c*0.5 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                        }
                    }
                }else{
                    quote_cal_obj.summary_50 = 0;
                }if((qot.Unit_Value_Manual__c - (qot.CategoryConfig__r.Resale_Cost__c/2) - qot.CategoryConfig__r.Assumed_Weight__c * qot.CategoryConfig__r.Scrap_Value__c - (qot.Unit_Value_Manual__c*0.6))>0){
                    if(quote_cal_obj.summary_60 == 0){
                        quote_cal_obj.summary_60 = (qot.Unit_Value_Manual__c*0.6 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;  
                    }else{
                        if(quote_cal_obj.summary_60 != 0){
                            system.debug('inside non zero 60');
                            quote_cal_obj.summary_60 = quote_cal_obj.summary_60 + (qot.Unit_Value_Manual__c*0.6 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                        }  
                    }
                    
                }else{
                    quote_cal_obj.summary_60 = 0;
                }if((qot.Unit_Value_Manual__c - (qot.CategoryConfig__r.Resale_Cost__c/2) - qot.CategoryConfig__r.Assumed_Weight__c * qot.CategoryConfig__r.Scrap_Value__c - (qot.Unit_Value_Manual__c*0.7))>0){
                    if(quote_cal_obj.summary_70 == 0){
                        quote_cal_obj.summary_70 = (qot.Unit_Value_Manual__c*0.7 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;  
                    }else{
                        if(quote_cal_obj.summary_70 != 0){
                            system.debug('inside non zero 70');
                            quote_cal_obj.summary_70 = quote_cal_obj.summary_70 + (qot.Unit_Value_Manual__c*0.7 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                        }  
                    }
                    
                }else{
                    quote_cal_obj.summary_70 = 0;
                }if((qot.Unit_Value_Manual__c - (qot.CategoryConfig__r.Resale_Cost__c/2) - qot.CategoryConfig__r.Assumed_Weight__c * qot.CategoryConfig__r.Scrap_Value__c - (qot.Unit_Value_Manual__c*0.75))>0){
                    if(quote_cal_obj.summary_75 == 0){
                        quote_cal_obj.summary_75 = (qot.Unit_Value_Manual__c*0.75 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;  
                    }else{
                        if(quote_cal_obj.summary_75 != 0){
                            system.debug('inside non zero 75');
                            quote_cal_obj.summary_75 = quote_cal_obj.summary_75 + (qot.Unit_Value_Manual__c*0.75 -qot.CategoryConfig__r.fee__c)*qot.Quantity__c;
                        }
                    }
                }else{
                    quote_cal_obj.summary_75 = 0;
                }
                
            }
            
        }
        list_quote_cal_summary.add(quote_cal_obj);
        list<quote_cal_summary_wrapper_list> summary_list = new list<quote_cal_summary_wrapper_list>();
        for(quote_cal_summary_wrapper qot:list_quote_cal_summary){
            quote_cal_summary_wrapper_list wrapper_summary_obj1 = new quote_cal_summary_wrapper_list();
            wrapper_summary_obj1.Rev_share = '50 %';
            wrapper_summary_obj1.lot_offer = qot.summary_50;
            wrapper_summary_obj1.summary_dynamic = qot.summary_dynamic;
            quote_cal_summary_wrapper_list wrapper_summary_obj2 = new quote_cal_summary_wrapper_list();
            wrapper_summary_obj2.Rev_share = '60 %';
            wrapper_summary_obj2.lot_offer = qot.summary_60;
            quote_cal_summary_wrapper_list wrapper_summary_obj3 = new quote_cal_summary_wrapper_list();
            wrapper_summary_obj3.Rev_share = '70 %';
            wrapper_summary_obj3.lot_offer = qot.summary_70;
            quote_cal_summary_wrapper_list wrapper_summary_obj4 = new quote_cal_summary_wrapper_list();
            wrapper_summary_obj4.Rev_share = '75 %';
            wrapper_summary_obj4.lot_offer = qot.summary_75;
            
    //        quote_cal_summary_wrapper_list wrapper_summary_obj5 = new quote_cal_summary_wrapper_list();
            
            summary_list.add(wrapper_summary_obj1);
            summary_list.add(wrapper_summary_obj2);
            summary_list.add(wrapper_summary_obj3);
            summary_list.add(wrapper_summary_obj4);
    //        summary_list.add(wrapper_summary_obj5);
        }
        system.debug('summary list '+list_quote_cal_summary);
        return summary_list;
        
    }
    public class quote_cal_summary_wrapper{
        @AuraEnabled public decimal summary_50 = 0;
        @AuraEnabled public decimal summary_60 = 0;
        @AuraEnabled public decimal summary_70 = 0;
        @AuraEnabled public decimal summary_75 = 0;
        @AuraEnabled public decimal summary_dynamic = 0;
    }
    public class quote_cal_summary_wrapper_list{
        @AuraEnabled public string Rev_share;
        @AuraEnabled public decimal lot_offer = 0;
        @AuraEnabled public decimal summary_dynamic = 0;
        
    }
}