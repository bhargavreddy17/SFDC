({
        updatelot : function(component, e, helper) {
            var lotrecordId =component.get("v.recordId");
            console.log('I am in data');
            var action = component.get("c.LotServiceContract");
            action.setParams({
                recid : lotrecordId,
                validation : 'dontavoid'
            });
            
            action.setCallback(this, function(response){
                var status = response.getState();
                if(status == "SUCCESS"){
                    console.log('response',response.getReturnValue());
                    var responceVal = response.getReturnValue();
                    if(responceVal !='success'){
                //        component.find('notifLib').showNotice({
                //            "variant": "error",
                //            "header": "Error/Warning",
                //            "message": responceVal,
                //    });
                        console.log('I am in error');
                        
                        component.set("v.openspinner", false);
                        component.set("v.isModalOpen", true);
                        component.set("v.Validation", responceVal);
                     //   var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                     //   dismissActionPanel.fire();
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
           //             window.location.reload();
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
        },
     closeModel: function(component, event, helper) {
     
      component.set("v.isModalOpen", false);
   },
  
   submitDetails: function(component, event, helper) {
      component.set("v.isModalOpen", false);
      component.set("v.openspinner", true);
            var lotrecordId =component.get("v.recordId");
            console.log('I am in data');
            var action = component.get("c.LotServiceContract");
            action.setParams({
                recid : lotrecordId,
                validation : 'avoid'
            });
            
            action.setCallback(this, function(response){
                var status = response.getState();
                if(status == "SUCCESS"){
                    console.log('response',response.getReturnValue());
                    var responceVal = response.getReturnValue();
                    if(responceVal !='success'){
                        component.find('notifLib').showNotice({
                            "variant": "error",
                            "header": "Something has gone wrong!",
                            "message": responceVal,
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
           //             window.location.reload();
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