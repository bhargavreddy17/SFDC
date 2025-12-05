({
	doInit : function(component, event, helper) {
	var action = component.get("c.fetchUser");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                component.set("v.userInfo", storeResponse);
            }
        });
        $A.enqueueAction(action);
	},
    handleNavigationComplete : function(component, event, helper) {
        var canGoBack = event.getParam("canGoBack");
        // take any other action based on if back navigation is possible or not
    },
    logout : function(c, e, h){
        window.location.replace("https://availrecovery.force.com/servlet/networks/switch?startURL=https://availrecovery.force.com/login?ec=302&startURL=%2Fs%2F");
    },
    
    goToHome : function(c, e, h){
        window.location.replace("https://availrecovery.force.com");
    }
})