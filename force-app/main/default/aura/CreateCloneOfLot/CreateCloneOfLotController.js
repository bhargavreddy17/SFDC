({
	 GetValues :function (component, event, helper) {
        debugger;
       
   var action = component.get("c.GetLot");
     
      
        action.setParams({
            recordID: component.get("v.recordId")
        });
          action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === 'SUCCESS') {
                var lotrecord = response.getReturnValue();
            //   alert('opp   :::::'+lotrecord);
                helper.createRecordd(component ,event,helper,lotrecord);
            
            }
            else {
                alert('Error in getting data');
            }
        });
         $A.enqueueAction(action);
        }, 
    
    
    
     fetchListOfRecordTypes: function(component, event, helper) {
      var action = component.get("c.fetchRecordTypeValues");
          action.setParams({
            recordid: component.get("v.recordId")
        });
      action.setCallback(this, function(response) {
         component.set("v.lstOfRecordType", response.getReturnValue());
          component.set("v.recordtypename", response.getReturnValue()[0]);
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