({
    CreateContact : function (component, event, helper,ContactRecord) {
        //debugger;   
        var action = component.get("c.getRecTypeId");
        var recordTypeLabel = component.find("selectid").get("v.value");
        
        // alert('Seelcted record type id '+recordTypeLabel);
        action.setParams({
            "recordTypeLabel": recordTypeLabel
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var createRecordEvent = $A.get("e.force:createRecord");
                var RecTypeID  = response.getReturnValue();
                //  alert('Record type IDD'+RecTypeID);
                createRecordEvent.setParams({
                    "entityApiName": "Lot__c",
                    "recordTypeId" : RecTypeID,
                    "defaultFieldValues": {
                        'Contact__c' :component.get("v.recordId"),
                        'Account__c':ContactRecord.AccountId ,
                        'Sales_Rep__c':ContactRecord.OwnerId
                    }
                });
                createRecordEvent.fire();
            } 
        });
        $A.enqueueAction(action);
    },
})