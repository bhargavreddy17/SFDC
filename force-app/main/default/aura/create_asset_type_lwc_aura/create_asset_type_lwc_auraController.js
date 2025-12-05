({
	doInit : function(component, event, helper) {
        
		
	},
    getSOdetail: function(component, event, helper){
        var ast_typ_record = event.getParam('asset_typ_Id');
            if(ast_typ_record){
        console.log('ast_typ_record aura aura '+ast_typ_record);
        window.setTimeout(function(){location.reload()},1)        
        var navEvt = $A.get("e.force:navigateToSObject");
    		navEvt.setParams({
        	"recordId": ast_typ_record
    		});
    	navEvt.fire();
       console.log('navigation hona chhayeeee');    
            }
         
           
    },
    close_sales_order:function(component,event,helper){
         var lwcclose = event.getParam('close_asset_type_aura');
            if(lwcclose){
                 var urlEvent = $A.get("e.force:navigateToURL");
   					 urlEvent.setParams({
      					"url": "/lightning/o/Asset_Types__c/list?filterName=Recent"
    				 });
    urlEvent.fire();
            }
        window.setTimeout(function(){location.reload()},3)
        }
})