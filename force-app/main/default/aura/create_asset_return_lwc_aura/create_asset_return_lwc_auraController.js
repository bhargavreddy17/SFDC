({
	doInit : function(component, event, helper) {
        
		
	},
    getSOdetail: function(component, event, helper){
        var asset_ret_record = event.getParam('asset_return');
         console.log('ast ret id',asset_ret_record);     
            if(asset_ret_record){
          
        var navEvt = $A.get("e.force:navigateToSObject");
    		navEvt.setParams({
        	"recordId": asset_ret_record
    		});
    	navEvt.fire();
            }
           
    },
    close_assetreturn:function(component,event,helper){
         var lwcclose = event.getParam('close_asset_return_aura');
            if(lwcclose){
                 var urlEvent = $A.get("e.force:navigateToURL");
   					 urlEvent.setParams({
      					"url": "/lightning/o/Asset_Return__c/list?filterName=Recent"
    				 });
    urlEvent.fire();
            }
        }
})