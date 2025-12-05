({
    doInitHelper : function(c, e, h) {
        var action = c.get("c.getInitData");
        action.setParams({
            recordId : c.get("v.recordId")
        });
        action.setCallback(this,function(response){
            var state=response.getState();
            if(state=="SUCCESS"){
                let returnValue = response.getReturnValue();
                
                if(returnValue){
                    c.set("v.categoryObj", returnValue);
                    c.set("v.displayContent", true);
                }
            }
        });
        
        $A.enqueueAction(action);
    }
})