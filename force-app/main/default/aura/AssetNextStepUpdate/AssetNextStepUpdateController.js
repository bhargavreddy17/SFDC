({
    doInit: function(component, event, helper) { 
        try{
            helper.doInitHelper(component, event, helper);
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    
    /*        var action = component.get("c.GetAssetObject");
        var assetId = String(component.get("v.recordId"));
        action.setParams({
            AssetId : assetId 
        });

        action.setCallback(this,function(response){

            var state=response.getState();
            var assetObject=response.getReturnValue();
            
            if(state=="SUCCESS"){

                //component.find("Asset_Stage__c").set("v.value",assetObject[0].Asset_Stage__c);
                component.set("v.CurrentStage",assetObject.Asset_Stage__c);
                alert(assetObject.Asset_Stage__c);
            }
            
        });
        $A.enqueueAction(action);
    },*/
    
    handleLoad : function(component, event, helper) {
        var parentId = component.get("v.parentId");
    },
    
    handleOnSubmit : function(component, event, helper) {
        try{

            event.preventDefault();
            var fields = event.getParam("fields");
            //fields["Received_Date__c"] =today;  
            //return false;
            //alert("I m here 111");
            
            let isAssetValid = helper.checkAssetValidity(component, event, helper);

            if(isAssetValid){
	            component.find("form").submit(fields);
            }else{
                return false;
            }
            
            //return false;

            
            
        } catch(ex){
            console.log(ex.message);
        }
        $A.get("e.force:closeQuickAction").fire();
        
    },
    
    handleOnSuccess : function(component, event, helper) {
        // alert('Reached there');
        try{
            var record = event.getParam("response");
            //helper.callapex(component, event, helper); 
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