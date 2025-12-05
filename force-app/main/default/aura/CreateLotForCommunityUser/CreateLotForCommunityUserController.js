({
	create : function(component, event, helper) {
		console.log('Create record');
        
        //getting the candidate information
        var lot = component.get("v.lot");
        
        //Validation
      
        if($A.util.isEmpty(lot.Pickup_Date__c) || $A.util.isUndefined(lot.Pickup_Date__c)){
            alert('Pick Up date is Required');
            return;
            
        }
        if($A.util.isEmpty(lot.Priority__c) || $A.util.isUndefined(lot.Priority__c)){
            alert('Priority  is Required');
            return;
        }
         if($A.util.isEmpty(lot.Quantity__c) || $A.util.isUndefined(lot.Quantity__c)){
            alert('Pallet Quantity  is Required');
            return;
        }
         
        //Calling the Apex Function
        var action = component.get("c.createRecord");
        
        //Setting the Apex Parameter
        action.setParams({
            lot : lot
        });
        
        //Setting the Callback
        action.setCallback(this,function(a){
            //get the response state
            var state = a.getState();
            
            //check if result is successfull
            if(state == "SUCCESS"){
                //Reset Form
                var qw = {'sobjectType': 'Lot__c',
                                    'Pickup_Date__c': '',
                          'Priority__c': '','Work_Instruction__c':'','Quantity__c':'' };
                                  
                component.set("v.lot",qw);
               helper.showToast(component, event,helper);
              

                 
            } else if(state == "ERROR"){
                alert('Error in calling server side action');
            }
        });
        
		//adds the server-side action to the queue        
        $A.enqueueAction(action);

	},
     getIndustryPicklist: function(component, event , helper) {
        
        var action = component.get("c.PriorityMap");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var industryMap = [];
                for(var key in result){
                    industryMap.push({key: key, value: result[key]});
                }
                component.set("v.PriorityMap", industryMap);
            }
        });
        $A.enqueueAction(action);
    },
    handleCompanyOnChange : function(component, event, helper) {
        var indutry = component.get("v.lot.Priority__c");
       // alert(indutry);
    },
    handleCoompanyOnChange : function(component, event, helper) {
        var indutry = component.get("v.lot.Package_Type__c");
       // alert(indutry);
    },
     Doinit :function(component, event, helper) {
       debugger;
   var action = component.get("c.GetUSerInfo");
        action.setCallback(this, function(response) {
            var state = response.getState();
           // alert('state'+state);
            if (state == "SUCCESS") {
                var storeResponse = response.getReturnValue();
                component.set("v.userInfo", storeResponse);
            }
        });
        $A.enqueueAction(action);
	},
   
    
    getPackagetype: function(component, event , helper) {
        
        var action = component.get("c.PackaetypeMap");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var industryMap = [];
                for(var key in result){
                    industryMap.push({key: key, value: result[key]});
                }
                component.set("v.PackagetypeMap", industryMap);
            }
        });
        $A.enqueueAction(action);
    },
})