({
    doInit: function(component, event, helper) { 
        var strCurrentOppId = component.get("v.recordId");
        component.set("v.currentOppoId",strCurrentOppId);
    },
    setmaster: function(c,e,h){
      //  alert('receivedmaster');
     var receivedmaster = e.getParam("masteritem");
       // alert('receivedmaster'+receivedmaster);
        c.find('Master_Item__c').set('v.value',receivedmaster);
},
    
    
    handleopenmodel: function(component, event, helper){
        var receivedboolean = event.getParam("closemodel");
        component.set('v.openmodel',receivedboolean);
        
    },
    PerformAction : function(component, event, helper) {
        // alert('111');
        component.set("v.openmodel",true);
        //  alert('222');
    },
    closeModal:function(component,event,helper){    
        //  alert('333')
        var cmpTarget = component.find('editDialog');
        var cmpBack = component.find('overlay');
        $A.util.removeClass(cmpBack,'slds-backdrop--open');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        component.set('v.openmodel',false);
        component.set('v.fromOppQuote',false);
        
        
    },
    
    
    handleOnChangeCategoryConfig: function(c,e,h){
        c.set("v.categoryconfigval",e.getParam('value'));
        var CategoryConfigId = e.getParam('value');
        var action = c.get("c.getCategoryConfigInfo");
        
        action.setParams({
            CategoryConfigId : String(CategoryConfigId)
        });
        action.setCallback(this,function(response){
            //console.log('record id' + c.get("v.recordId"));
            //console.log('record id responce ' + JSON.stringify(response.getReturnValue()));
            var responseObj = JSON.stringify(response.getReturnValue());
            c.set("v.categoryObj",response.getReturnValue());
            h.handleAttributesEnable(c, e, h);
            
        });

//        h.handleAttributesEnable(c, e, h)
        $A.enqueueAction(action);

    },
    
    handleOnload : function(component, event, helper) {
        var parentId = component.get("v.parentId");
        // alert(parentId);
    },
    
    handleOnChangeUnitValue:function(component, event, helper){
        //var intUnitValue = event.getParam('value');
        try{
            console.log(JSON.stringify(event));
            var mycmp = component.find('Unit_Value_Manual__c');
            var intUnitValue =  event.getParam('value');
            console.log(JSON.stringify(event));
            //var intUnitValue = component.get('v.Unit_Value_Manual__c');
            //alert(intUnitValue);
            var currMaxPrice = component.get('v.MaxQuoteHistory');
            var currAvgPrice = component.get('v.AvgQuoteHistory');
            var currMinPrice = component.get('v.MinQuoteHistory');
            
            //alert(intAvgPrice);
            console.log(component.find("ConsiderForPriceHistory__c"));
            if(intUnitValue == currMaxPrice || intUnitValue == currAvgPrice || intUnitValue == currMinPrice ){
                //compnent.set('v.ValueConsiderForPriceHistory__c',true);
                //component.find("ConsiderForPriceHistory__c").set("v.value", false);
                component.set("v.considerhistory",false);
                
            } else {
                component.set("v.considerhistory",true);
                //component.find("ConsiderForPriceHistory__c").set("v.value", true);
                
            }
        }catch( e){
            console.log('check error ' + e.message);
        }
        
    },
    
    handleOnChangeMasterItem:function(component, event, helper) {
       
        component.find("InstalledCPUModel_text").set("v.value","");
            component.find("InstalledCPUModel_lookup").set("v.value","");
            component.find("MemorySpeed").set("v.value","");
            component.find("Memory_Capacity__c").set("v.value","");
            component.find("Memory_Type__c").set("v.value","");
            component.find("Hard_Drive_Speed__c").set("v.value","");
             component.find("Hard_Drive_Type__c").set("v.value","");
            component.find("Hard_Drive_Capacity__c").set("v.value","");
            component.find("QuoteHistory").set("v.value","");
            component.find("SalesHistory").set("v.value","");
            component.find("QuoteHistory60").set("v.value","");
            component.find("SalesHistory60").set("v.value","");
            component.find("QuoteHistory90").set("v.value","");
            component.find("SalesHistory90").set("v.value","");
       		 component.find("QuoteHistory12M").set("v.value","");
            component.find("SalesHistory12M").set("v.value","");
            component.find("ConsiderForPriceHistory__c").set("v.value", false);
            component.find('Unit_Value_Manual__c').set("v.value", "");
            component.find('Quantity').set("v.value", "");
            
            if(!$A.util.isUndefined(component.find('InstalledCPUModel')))
            {
                component.find('InstalledCPUModel').set("v.value", "");
            }
            component.find("SpecsInfo").set("v.value", "");
            component.find('MasterItemDispostion').set("v.value", "");
            component.find("CategoryConfig__c").set("v.value", "");
            if(!$A.util.isUndefined(component.find('Installed_CPU_Model__c')))
            {
                component.find('Installed_CPU_Model__c').set("v.value", "");
            }
        
        console.log('new masteritem');
        component.set("v.masteritemval",event.getParam('value'));
        var varMasterItemId = event.getParam('value');
        var MasterItemId = String(varMasterItemId);
        //console.log('new masteritem'+Opportunity);
        if(MasterItemId.length != 0 ){
            var action = component.get("c.getMasterItemPriceHistory");
            
            action.setParams({
                MasterItemId : MasterItemId
            });
            action.setCallback(this,function(response){
                var state=response.getState();
                var PriceHistory = response.getReturnValue();
                console.log('check ' + state);
                
                if(state=="SUCCESS"){
                    try{
                        console.log('PriceHistory-'+PriceHistory);
                        component.set('v.MaxQuoteHistory',PriceHistory[0].QuoteHistoryMaxPrice__c);
                        component.set('v.AvgQuoteHistory',PriceHistory[0].QuoteHistoryAvgPrice__c);
                        component.set('v.MinQuoteHistory',PriceHistory[0].QuoteHistoryMinPrice__c);
                        //component.set('v.categoryconfigvalname',PriceHistory[0].Category_ConfigName__c);   
                        console.log('Category_Config__c-'+PriceHistory[0].Category_Config__c);
                        component.set('v.categoryconfigval',PriceHistory[0].Category_Config__c);
                        
                        
                        component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                        
                        if(PriceHistory[0].Default_Disposition__c="Recycle"){
                            // alert('11');
                            component.find("Unit_Value_Manual__c").set("v.value",0);
                        }
                        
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
                        component.find("QuoteHistory60").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_Quote_History_60__c
                                                             +" | Avg-"+PriceHistory[0].Average_Price_Quote_History_60__c
                                                             +" | Max-"+PriceHistory[0].Max_Price_Quote_History_60__c
                                                             +" | Min-"+PriceHistory[0].Min_Price_Quote_History_60__c);
                        
                        component.find("SalesHistory60").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_60__c 
                                                             +" | Avg-"+PriceHistory[0].Average_Price_60__c
                                                             +" | Max-"+PriceHistory[0].Maximum_Price_60__c
                                                             +" | Min-"+PriceHistory[0].Minimum_Price_60__c);
                        component.find("QuoteHistory90").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_Quote_History_90__c
                                                             +" | Avg-"+PriceHistory[0].Average_Price_Quote_History_90__c
                                                             +" | Max-"+PriceHistory[0].Max_Price_Quote_History_90__c
                                                             +" | Min-"+PriceHistory[0].Min_Price_Quote_History_90__c);
                        
                        component.find("SalesHistory90").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_90__c 
                                                             +" | Avg-"+PriceHistory[0].Average_Price_90__c
                                                             +" | Max-"+PriceHistory[0].Maximum_Price_90__c
                                                             +" | Min-"+PriceHistory[0].Minimum_Price_90__c);
                        component.find("QuoteHistory12M").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_Quote_History_12M__c
                                                             +" | Avg-"+PriceHistory[0].Average_Price_Quote_History_12M__c
                                                             +" | Max-"+PriceHistory[0].Max_Price_Quote_History_12M__c
                                                             +" | Min-"+PriceHistory[0].Min_Price_Quote_History_12M__c);
                        
                        component.find("SalesHistory12M").set("v.value",
                                                             "Cnt-" + PriceHistory[0].Count_12M__c 
                                                             +" | Avg-"+PriceHistory[0].Average_Price_12M__c
                                                             +" | Max-"+PriceHistory[0].Maximum_Price_12M__c
                                                             +" | Min-"+PriceHistory[0].Minimum_Price_12M__c);
                        //   alert(PriceHistory[0].Minimum_Price_90__c);
                        //component.find("Unit_Value_Manual__c").set("v.fieldName","Unit_Value_Manual__c");
                        //component.find("Unit_Value_Manual__c").set("v.value",PriceHistory[0].QuoteHistoryAvgPrice__c);
                        component.find("ConsiderForPriceHistory__c").set("v.value", false);
                        component.find("Opportunity").set("v.value",component.get("v.currentOppoId"));
                        //    alert("component.get('v.currentOppoId')-->"+component.get("v.currentOppoId"));
                        //    alert("component.get('v.recordId')-->"+ component.get("v.recordId"))
                        console.log('PriceHistory ' + JSON.stringify(PriceHistory));
                    }
                    catch( e)
                    {
                        console.log('PriceHistory ' + e);
                    }
                    
                }else{
                    console.log('PriceHistory else ' + Json.stringify(PriceHistory));
                    component.set('v.MaxQuoteHistory',0);
                    component.set('v.AvgQuoteHistory',0);
                    component.set('v.MinQuoteHistory',0);
                    
                    component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                    if(PriceHistory[0].Default_Disposition__c="Recycle"){
                        component.find("Unit_Value_Manual__c").set("v.value",0);
                    }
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
            //helper.handleAttributesEnable(component, event, helper);
            $A.enqueueAction(action);
        }
    },
    
    handleOnChangeMISKU:function(component, event, helper) {
        // alert('1111');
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
    
    handleOnAttributes:function(component, event, helper) {
       // alert('22');
      //  alert(component.get("v.categoryObj.Name"));
        var catName = component.get("v.categoryObj.Name");
       // alert('catName'+catName);
       var radioinstallcpu=component.find('radioInstalledCPUSearchBy').get("v.value");
      //  var searchhistoryby=component.find('radioPriceHistoryBy').get("v.value");
         var strPriceHistoryBy = component.find('radioPriceHistoryBy').get('v.value');
       // alert('radioinstallcpu'+radioinstallcpu);
        var varInstalledCPUModelId = (catName=='PC - Laptop' || catName=='PC - Desktop' ||catName=='Component - CPU' ? component.find('InstalledCPUModel_lookup').get('v.value') : '');
      // alert('varInstalledCPUModelId'+varInstalledCPUModelId);
      //  alert('23');
        var varInstalledCPUModeltext = (catName=='PC - Laptop' || catName=='PC - Desktop'||catName=='Component - CPU' ? component.find('InstalledCPUModel_text').get('v.value') : '');
    //   alert('varInstalledCPUModeltext'+varInstalledCPUModeltext);
     //   alert('24');
        var varMasterItemId = component.find('Master_Item__c').get('v.value');
     //   alert('33');
        var varMemorySpeed = (catName=='Component - Memory' ? component.find('MemorySpeed').get('v.value'):'');
        var varMemoryCapacity = (catName=='Component - Memory' ? component.find('Memory_Capacity__c').get('v.value') : '');
        var varMemoryType = (catName=='Component - Memory' ? component.find('Memory_Type__c').get('v.value') : '');
        
        var varHardDriveSpeed = (catName=='Component - Hard Drive' ? component.find('Hard_Drive_Speed__c').get('v.value') : '');
        var varHardDriveCapacity = (catName=='Component - Hard Drive' ?  component.find('Hard_Drive_Capacity__c').get('v.value'):'');
        var varHardDriveType = (catName=='Component - Hard Drive' ? component.find('Hard_Drive_Type__c').get('v.value'):'');
        
        var varCategoryConfigId =  component.find('CategoryConfig__c').get('v.value');
        
        if((varCategoryConfigId==null  || varCategoryConfigId=='')  && (varMasterItemId ==null || varMasterItemId=='')){
            alert('Please select Master Item or Category Config!');
            return;
        }
       // alert('44');
        var action = component.get("c.getAttributePriceHistory");
       // alert('55');
        action.setParams({
            CategoryConfigId : varCategoryConfigId,
            MasterItemId : varMasterItemId,
            searchpriceby : strPriceHistoryBy,
            Cpusearchby : radioinstallcpu,
            InstalledCPUModelId: varInstalledCPUModelId,
            InstalledCPUModeltext: varInstalledCPUModeltext,
            MemorySpeed : varMemorySpeed,
            MemoryCapacity : varMemoryCapacity,
            MemoryType : varMemoryType,
            HardDriveSpeed : varHardDriveSpeed,
            HardDriveCapacity : varHardDriveCapacity,
            HardDriveType : varHardDriveType
        });
       // alert('66');
        action.setCallback(this,function(response){
            var state=response.getState();
            console.log('Data-'+JSON.stringify(response.getReturnValue()));
            var PriceHistory = response.getReturnValue();       
            
            console.log('PriceHistory-->'+PriceHistory.AttrPriceHistory[0].SOMaxPrice);
          //  alert('SUCCESS');
            if(state=="SUCCESS"){
                component.set('v.MaxQuoteHistory',PriceHistory.AttrPriceHistory[0].QuoteHistoryMaxPrice);
                component.set('v.AvgQuoteHistory',PriceHistory.AttrPriceHistory[0].QuoteHistoryAvgPrice);
                component.set('v.MinQuoteHistory',PriceHistory.AttrPriceHistory[0].QuoteHistoryMinPrice);
                
                //component.find("MasterItemDispostion").set("v.value",PriceHistory[0].Default_Disposition__c);
                component.find("QuoteHistory").set("v.value",
                                                   "Cnt-"  +PriceHistory.AttrPriceHistory[0].QuoteHistoryCount
                                                   +" | Avg-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryAvgPrice
                                                   +" | Max-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMaxPrice
                                                   +" | Min-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMinPrice);
                
                component.find("SalesHistory").set("v.value",
                                                   "Cnt-"  +PriceHistory.AttrPriceHistory[0].SOCountPrice 
                                                   +" | Avg-"+PriceHistory.AttrPriceHistory[0].SOAvgPrice
                                                   +" | Max-"+PriceHistory.AttrPriceHistory[0].SOMaxPrice
                                                   +" | Min-"+PriceHistory.AttrPriceHistory[0].SOMinPrice);
                component.find("QuoteHistory60").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].QuoteHistoryCount60
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryAvgPrice60
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMaxPrice60
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMinPrice60);
                
                component.find("SalesHistory60").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].SOCountPrice60 
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].SOAvgPrice60
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].SOMaxPrice60
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].SOMinPrice60);
                component.find("QuoteHistory90").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].QuoteHistoryCount90
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryAvgPrice90
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMaxPrice90
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMinPrice90);
                
                component.find("SalesHistory90").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].SOCountPrice90 
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].SOAvgPrice90
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].SOMaxPrice90
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].SOMinPrice90);
                component.find("QuoteHistory12M").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].QuoteHistoryCount12
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryAvgPrice12
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMaxPrice12
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].QuoteHistoryMinPrice12);
                
                component.find("SalesHistory12M").set("v.value",
                                                     "Cnt-"  +PriceHistory.AttrPriceHistory[0].SOCountPrice12 
                                                     +" | Avg-"+PriceHistory.AttrPriceHistory[0].SOAvgPrice12
                                                     +" | Max-"+PriceHistory.AttrPriceHistory[0].SOMaxPrice12
                                                     +" | Min-"+PriceHistory.AttrPriceHistory[0].SOMinPrice12);
                
                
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
                component.find("QuoteHistory60").set("v.value",
                                                     "Cnt-0"
                                                     +" | Avg-0"
                                                     +" | Max-0"
                                                     +" | Min-0");
                
                component.find("SalesHistory60").set("v.value",
                                                     "Cnt-0"
                                                     +" | Avg-0"
                                                     +" | Max-0"
                                                     +" | Min-0");
                component.find("QuoteHistory90").set("v.value",
                                                     "Cnt-0"
                                                     +" | Avg-0"
                                                     +" | Max-0"
                                                     +" | Min-0");
                
                component.find("SalesHistory90").set("v.value",
                                                     "Cnt-0"
                                                     +" | Avg-0"
                                                     +" | Max-0"
                                                     +" | Min-0");
                component.find("QuoteHistory12M").set("v.value",
                                                     "Cnt-0"
                                                     +" | Avg-0"
                                                     +" | Max-0"
                                                     +" | Min-0");
                 component.find("SalesHistory12M").set("v.value",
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
        console.log('test' + event.getSource());
        console.log('test' + JSON.stringify( event.getParam("fields")));
        helper.handlesubmithelper(component, event, helper);
        
        if(component.get("v.saveandnew")==false){
            $A.get("e.force:closeQuickAction").fire();
        }else{
            component.set("v.saveandnew",false);
            component.set('v.MaxQuoteHistory',0);
            component.set('v.AvgQuoteHistory',0);
            component.set('v.MinQuoteHistory',0);
            component.find("InstalledCPUModel_text").set("v.value","");
            component.find("InstalledCPUModel_lookup").set("v.value","");
            component.find("MemorySpeed").set("v.value","");
            component.find("Memory_Capacity__c").set("v.value","");
            component.find("Memory_Type__c").set("v.value","");
            component.find("Hard_Drive_Speed__c").set("v.value","");
             component.find("Hard_Drive_Type__c").set("v.value","");
            component.find("Hard_Drive_Capacity__c").set("v.value","");
            component.find("QuoteHistory").set("v.value","");
            component.find("SalesHistory").set("v.value","");
            component.find("QuoteHistory60").set("v.value","");
            component.find("SalesHistory60").set("v.value","");
            component.find("QuoteHistory90").set("v.value","");
            component.find("SalesHistory90").set("v.value","");
            component.find("QuoteHistory12M").set("v.value","");
            component.find("SalesHistory12M").set("v.value","");
            component.find("ConsiderForPriceHistory__c").set("v.value", false);
            component.find("Master_Item__c").set("v.value", "");
            component.find('Unit_Value_Manual__c').set("v.value", "");
            component.find('Quantity').set("v.value", "");
            
            if(!$A.util.isUndefined(component.find('InstalledCPUModel')))
            {
                component.find('InstalledCPUModel').set("v.value", "");
            }
            component.find("SpecsInfo").set("v.value", "");
            component.find('MasterItemDispostion').set("v.value", "");
            component.find("CategoryConfig__c").set("v.value", "");
            if(!$A.util.isUndefined(component.find('Installed_CPU_Model__c')))
            {
                component.find('Installed_CPU_Model__c').set("v.value", "");
            }
        }
    },
    clearFormAction : function(component, event, helper){
         component.set('v.MaxQuoteHistory',0);
            component.set('v.AvgQuoteHistory',0);
            component.set('v.MinQuoteHistory',0);
            component.find("InstalledCPUModel_text").set("v.value","");
            component.find("InstalledCPUModel_lookup").set("v.value","");
            component.find("MemorySpeed").set("v.value","");
            component.find("Memory_Capacity__c").set("v.value","");
            component.find("Memory_Type__c").set("v.value","");
            component.find("Hard_Drive_Speed__c").set("v.value","");
             component.find("Hard_Drive_Type__c").set("v.value","");
            component.find("Hard_Drive_Capacity__c").set("v.value","");
            component.find("QuoteHistory").set("v.value","");
            component.find("SalesHistory").set("v.value","");
            component.find("QuoteHistory60").set("v.value","");
            component.find("SalesHistory60").set("v.value","");
            component.find("QuoteHistory90").set("v.value","");
            component.find("SalesHistory90").set("v.value","");
        	component.find("QuoteHistory12M").set("v.value","");
            component.find("SalesHistory12M").set("v.value","");
            component.find("ConsiderForPriceHistory__c").set("v.value", false);
            component.find("Master_Item__c").set("v.value", "");
            component.find('Unit_Value_Manual__c').set("v.value", "");
            component.find('Quantity').set("v.value", "");
            
            if(!$A.util.isUndefined(component.find('InstalledCPUModel')))
            {
                component.find('InstalledCPUModel').set("v.value", "");
            }
            component.find("SpecsInfo").set("v.value", "");
            component.find('MasterItemDispostion').set("v.value", "");
            component.find("CategoryConfig__c").set("v.value", "");
            if(!$A.util.isUndefined(component.find('Installed_CPU_Model__c')))
            {
                component.find('Installed_CPU_Model__c').set("v.value", "");
            }
        
    },
    
    handleOnSuccess : function(component, event, helper) {
        // alert('Reached there');
        try{
            var record = event.getParam("response");
            component.set("v.considerhistory",false);
            component.set("v.resetVariables",false);
            component.set("v.resetVariables",true);
            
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
    },
    handleSectionToggle: function (cmp, event) {
        var openSections = event.getParam('openSections');
        
        if (openSections.length === 0) {
            cmp.set('v.activeSectionsMessage', "All sections are closed");
        } else {
            cmp.set('v.activeSectionsMessage', "Open sections: " + openSections.join(', '));
        }
    },
    handleRadioChange: function(component, event, helper) {
        //alert("handleRadioChange");
		helper.handleAttributesEnable(component, event, helper);   
        },
    
    handleCPUSearchRadioChange: function(component, event, helper) {
        var CPUSearchOption = event.getParam('value');
          let letInstalledCPUModel__lookup = component.find('InstalledCPUModel_lookup');
         letInstalledCPUModel__lookup.set('v.value','');
         let letInstalledCPUModel__text = component.find('InstalledCPUModel_text');
        letInstalledCPUModel__text.set('v.value','');
         var strPriceHistoryBy = component.find('radioPriceHistoryBy').get('v.value');
        if(strPriceHistoryBy == "MasterItem_and_Attributes" || strPriceHistoryBy == "Only_Attributes"){
        if (CPUSearchOption == 'Exact Match')
        {
      //      let letInstalledCPUModel__lookup = component.find('InstalledCPUModel_lookup');
            letInstalledCPUModel__lookup.set('v.disabled',false);

      //      let letInstalledCPUModel__text = component.find('InstalledCPUModel_text');
            letInstalledCPUModel__text.set('v.disabled',true);
            
            
        } else {
       //     let letInstalledCPUModel__lookup = component.find('InstalledCPUModel_lookup');
            letInstalledCPUModel__lookup.set('v.disabled',true);
            
       //     let letInstalledCPUModel__text = component.find('InstalledCPUModel_text');
            letInstalledCPUModel__text.set('v.disabled',false);
        }
        }
        
        },

    OpenMasterItem:function(component, event, helper){
   //  component.set("v.submitbutton",false);
       // alert('open master');
        var varMasterItemId = component.find('Master_Item__c').get('v.value');
      //  alert('master itemid'+varMasterItemId);
        var navService=component.find("navService");
        var pageReference={
            "type":"standard__recordPage",
            "attributes":{
                "recordId":varMasterItemId,
                "actionName":"view"
            }
        }
        navService.generateUrl(pageReference)
        .then($A.getCallback(function(url){
         window.open(url,'_blank');   
        }),
              $A.getCallback(function(error){
                  console.log('error'+error);
              }
             ));
        
        
    },
    saveandnew:function(component, event, helper){
        component.set("v.saveandnew",true);
        
        // var recordId = component.get("v.recordId").set("v.recordId");
        console.log('in button 1111111');
    }, 
    
    submitbutton:function(component, event, helper){
        console.log('in button 2');
    }
    
    
    
})