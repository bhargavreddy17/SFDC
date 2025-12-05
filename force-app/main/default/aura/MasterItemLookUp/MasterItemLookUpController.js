({
	 handleSearchRecords : function (component, event, helper) {
         debugger;
        var searchText = component.find("searchinput").get("v.value");
        if(searchText){
            helper.searchRecord(component,searchText);
        }else{
            helper.searchRecord(component, '');
        }
    },
     
    handleLookupSelectEvent : function (component, event, helper) {
        var selectedRecordId = event.getParam("recordId");
        var selectedrecordName = event.getParam("recordName");
        // Added MOre values Emp 1100
        var ManufacturerName = event.getParam("ManufacturerName");
        var DefaultDispositionName = event.getParam("DefaultDispositionName");
        var SubCategoryName = event.getParam("SubCategoryName");  
         var CategoryName = event.getParam("CategoryName");
        // End ++
        
        component.set("v.selectedRecordId", selectedRecordId);
        component.set("v.selectedRecordName", selectedrecordName);
        // Added By Emp1100 
         component.set("v.DefaultDispositionName", DefaultDispositionName);
         component.set("v.ManufacturerName", ManufacturerName);
         component.set("v.SubCategoryName", SubCategoryName);
          component.set("v.CategoryName", CategoryName);
        
        //ENd Emp 1100 
        
        helper.toggleLookupList(component, false, 'slds-combobox-lookup', 'slds-is-open');
    },
     
    hideList :function (component,event,helper) {
        window.setTimeout(
            $A.getCallback(function() {
                if (component.isValid()) {
                    helper.toggleLookupList(component, false, 'slds-combobox-lookup','slds-is-open');
                }
            }), 200
        );
    }
})