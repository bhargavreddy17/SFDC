({
	doInithelper: function(component, event, helper) {
        //Call apex class method
        //debugger;
        var action = component.get('c.TotalNos');
         action.setParams
        ({
            recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            //alert(state);
            if (state === "SUCCESS") {
                component.set('v.totalList', response.getReturnValue());
              //  alert('fr'+component.get('v.totalList'));
            }
        });
        $A.enqueueAction(action);
    }
})