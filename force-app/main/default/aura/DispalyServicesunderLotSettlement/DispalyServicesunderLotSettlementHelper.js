({
	doInithelper: function(component, event, helper) {
        debugger;
        var action = component.get('c.TotalSumofservices');
         action.setParams  ({
         recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                 component.set('v.totalList', response.getReturnValue());
                helper.calculatetotalLotservices(component, event, helper);
               
             }
        });
        $A.enqueueAction(action);
    },
    
    calculatetotalLotservices :function(component, event, helper) {
      var action = component.get('c.calculatetotalLotservices');
        
         action.setParams
        ({
            recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            
            var state = response.getState();
            if (state === "SUCCESS") {
             
                component.set('v.totaaalList', response.getReturnValue());
              
            }
        });
        $A.enqueueAction(action);
    }
    
})