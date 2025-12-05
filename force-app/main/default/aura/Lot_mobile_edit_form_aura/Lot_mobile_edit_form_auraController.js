({
	doInit : function(c, e, h) {
		
            recordId : c.get("v.recordId")
       
	},
    cancelAction:function(component, event, helper){
        //$A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    handleSuccess :function(c,e,h){
    $A.get("e.force:closeQuickAction").fire();
}
})