({
	updatelot : function(component, e, helper) {
        var lotrecordId =component.get("v.recordId");
      //  alert('11 '+opprecordId);
		console.log('I am in data');
        var action = component.get("c.Lot_calculations");
        action.setParams({
            lot_list : null,
            recid : lotrecordId,
            isupdate: true
        });
        
        action.setCallback(this, function(response){
            var status = response.getState();
            if(status == "SUCCESS"){
                var responceVal = response.getReturnValue();
                if(responceVal==false){
                    component.find('notifLib').showNotice({
            			"variant": "error",
            			"header": "Something has gone wrong!",
            			"message": "Unfortunately, there was a problem updating the record.",
                });
                    console.log('I am in error');
                    var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                    dismissActionPanel.fire();
                }
                else {
                    component.find('notifLib').showToast({
                     "variant": "Success",
           			 "title": "Success!",
            		"message": "The record has been updated successfully."
        });
                    console.log('I am in success');
                    $A.get('e.force:refreshView').fire();
                    var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                    dismissActionPanel.fire();
                    window.location.reload();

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