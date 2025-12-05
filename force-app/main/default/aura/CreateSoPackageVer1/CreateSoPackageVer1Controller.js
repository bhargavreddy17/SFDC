({
    CreateSOItemRecord : function(component, event, helper){
        component.set("v.ShowLookup",false);
        component.set("v.ShowFields",true);
    },
    
    keyCheck : function(component, event, helper){
        if (event.keyCode === 13) {
            debugger;
            var action = component.get("c.CheckSerialNoExist");
            var SerialNumber = component.get("v.SerialNumber");
            
            action.setParams({
                SerialNumber : SerialNumber,
                recordId : component.get("v.recordId")
            });
            
            action.setCallback(this, function(response){
                debugger;
                var status = response.getState();
                if(status == "SUCCESS"){
                    var bol = response.getReturnValue();
                   // alert(bol);
                    if(bol== "Message3"){
                        helper.createe(component, event, helper);
                        helper.getSoItemsInPackagehelper(component,event,helper);
                        helper.showToastSuccess(component, event, helper,"SO Item Saves Successfully");
                        component.set("v.SerialNumber", '');
                        
                    }
                    else if(bol=="Message1"){
                        helper.showToastError(component, event, helper, "Serial Number or Id does not Exists");     
                    }
                        else if(bol=="Message2"){
                            helper.showToastError(component, event, helper, "Serial Number or Id is already allocated ");     
                        }
                    
                }
                else if(state == "ERROR"){
                    alert('please try again ');
                }
            });
            
            $A.enqueueAction(action);
        }
    },
    
    
    create :function(component, event, helper){
        debugger;
        //getting the candidate information
        var candidate = component.get("v.candidate");
        var RecordId = component.get("v.recordId");
        //alert(candidate);
        
        if($A.util.isEmpty(candidate.Name) || $A.util.isUndefined(candidate.Name)){
            alert('Name is Required');
            return;
        }            
       if($A.util.isEmpty(candidate.Package_Length__c) || $A.util.isUndefined(candidate.Package_Length__c)){
            alert('Package Length is Required');
            return;
        }
        
        if($A.util.isEmpty(candidate.Package_Height__c) || $A.util.isUndefined(candidate.Package_Height__c)){
            alert('Package Height is Required');
            return;
        }
        if($A.util.isEmpty(candidate.Package_Width__c) || $A.util.isUndefined(candidate.Package_Width__c)){
            alert('Package Width is Required');
            return;
        }
        if($A.util.isEmpty(candidate.Weight__c) || $A.util.isUndefined(candidate.Weight__c)){
            alert('Package Weight is Required');
            return;
        }
        
        //Calling the Apex Function
        var action = component.get("c.createRecord");
        
        //Setting the Apex Parameter
        action.setParams({
            RecordId :component.get("v.recordId"),
            Sopackage : candidate
        });
        
        action.setCallback(this,function(a){
            var state = a.getState();
            if(state == "SUCCESS"){
                component.set("v.soPackageName",candidate.Name);
                component.set("v.candidate",'');
                component.set("v.SOPackageID",a.getReturnValue());
                component.set("v.ShowFields",false);
               // alert('SOPackageID ::'+SOPackageID);
            } else if(state == "ERROR"){
                alert('Error in calling server side action');
            }
        });
        
        //adds the server-side action to the queue        
        $A.enqueueAction(action);
    },
    
    getSoItemsInPackage : function(component,event,helper) {
        //alert('update');
        helper.getSoItemsInPackagehelper(component,event,helper);
    },
    
    getLocationItemsInPackage : function(component,event,helper) {
        //alert('update');
        	var LocationId= component.get("v.LocationId");       
            var action = component.get("c.addLocationItems");
             var SOPackageID = component.get("v.SOPackageID");
            
        	if(!SOPackageID){
            helper.showToastError(component, event, helper, "Please Select Sales Order Item"); 
            return;
        	}
        
     
            action.setParams({
                LocationId : LocationId,
                recordId : component.get("v.recordId"),
                SOPackageID : SOPackageID
            });
            
            action.setCallback(this, function(response){
                
                var status = response.getState();
                console.log(JSON.stringify(status));
                if(status == "SUCCESS"){
                   
                    helper.showToastSuccess(component, event, helper,"Location Items Saves Successfully");
                    component.set("v.ShowSOTable",true);
                }
                else if(state == "ERROR"){
                    alert('please try again ');
                }
            });
            
            $A.enqueueAction(action);
        
    },
    
    
    Back :function(component,event,helper) {
        component.set("v.ShowFields",false);
        $A.get("e.force:closeQuickAction").fire() ;
        
    },
    ShowLookupc:function(component,event,helper) {
        component.set("v.ShowFields",false);
        component.set("v.ShowLookup",true);
    }
    
    
})