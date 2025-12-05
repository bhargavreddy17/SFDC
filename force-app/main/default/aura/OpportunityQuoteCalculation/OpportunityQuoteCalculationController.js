({
    doInit: function(component, event, helper) { 
        
    },
    
    
    handleOnload : function(component, event, helper) {
        var parentId = component.get("v.parentId");
    },
    
    handleOnChangeUnitValue:function(component, event, helper){
        //var intUnitValue = event.getParam('value');
        var mycmp = component.find('Unit_Value_Manual__c');
        var intUnitValue = mycmp.get("v.value");
        //var intUnitValue = component.get('v.Unit_Value_Manual__c');
        //alert(intUnitValue);
        var currMaxPrice = component.get('v.MaxQuoteHistory');
        var currAvgPrice = component.get('v.AvgQuoteHistory');
        var currMinPrice = component.get('v.MinQuoteHistory');
        
        //alert(intAvgPrice);
        if(intUnitValue == currMaxPrice || intUnitValue == currAvgPrice || intUnitValue == currMinPrice ){
            //compnent.set('v.ValueConsiderForPriceHistory__c',true);
            component.find("ConsiderForPriceHistory__c").set("v.value", false);
            
            
        } else {
            component.find("ConsiderForPriceHistory__c").set("v.value", true);
            
        }
        
        
    },
    
    handleOnChangeMasterItem:function(component, event, helper) {
        var varMasterItemId = event.getParam('value');
        var MasterItemId = String(varMasterItemId);
        var action = component.get("c.getMasterItemPriceHistory");
        
        action.setParams({
            MasterItemId : MasterItemId
        });
        action.setCallback(this,function(response){
            var state=response.getState();
            var PriceHistory = response.getReturnValue();
            
            if(state=="SUCCESS"){
                component.set('v.MaxQuoteHistory',PriceHistory[0].QuoteHistoryMaxPrice__c);
                component.set('v.AvgQuoteHistory',PriceHistory[0].QuoteHistoryAvgPrice__c);
                component.set('v.MinQuoteHistory',PriceHistory[0].QuoteHistoryMinPrice__c);
                
                component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                component.find("QuoteHistory").set("v.value",
                                                   "Cnt-" + PriceHistory[0].QuoteHistoryCount__c
                                                   +" | Avg-"+PriceHistory[0].QuoteHistoryAvgPrice__c
                                                   +" | Max-"+PriceHistory[0].QuoteHistoryMaxPrice__c
                                                   +" | Min-"+PriceHistory[0].QuoteHistoryMinPrice__c);
                
                component.find("SalesHistory").set("v.value",
                                                   "Cnt-" + PriceHistory[0].SO_COUNT_Price__c 
                                                   +" | Avg-"+PriceHistory[0].SO_AVG_Price__c
                                                   +" | Max-"+PriceHistory[0].SO_MAX_Price__c
                                                   +" | Min-"+PriceHistory[0].SO_MIN_Price__c);
                
                //component.find("Unit_Value_Manual__c").set("v.fieldName","Unit_Value_Manual__c");
                //component.find("Unit_Value_Manual__c").set("v.value",PriceHistory[0].QuoteHistoryAvgPrice__c);
                component.find("ConsiderForPriceHistory__c").set("v.value", false);
                
            }else{
                component.set('v.MaxQuoteHistory',0);
                component.set('v.AvgQuoteHistory',0);
                component.set('v.MinQuoteHistory',0);
                
                component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                component.find("QuoteHistory").set("v.value",
                                                   "Cnt-0"
                                                   +" | Avg-0"
                                                   +" | Max-0"
                                                   +" | Min-0");
                
                component.find("SalesHistory").set("v.value",
                                                   "Cnt-0"
                                                   +" | Avg-0"
                                                   +" | Max-0"
                                                   +" | Min-0");
                
                //component.find("Unit_Value_Manual__c").set("v.fieldName","Unit_Value_Manual__c");
                //component.find("Unit_Value_Manual__c").set("v.value",0); 
                component.find("ConsiderForPriceHistory__c").set("v.value", false);
                
            }
        });
        
        $A.enqueueAction(action);
    },
    
    handleOnChangeMISKU:function(component, event, helper) {
        var varMasterItemSKUId = event.getParam('value');
        var MISKUId = String(varMasterItemSKUId);
        var action = component.get("c.getMISKUPriceHistory");
        
        action.setParams({
            MasterItemSKUId : MISKUId
        });
        action.setCallback(this,function(response){
            var state=response.getState();
            var PriceHistory = response.getReturnValue();
            
            if(state=="SUCCESS"){
                component.set('v.MaxQuoteHistory',PriceHistory[0].QuoteHistoryMaxPrice__c);
                component.set('v.AvgQuoteHistory',PriceHistory[0].QuoteHistoryAvgPrice__c);
                component.set('v.MinQuoteHistory',PriceHistory[0].QuoteHistoryMinPrice__c);
                
                //component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                component.find("QuoteHistory").set("v.value",
                                                   "Cnt-" + PriceHistory[0].QuoteHistoryCount__c
                                                   +" | Avg-"+PriceHistory[0].QuoteHistoryAvgPrice__c
                                                   +" | Max-"+PriceHistory[0].QuoteHistoryMaxPrice__c
                                                   +" | Min-"+PriceHistory[0].QuoteHistoryMinPrice__c);
                
                component.find("SalesHistory").set("v.value",
                                                   "Cnt-" + PriceHistory[0].SOCountPrice__c 
                                                   +" | Avg-"+PriceHistory[0].SOAvgPrice__c
                                                   +" | Max-"+PriceHistory[0].SOMaxPrice__c
                                                   +" | Min-"+PriceHistory[0].SOMinPrice__c);
                
                //component.find("Unit_Value_Manual__c").set("v.fieldName","Unit_Value_Manual__c");
                //component.find("Unit_Value_Manual__c").set("v.value",PriceHistory[0].QuoteHistoryAvgPrice__c);
                component.find("ConsiderForPriceHistory__c").set("v.value", false);
                
            }else{
                component.set('v.MaxQuoteHistory',0);
                component.set('v.AvgQuoteHistory',0);
                component.set('v.MinQuoteHistory',0);
                
                //component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                component.find("QuoteHistory").set("v.value",
                                                   "Cnt-0"
                                                   +" | Avg-0"
                                                   +" | Max-0"
                                                   +" | Min-0");
                
                component.find("SalesHistory").set("v.value",
                                                   "Cnt-0"
                                                   +" | Avg-0"
                                                   +" | Max-0"
                                                   +" | Min-0");
                
                //component.find("Unit_Value_Manual__c").set("v.fieldName","Unit_Value_Manual__c");
                //component.find("Unit_Value_Manual__c").set("v.value",0); 
                component.find("ConsiderForPriceHistory__c").set("v.value", false);
                
            }
        });
        
        $A.enqueueAction(action);
    },
    
    handleOnSubmit : function(component, event, helper) {
        try{
            //var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");    
            event.preventDefault();
            var fields = event.getParam("fields");
            //fields["Received_Date__c"] =today;  
            component.find("form").submit(fields);
            
        } catch(ex){
            console.log(ex.message);
        }
        $A.get("e.force:closeQuickAction").fire();
        
    },
    
    handleOnSuccess : function(component, event, helper) {
        // alert('Reached there');
        try{
            var record = event.getParam("response");
            //helper.callapex(component, event, helper); 
        } catch(ex){
            console.log(ex.message);
        }
        
        
    } ,
    
    cancelAction:function(component, event, helper){
        //$A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    
    errorInformation : function(c, e, h){
        try{
            var errorParamsRaw = e.getParams();
            var errorParamsJSON = JSON.stringify(errorParamsRaw);
            //console.log(errorParamsJSON);
        } catch(ex){
            console.log(ex.message);
        }
    }
    
    
})