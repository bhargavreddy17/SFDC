({
	doInit : function(component, event, helper) {
       
		  var action = component.get("c.CheckLotStatus");
         action.setParams({
            recordId : component.get("v.recordId")
                });
         
        action.setCallback(this, function(response){
            debugger;
            var status = response.getState();
            if(status == "SUCCESS"){
                var bol = response.getReturnValue();
              //  alert('response from server   ::'+bol);
               if(bol==false){
           helper.showToastError(component, event, helper,"Lot is already Settled or Settelement Amount is Zero "); 
                                 
            var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
            dismissActionPanel.fire();
                }
                 else {
                   helper.CheckLotPOsted(component, event, helper);  
                     
                  /**  helper.AddLotFinanceRecord(component, event, helper); 
                  helper.showToastSuccess(component, event, helper,"Lot Finance Created Sucessfully");  
                  
                   var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                     dismissActionPanel.fire();
                     $A.get('e.force:refreshView').fire();
                    **/ 
                }
                    
               }
            
            else if(state === "ERROR"){
               var errors = action.getError();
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
    }
})