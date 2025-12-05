({
    doInit: function(component, event, helper) { 
        debugger;
        var action = component.get("c.GetRecord");
        // Showing Current date in Recieve date 
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
        component.set('v.systemdate', today);
        
        
        
        action.setParams({
            RecordId : component.get("v.recordId")
            
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var Booleanvalue= response.getReturnValue(); 
                
                if(Booleanvalue ==true){
                    
                    component.set("v.ShowonStage", true);
                    component.set("v.ShowoonStage", false);
                    
                }
                else{
                    component.set("v.ShowoonStage", true);
                    component.set("v.ShowonStage", false);
                }    
            }
            
            
        });
        $A.enqueueAction(action);
    },
    
    
    handleOnload : function(component, event, helper) {
        var parentId = component.get("v.parentId");
        var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");   
        component.find("recievedate").set("v.value", today);
    },
    
    handleOnSubmit : function(component, event, helper) {
        try{
            var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");    
            event.preventDefault();
            var fields = event.getParam("fields");
            fields["Received_Date__c"] =today;  
            component.find("form").submit(fields);
        } catch(ex){
            console.log(ex.message);
        }
        
        
    },
    
    handleOnSuccess : function(component, event, helper) {
        // alert('Reached there');
        try{
            var record = event.getParam("response");
            helper.callapex(component, event, helper); 
        } catch(ex){
            console.log(ex.message);
        }
    
        
    } ,
    
    cancelAction:function(component, event, helper){
        //$A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    
    errorInformation : function(c, e, h){
        try{
            var errorParamsRaw = e.getParams();
            var errorParamsJSON = JSON.stringify(errorParamsRaw);
            //console.log(errorParamsJSON);
        } catch(ex){
            console.log(ex.message);
        }
    }
    
    
})