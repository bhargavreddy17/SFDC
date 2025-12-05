({
	updatebrokerbin : function(component, event, helper) {
        var oppid =component.get("v.recordId");
		console.log('I am in data');
        var action = component.get("c.brokerbinController");
        
        
        action.setCallback(this, function(response){
            var status = response.getState();
            if(status == "SUCCESS"){
                var responceVal = response.getReturnValue();
                console.log(responceVal);
                var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                dismissActionPanel.fire();
                }
            else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'There is an error',
                    duration:' 5000', 
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
                console.log('I am in 2nd error');
                var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                dismissActionPanel.fire();
            }
            

        });
        
        $A.enqueueAction(action);
	}
})