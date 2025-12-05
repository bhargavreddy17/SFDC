({
    doInitHelper : function(component, event, helper){
        try{
            var action = component.get("c.getDependentPicklist");
            action.setParams({
                ObjectName : component.get("v.objectName"),
                parentField : component.get("v.parentFieldAPI"),
                childField : component.get("v.childFieldAPI")
            });
            
            action.setCallback(this, function(response){
                var status = response.getState();
                if(status === "SUCCESS"){
                    var pickListResponse = response.getReturnValue();
                    
                    //save response 
                    component.set("v.pickListMap",pickListResponse.pickListMap);
                    component.set("v.parentFieldLabel",pickListResponse.parentFieldLabel);
                    component.set("v.childFieldLabel",pickListResponse.childFieldLabel);
                    
                    // create a empty array for store parent picklist values 
                    var parentkeys = []; // for store all map keys 
                    var parentField = []; // for store parent picklist value to set on lightning:select. 
                    
                    // Iterate over map and store the key
                    for (var pickKey in pickListResponse.pickListMap) {
                        parentkeys.push(pickKey);
                    }
                    
                    //set the parent field value for lightning:select
                    if (parentkeys != undefined && parentkeys.length > 0) {
                        parentField.push('--- None ---');
                    }
                    
                    for (var i = 0; i < parentkeys.length; i++) {
                        parentField.push(parentkeys[i]);
                    }  
                    // set the parent picklist
                    component.set("v.parentList", parentField);
                    
                }
            });
            
            $A.enqueueAction(action);            
        } catch(ex){
            
        }
    },
    
    setDefaultValues : function(component, event, helper){
        component.set("v.contactList", []);
        component.set("v.Quantity", 0);
        component.set("v.Text", "");
        component.set("v.childValue", "");
         component.set("v.parentValue", "");
        component.set("v.ShowTable", false);
        component.set("v.SellingPrice", 0.00);
        
    },
    
    toastMessageSuccess : function(component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success Message',
            message: 'Sales order Item Added Success',
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    showErrorToast : function(component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error Message',
            message:'Please try again ..!! ',
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
      showToastError : function(component, event, helper, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    
    
})