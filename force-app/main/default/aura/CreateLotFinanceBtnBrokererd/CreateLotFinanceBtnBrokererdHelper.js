({
    CheckLotPOsted :function(component, event, helper) {
      var action = component.get("c.CheckLotPOsted");
         action.setParams({
            recordId : component.get("v.recordId")
                });
        action.setCallback(this, function(response){
            debugger;
            var status = response.getState();
            if(status == "SUCCESS"){
                var bol = response.getReturnValue();
                   if(bol==false){
           helper.showToastError(component, event, helper,"Posted Lot Finance cannot be updated"); 
            var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
            dismissActionPanel.fire();
                }
                 else {
                  helper.AddLotFinanceRecord(component, event, helper); 
                  helper.showToastSuccess(component, event, helper,"Lot Finance Created Sucessfully");  
                  
                     var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                     dismissActionPanel.fire();
                     $A.get('e.force:refreshView').fire();
                     
                }
                
             }
                else if(state == "ERROR"){ var errors = action.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if (status === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            }
        });       
        $A.enqueueAction(action);
    
    },
	 showToastError : function(component, event, helper, message) {
         
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
            $A.get('e.force:refreshView').fire();
    },
     showToastSuccess :function(component, event, helper,message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
          
    },
     AddLotFinanceRecord :function(component, event, helper){
         var action = component.get("c.CreateLotFinancerecords"); 
          action.setParams({
            recordId : component.get("v.recordId")
                });
        
        action.setCallback(this, function(response){
            debugger;
            var status = response.getState();
            if(status == "SUCCESS"){
                var bol = response.getReturnValue();
             }
                else if(state == "ERROR"){
                 alert('please try again ');
                    }
        });
        
        $A.enqueueAction(action);
         },
   
        
    
})