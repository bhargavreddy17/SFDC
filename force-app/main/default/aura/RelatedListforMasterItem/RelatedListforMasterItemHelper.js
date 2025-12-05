({
    doInitHelper : function(c, e, h) {
        var action = c.get("c.FindCatSubobj");
        action.setParams({
            recordId : c.get("v.recordId")
            
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                c.set("v.reloadForm",true);
                var CatSubConfig = response.getReturnValue();
                if(CatSubConfig){
                    c.set("v.CatSubConfig",CatSubConfig);
                    c.set("v.displayContent", true);
                }
                
                
            }
        });
        
        $A.enqueueAction(action);
    }
})