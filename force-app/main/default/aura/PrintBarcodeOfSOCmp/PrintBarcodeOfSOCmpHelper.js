({
	doInit : function(component, event, helper) {
        window.open("/apex/PrintBarcodeoFSalesOrder?id="+component.get("v.recordId"));
    },
    
})