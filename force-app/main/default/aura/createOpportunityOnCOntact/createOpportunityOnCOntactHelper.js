({
	doinithelper : function(component, event, helper) {
		var action = component.get("c.fetchContactDetails");
        var date = new Date();
        date.setDate(date.getDate() + 7);    
        
       // component.set('v.closeDatevar', date.getFullYear() + "-" + (date.getMonth() + 1) + "-" + date.getDate());

         component.set("v.stageName",'Just Added' );
       
         
        console.log('date ', date);
        action.setParams({
            recordId : component.get("v.recordId")
            
        });
        action.setCallback(this, function(response) {
			var response =   response.getReturnValue();
            console.log('state ' + response);
            component.set("v.accountId",response.AccountId );
          //  component.set("v.closeDatevar", (date.getFullYear()+'-'+(date.getMonth()+1)+'-'+date.getDate()).toISOString() );
            component.set('v.closeDatevar', date.getFullYear() + "-" + (date.getMonth() + 1) + "-" + date.getDate());
            //component.find("ClosedDate").set("v.value", date.getFullYear() + "-" + (date.getMonth() + 1) + "-" + date.getDate());
            component.find("ClosedDate").set("v.value", date.toISOString().slice(0,10));
			//console.log('ClosedDate ' + ClosedDate);
        });       
        $A.enqueueAction(action);
	},

    
    uploadOpp: function(component, event, helper,fields){
    	var action = component.get("c.uploadOpportunity");
        
        action.setParams({
            opp:JSON.stringify(fields) 
        });
 
        // set call back 
        action.setCallback(this, function(response) {
            
            
             var showToast = $A.get( "e.force:showToast" );
            showToast.setParams({
                "title": "Success!",
                "type" : "success",
                "message": "Opportunity Created"

            })
            showToast.fire();   
            var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
            dismissActionPanel.fire();
            $A.get('e.force:refreshView').fire();
        });
        
        // enqueue the action
        $A.enqueueAction(action);
        

	}
})