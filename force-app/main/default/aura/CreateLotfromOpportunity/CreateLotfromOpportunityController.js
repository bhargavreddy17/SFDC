({
    GetValues :function (component, event, helper) {
        debugger;
       
   var action = component.get("c.GetOpportunity");
     
      
        action.setParams({
            recordID: component.get("v.recordId")
        });
          action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === 'SUCCESS') {
                var Opportunityrecord = response.getReturnValue();
            //   alert('opp   :::::'+Opportunityrecord);
                helper.createRecordd(component ,event,helper,Opportunityrecord);
            
            }
            else {
                alert('Error in getting data');
            }
        });
         $A.enqueueAction(action);
        }, 
    
    
    
     fetchListOfRecordTypes: function(component, event, helper) {
      var action = component.get("c.fetchRecordTypeValues");
      action.setCallback(this, function(response) {
         component.set("v.lstOfRecordType", response.getReturnValue());
      });
      $A.enqueueAction(action);
   },
 
  closeModal: function(component, event, helper) {
      // set "isOpen" attribute to false for hide/close model box 
      component.set("v.isOpen", false);
      $A.get("e.force:closeQuickAction").fire();
      
   },
 
   openModal: function(component, event, helper) {
      // set "isOpen" attribute to true to show model box
      component.set("v.isOpen", true);
   },
  
})