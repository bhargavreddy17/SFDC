({
	sendlogistics : function(component, event, helper) {
        var opprecordId =component.get("v.recordId");
      //  alert('11 '+opprecordId);
		console.log('I am in data');
        var action = component.get("c.send_logistics_information");
        action.setParams({
            recordId : opprecordId
        });
        
        action.setCallback(this, function(response){
            var status = response.getState();
            if(status == "SUCCESS"){
                var responceVal = response.getReturnValue();
                if(responceVal==false){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'There is an error',
                        type: 'error',
                    });
                    toastEvent.fire();
                    console.log('I am in error');
                    var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                    dismissActionPanel.fire();
                }
                else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Quote And Line Item Created',
                        type: 'success',
                    });
                    toastEvent.fire();
                    console.log('I am in success');
                    var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                    dismissActionPanel.fire();
                }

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