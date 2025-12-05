({
	 handleSearchRecords : function (component, event, helper) {
         //debugger;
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
        var recordfrom = event.getParam("recordfrom");
        // End ++
        
        component.set("v.selectedRecordId", selectedRecordId);
        component.set("v.selectedRecordName", selectedrecordName);
        // Added By Emp1100 
         component.set("v.DefaultDispositionName", DefaultDispositionName);
         component.set("v.ManufacturerName", ManufacturerName);
         component.set("v.SubCategoryName", SubCategoryName);
         component.set("v.CategoryName", CategoryName);
         component.set("v.recordfrom", recordfrom);
        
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
    },
    
    addCpu: function(component,event,helper){
        console.log('I am in');
        component.set("v.showcpumodelopen",true);
    },
    
    hideCpuModel: function(component,event,helper){

        component.set("v.showcpumodelopen",false);

    },
    
    updateCPU:function(component,event,helper){
       
        var updatedRecord = JSON.parse(JSON.stringify(event.getParams())); 
        console.log('onsuccess: ', updatedRecord.id);
        console.log('onsuccess: ', updatedRecord.fields.Name.value);
        component.set("v.selectedRecordId", updatedRecord.id);
        component.set("v.selectedRecordName", updatedRecord.fields.Name.value);
        helper.toggleLookupList(component, false, 'slds-combobox-lookup', 'slds-is-open');
        component.set("v.showcpumodelopen",false);

    },
    
    errorInformation:function(component,event,helper){
        console.log('onerror: ');
    }
})