({
    createBillingline : function(component, event, helper) {
        var SOrecordId =component.get("v.recordId");
//          alert('SOrecordId '+SOrecordId);
        console.log('I am in data');
        var action = component.get("c.createBilling");
        action.setParams({
            recordId : SOrecordId
        });
        
        action.setCallback(this, function(response){
            var status = response.getState();
  //          alert('Status' +status);
            
            if(status == "SUCCESS"){
                var responceVal = response.getReturnValue();
                /*if(responceVal==false){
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
                else {*/
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: 'Billing has been Generated !',
                        duration:'500',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                    console.log('I am in success');
                    var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                    dismissActionPanel.fire();
                //}
                
            }
            /*else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error',
                    message:'Billing has already been Generated !',
                    duration:'500',
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
                console.log('I am in 2nd error');
                var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                dismissActionPanel.fire();
            }*/
            
            
        });
        
        $A.enqueueAction(action);
        
        
    }
}
 
 
)