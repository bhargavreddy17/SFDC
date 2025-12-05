({
	getValues : function (component) {
        //debugger;
        var record = component.get("v.record");
        var subheading = '';
        for(var i=0; i<component.get("v.subHeadingFieldsAPI").length; i++ ){
            if(record[component.get("v.subHeadingFieldsAPI")[i]]){
                subheading = subheading + record[component.get("v.subHeadingFieldsAPI")[i]] + ' - ';
            }
        }
        subheading = subheading.substring(0,subheading.lastIndexOf('-'));
        component.set("v.subHeadingFieldValues", subheading);
    },
     
    handleSelect : function (component,event) {
        var chooseEvent = component.getEvent("lookupSelect");
        chooseEvent.setParams({
            "recordId" : component.get("v.record").Id,
            "recordName":component.get("v.record").Name,
            //Adding More values Abhishek
            "ManufacturerName":component.get("v.record").Manufacturer__c,
            "DefaultDispositionName":component.get("v.record").Default_Disposition__c,
            "SubCategoryName":component.get("v.record").Sub_Category__c,   
            "CategoryName":component.get("v.record").Category__c,
   
            
        });
        chooseEvent.fire();
    }
})