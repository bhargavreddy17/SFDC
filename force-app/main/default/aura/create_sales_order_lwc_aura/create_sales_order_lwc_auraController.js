({
	doInit : function(component, event, helper) {
        
		
	},
    getSOdetail: function(component, event, helper){
        var so_record = event.getParam('salesorderId');
            if(so_record){
                
        var navEvt = $A.get("e.force:navigateToSObject");
    		navEvt.setParams({
        	"recordId": so_record
    		});
    	navEvt.fire();
            }
           
    },
    close_sales_order:function(component,event,helper){
         var lwcclose = event.getParam('close_sales_order_aura');
            if(lwcclose){
                 var urlEvent = $A.get("e.force:navigateToURL");
   					 urlEvent.setParams({
      					"url": "/lightning/o/Sales_Order__c/list?filterName=Recent"
    				 });
    urlEvent.fire();
            }
        window.setTimeout(function(){location.reload()},3)
        }
})