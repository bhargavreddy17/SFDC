({
	closelot:function(component,event,helper){
         var lwcclose = event.getParam('closelotaura');
            if(lwcclose){
                 var urlEvent = $A.get("e.force:navigateToURL");
   					 urlEvent.setParams({
      					"url": "/lightning/o/Contract__c/list?filterName=Recent"
    				 });
    urlEvent.fire();
            }
            eval("$A.get('e.force:refreshView').fire();");
        },
    getContractdetail: function(component, event, helper){
        var lotrecord = event.getParam('creditnoteId');
            if(lotrecord){
                
        var navEvt = $A.get("e.force:navigateToSObject");
    		navEvt.setParams({
        	"recordId": lotrecord
    		});
    	navEvt.fire();
            }
           
    },

    getErrormsg: function(c, event, helper){
        var error_msg = event.getParam('err_msg');
        console.log('error message',error_msg);
        if(error_msg){
            console.log('inside error message');
          

            var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message: error_msg,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
    }
}
})