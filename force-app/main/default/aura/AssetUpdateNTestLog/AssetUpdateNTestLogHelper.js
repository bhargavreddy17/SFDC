({
    doInitHelper : function(c, e, h) {
        var action = c.get("c.getInitData");
        action.setParams({
            recordId : c.get("v.recordId")
        });
        action.setCallback(this,function(response){
            var state=response.getState();
            alert(state);
            if(state=="SUCCESS"){
                //let returnValue = response.getReturnValue();
                console.log('STATA-'+response.getReturnValue());
                var returnValue = response.getReturnValue();
                console.log('STATA2-'+returnValue.assetObj);
                alert(returnValue.assetObj);
                if(returnValue){
                    c.set("v.categoryObj", returnValue);
                    c.set("v.displayContent", true);
                }
            }
        });
        
        $A.enqueueAction(action);
    },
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
})