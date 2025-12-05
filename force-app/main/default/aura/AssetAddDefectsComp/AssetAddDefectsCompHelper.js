({
	callServer : function(c, method, callback, params){
        try{
            let action = c.get(method);
            if(params){
                action.setParams(params);
            }
            action.setCallback(this, function(response){
                let state = response.getState();
                if(state == "SUCCESS"){
                    callback.call(this, response.getReturnValue());
                } else if(state == "ERROR"){
                    if(c.get("v.isActive")){
                        c.set("v.isActive", false)
                        alert("Try Again");
                    }
                    let errors = response.getError();
                    if(errors){
                        console.log("Errors :: " + JSON.stringify(errors));
                        if(errors[0] && errors[0].message){
                            throw new Error("Error :: " + errors[0].message);
                        } else{
                            throw new Error("unknown error");
                        }
                    }
                }
            }); $A.enqueueAction(action);
        } catch(error){
            console.log(error.message);
        }
    },
    
    closeModal : function(c, e, h){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();  
    },
    
    toggleSpinner : function(c, e, h){
        c.set("v.showSpinner", ! c.get("v.showSpinner"));
    },
    
    showToast : function(c, e, h, title, msg, type){
        var toastEvent = $A.get("e.force:showToast");
        if(toastEvent){
            toastEvent.setParams({
                title : title,
                message: msg,
                duration:'5000',
                type: type,
                mode: 'pester'
            });
            toastEvent.fire();
        } else{
            alert(msg);
        }
    },
})