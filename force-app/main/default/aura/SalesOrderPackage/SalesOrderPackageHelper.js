({
    updateAssetPackage : function(component, event, helper) {
        debugger;
        
        var SerialNumber = component.get("v.SerialNumber"); 
        var recordId = component.get("v.recordId");
        var SOPackageID = component.get("v.SOPackageID");
        var action = component.get("c.updateAssetWithPackage");
        action.setParams({
            recordId :recordId,
            SerialNumber : SerialNumber,
            SOPackageID :SOPackageID
        });
        
        action.setCallback(this,function(a){
            var state = a.getState();
            if(state == "SUCCESS"){
            } else if(state == "ERROR"){
                var errors = action.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if (status === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            }
        });       
        $A.enqueueAction(action);
    },
    
    showToastSuccess :function(component, event, helper,message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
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
    
    getAssetsInPackagehelper : function(component, event, helper){
        //debugger;
        var action = component.get("c.GetSOAssetsList");
        var SOPackageID = component.get("v.SOPackageID");
        action.setParams({
            recordId :component.get("v.recordId"),
            SOPackageID : SOPackageID
        });
        
        action.setCallback(this,function(a){
            var state = a.getState();
            if(state == "SUCCESS"){
                //var state = getReturnValue();
                console.log('AAAA-'+a.getReturnValue());
                var result = a.getReturnValue();
                component.set("v.SoItemsList", a.getReturnValue());
                component.set("v.dtObj",a.getReturnValue());
                if(result.length > 0)
                	component.set("v.ShowSOTable",true);
            } else if(state == "ERROR"){
                alert('Error in calling server side action');
            }
        });
        $A.enqueueAction(action);
    },
    
        getPkgInfo : function(component, event, helper){
        var action = component.get("c.getSOPackage");
        action.setParams({
            packageId : component.get("v.SOPackageID")
        });
        
        action.setCallback(this, function(result){
           var SOPackage = result.getReturnValue();
           component.set("v.pkgObj",SOPackage);
        })
        $A.enqueueAction(action);
    },

    
})