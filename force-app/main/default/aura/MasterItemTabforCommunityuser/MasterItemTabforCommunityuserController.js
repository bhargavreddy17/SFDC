({
    doInit: function(c, e, h){
        try{
            c.set("v.isModalOpen", true);
            h.doInitHelper(c, e, h);
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    closeModel: function(component, event, helper) {
        // Set isModalOpen attribute to false  
        component.set("v.isModalOpen", false);
        window.history.back();
    },
    
    handleCompanyOnChange : function(component, event, helper) {
        var indutry = component.get("v.MasterItemAttri.Manufacturer__c");
    },
    
    handleDispositionOnChange : function(component, event, helper) {
        var indutry = component.get("v.MasterItemAttri.Default_Disposition__c");
    },
    
    handleHarddriveOnChange : function(component, event, helper) {
        var indutry = component.get("v.MasterItemAttri.Hard_Drive_Typee__c");
    },
    
    GetCatandsubCategOfCatconfg :function(component, event, helper){
        var selectedRecordId = component.get("v.selectedRecordId");
        var action = component.get("c.CheckCatAndSubCatConfgformI");
        
        action.setParams({
            selectedRecordId : selectedRecordId
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var CatSubcatcong = response.getReturnValue();
                component.set("v.MasterItemAttri", {'sobjectType': 'Master_Item__c'});
                helper.setMasterItemAttributes(component, event, helper, CatSubcatcong);
                component.set("v.CatSubcatcong",CatSubcatcong);
            }
        });
        $A.enqueueAction(action);
    },
    
    doSave: function(component, event, helper){
        
        try{
            
            var allValid = component.find('input-field').reduce(function (validSoFar, inputCmp) {
                inputCmp.showHelpMessageIfInvalid();
                return validSoFar && inputCmp.get('v.validity').valid;
            }, true);
            
            if(allValid){
                helper.toggleSpinner(component, event, helper); 
                
                var action = component.get("c.saveMasterItem");
                
                action.setParams({
                    masterObj: component.get("v.MasterItemAttri"),
                    categoryObj :component.get("v.CatSubcatcong")
                });
                
                action.setCallback(this, function(response){
                    helper.toggleSpinner(component, event, helper); 
                    var state = response.getState();
                    if (state == "SUCCESS"){
                        var masteritemid = response.getReturnValue();
                        
                        helper.showToast(component, event, helper, 'Success', 'Records Saved', 'success');
                        /*component.set("v.isModalOpen", false);
                        var navEvt = $A.get("e.force:navigateToSObject");
                        navEvt.setParams({
                            "recordId": masteritemid,
                            "slideDevName": "detail"
                        });
                        navEvt.fire();*/
                        component.set("v.MasterItemAttri", {'sobjectType': 'Master_Item__c'});
                        component.set("v.CatSubcatcong", {'sobjectType': 'Cat_Subcat_Config__c'});
                        component.set("v.selectedRecordId", "");
                        component.set("v.selectedRecordName", "");
                        
                    }
                    else if(state == "ERROR"){
                        var errors = action.getError();
                        if (errors) {
                            if (errors[0] && errors[0].message) {
                                helper.showToast(component, event, helper, 'Error', errors[0].message, 'error');
                            }
                        }
                        
                    }
                        else if (status == "INCOMPLETE"){
                            helper.showToast(component, event, helper, 'Error', ' ', 'error');
                            component.set("v.isModalOpen", false);
                        }
                });
                
                $A.enqueueAction(action);
            }
            
            
        } catch(ex){
            console.log(ex.message);
        }
    }   
    
})