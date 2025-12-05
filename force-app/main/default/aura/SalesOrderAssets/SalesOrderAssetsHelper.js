({
   /* doInitHelper : function(component, event, helper){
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
    }, */
    
    setDefaultValues : function(component, event, helper){
        component.set("v.assetsList", []);
        component.set("v.Quantity", 0);
        component.set("v.Text", "");
        component.set("v.childValue", "");
        component.set("v.parentValue", "");
        component.set("v.ShowTable", false);
        component.set("v.SellingPrice", 0.00);
        
    },
    
    SerialNoFilter : function(component, event, helper){
        var Liimit = 0;
        var parentField= component.get("v.parentValue");
        var ChildField =component.get("v.childValue");
        var assetsCount = 0;
        var assetsList;
       
        Liimit = component.get("v.Quantity");
        var Text = component.get("v.Text");
        component.set("v.ShowTable",true);
      
        
        if(isNaN(Liimit) ){
            Liimit =0;
        }
        var action = component.get("c.getAssetList");
        action.setParams  ({
            parentField   :component.get("v.parentValue"),
            ChildField  :component.get("v.childValue"),
            Liimit  : Liimit,
            Text :component.get("v.Text"),
            SalesorderId : component.get("v.recordId")
        });
        
        action.setCallback(this, function(result){
            var state = result.getState();
           
            if (component.isValid() && state === "SUCCESS"){
               
                component.set("v.ShowTable",true);
                assetsList = result.getReturnValue();
                component.set("v.assetsList",result.getReturnValue());
                //alert(assetsList.length);
                component.set("v.assetsCount",assetsList.length);
                console.log('AB-'+JSON.stringify(result.getReturnValue()));
                var  dtObj = result.getReturnValue();
                component.set("v.dtObj",result.getReturnValue());
                 console.log('AB11-'+JSON.stringify(result.getReturnValue()));
               
            }
        });
        
        $A.enqueueAction(action);  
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