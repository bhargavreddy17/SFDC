({
	 createRecordd : function (component, event, helper,lotrecord) {
        //debugger;   
        var action = component.get("c.getRecTypeId");
        var recordTypeLabel = component.get("v.recordtypename");
        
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
                       
                        'Account__c':lotrecord.Account__c ,
                        'Contact__c':lotrecord.Contact__c,
                        'Ship_To__c':lotrecord.Ship_To__c,
                        'Ship_To_Address__c':lotrecord.Ship_To_Address__c,
                       // 'Sales_Rep__c':lotrecord.OwnerId,
                        'Pickup_Address__c':lotrecord.Pickup_Address__c,
                        'Customer_Expectation__c':lotrecord.Customer_Expectation__c
                       // 'Shipping_Vendor__c':lotrecord.Shipping_Vendor__c
                        
                    }
                });
                createRecordEvent.fire();
            } 
        });
        $A.enqueueAction(action);
    },
})