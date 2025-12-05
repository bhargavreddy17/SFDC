({
	doInit: function(component, event, helper) {
        //Call apex class method
        var action = component.get('c.GetLotService');
        
         action.setParams
        ({
            recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            //Get state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                //Set result in accList attribute on component.
                component.set('v.accList', response.getReturnValue());
                helper.doInithelper(component, event, helper);
            }
        });
        $A.enqueueAction(action);
    }
})