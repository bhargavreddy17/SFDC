({
    callapex: function(component, event, helper) {
        var action = component.get("c.updatestatus");
        action.setParams({
            RecordId : component.get("v.recordId")
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var response =   response.getReturnValue();
            console.log('state ' + state);
            console.log('state ' + response);
            if(state === "SUCCESS") {
                $A.get('e.force:refreshView').fire();
                $A.get("e.force:closeQuickAction").fire();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Success',
                    message: 'Lot has been Received and packages have been created',
                    duration:' 2500',
                    key: 'info_alt',
                    type: 'success',
                    mode: 'pester'
                });
                toastEvent.fire();      
            }else if(state === "ERROR"){
                var errors = action.getError();
                console.log('errors ' + JSON.stringify(errors));
                if(errors) {
                    if(errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if(status === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            }
        });       
        $A.enqueueAction(action);
    }
    
    
})