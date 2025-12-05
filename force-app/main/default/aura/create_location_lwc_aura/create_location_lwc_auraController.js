({
	doInit : function(component, event, helper) {
        
		
	},
    get_location_detail: function(component, event, helper){
        var loc_record = event.getParam('locationId');
            if(loc_record){
                
        var navEvt = $A.get("e.force:navigateToSObject");
    		navEvt.setParams({
        	"recordId": loc_record
    		});
    	navEvt.fire();
            }
           
    },
    close_location_screen:function(component,event,helper){
         var lwcclose = event.getParam('close_location_aura');
            if(lwcclose){
                 var urlEvent = $A.get("e.force:navigateToURL");
   					 urlEvent.setParams({
      					"url": "/lightning/o/Location__c/list?filterName=Recent"
    				 });
    urlEvent.fire();
            }
        window.setTimeout(function(){location.reload()},3)
        }
})