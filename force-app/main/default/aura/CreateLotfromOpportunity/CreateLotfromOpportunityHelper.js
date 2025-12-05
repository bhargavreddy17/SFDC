({
    createRecordd : function (component, event, helper,Opportunityrecord) {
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
                        'Opportunity__c' :component.get("v.recordId"),
                        'Account__c':Opportunityrecord.AccountId ,
                        'Contact__c':Opportunityrecord.Primary_Contact__c,
                        'Lot_Value__c':Opportunityrecord.Amount,
                        'Sales_Rep__c':Opportunityrecord.OwnerId
                    }
                });
                createRecordEvent.fire();
            } 
        });
        $A.enqueueAction(action);
    },
})