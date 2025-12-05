({
	doInit: function(component, event, helper) {
        //Call apex class method
       	component.set('v.dtcolumns', [
            {label: 'Master Item', fieldName: 'assetObj', type: 'text'},
            {label: 'Quote Calculation Quantity', fieldName: 'QuoteCount', type: 'text'},
            {label: 'Quote Unit Value', fieldName: 'AvgQuoteUnitValue', type: 'text'},
            {label: 'Asset Quantity', fieldName: 'AssetCount', type: 'text'},
            {label: 'Asset Average Price', fieldName: 'AvgSoldPrice', type: 'text'},

        ]);
       
        var action = component.get('c.getMasterItems');
        
         action.setParams
        ({
            recordId: component.get("v.recordId")
        });
        
        action.setCallback(this, function(response) {
            //Get state of response
            var state = response.getState();
            
            if (state === "SUCCESS") {
            	console.log('dfdf-'+response.getReturnValue());
                //Set result in accList attribute on component.
                component.set('v.accList', response.getReturnValue());
            	component.set('v.dtObj', response.getReturnValue());            
                helper.doInithelper(component, event, helper);
            }
        });
        $A.enqueueAction(action);
    }
})