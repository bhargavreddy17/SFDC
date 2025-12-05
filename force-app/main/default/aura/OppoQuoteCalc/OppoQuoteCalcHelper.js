({
    callapex: function(component, event, helper) {
        var action = component.get("c.updatestatus");
        action.setParams({
            RecordId : component.get("v.recordId")
            
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            var response =   response.getReturnValue();
            console.log('state ' + state);
            console.log('state ' + response);
            if(state === "SUCCESS") {
                $A.get('e.force:refreshView').fire();
                $A.get("e.force:closeQuickAction").fire();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Success',
                    message: 'Lot has been Received and packages have been created',
                    duration:' 2500',
                    key: 'info_alt',
                    type: 'success',
                    mode: 'pester'
                });
                toastEvent.fire();      
            }else if(state === "ERROR"){
                var errors = action.getError();
                console.log('errors ' + JSON.stringify(errors));
                if(errors) {
                    if(errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
            }else if(status === "INCOMPLETE") {
                alert('No response from server or client is offline.');
            }
        });       
        $A.enqueueAction(action);
    },
    
    handlesubmithelper: function(component, event, helper) {
        try{
            //var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");    
            event.preventDefault();
            console.log('I am in');
            var fields = event.getParam("fields");
            console.log('I am in fields' + JSON.stringify(fields) );
            var MasterItemVal = component.get("v.masteritemval");
            console.log('I am in MasterItemVal' +  MasterItemVal);
            var CategoryConfigval = component.get("v.categoryconfigval");
            console.log('I am in CategoryConfigval' + CategoryConfigval);
            
            if($A.util.isEmpty(MasterItemVal) && $A.util.isEmpty(CategoryConfigval) ){
                
                alert('Please fill Category Config or Master Item ');
                return;
            }
            console.log('I am in');
            
            //fields["Received_Date__c"] =today;  
            component.find("form").submit(fields);
            
            window.setTimeout(
                $A.getCallback(function() {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: 'Quote Calculation has been created',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                    toastEvent.fire(); 
                }), 2500
            );      
            
            
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    handleAttributesEnable: function(component, event, helper){
        //var strPriceHistoryBy = event.getParam("value");
       // alert("1111");
        var strPriceHistoryBy = component.find('radioPriceHistoryBy').get('v.value');
       // alert("strPriceHistoryBy-->"+ strPriceHistoryBy);
        var strCategoryName = component.get("v.categoryObj.Name");
      //  alert("strCategoryName-->" + strCategoryName);
        
        component.set("v.PriceHistoryBy",event.getParam("value"));
        //if(strPriceHistoryBy == "MasterItem"){
        let CategoryField = component.find('CategoryConfig__c');
        CategoryField.set('v.disabled',true);
        
        let letMemorySpeed = component.find('MemorySpeed');
        letMemorySpeed.set('v.disabled',true);
        
        let letMemory_Capacity__c = component.find('Memory_Capacity__c');
        letMemory_Capacity__c.set('v.disabled',true);
        
        let letMemory_Type__c = component.find('Memory_Type__c');
        letMemory_Type__c.set('v.disabled',true);
        
        let letHard_Drive_Speed__c = component.find('Hard_Drive_Speed__c');
        letHard_Drive_Speed__c.set('v.disabled',true);
        
        let letHard_Drive_Type__c = component.find('Hard_Drive_Type__c');
        letHard_Drive_Type__c.set('v.disabled',true);
        
        let letHard_Drive_Capacity__c = component.find('Hard_Drive_Capacity__c');
        letHard_Drive_Capacity__c.set('v.disabled',true);
        
        let letInstalledCPUModel_text = component.find('InstalledCPUModel_text');
        letInstalledCPUModel_text.set('v.disabled',true);
        
        let letInstalledCPUModel_lookup = component.find('InstalledCPUModel_lookup');
        letInstalledCPUModel_lookup.set('v.disabled',true);
        
        
        
        //}
        /*
            (v.categoryObj.Name=='PC - Laptop') 
                                 || (v.categoryObj.Name=='PC - Desktop') 
                                 || (v.categoryObj.Name=='Component - Hard Drive') 
                                 || (v.categoryObj.Name=='Component - Memory')
            */
        /* Do not delete it may be required post converting Master Item to Lookup field
        if(strPriceHistoryBy == "Only_Attributes"){
            let letCategoryConfig = component.find('CategoryConfig__c');
            letCategoryConfig.set('v.disabled',false);
            letCategoryConfig.set('v.required',true);
            
            
            let letMasterItem = component.find('Master_Item__c');
            letMasterItem.set('v.disabled',true);
            letMasterItem.set('v.required',true);
            
        }else
        {
            let letCategoryConfig = component.find('CategoryConfig__c');
            letCategoryConfig.set('v.disabled',true);
            letCategoryConfig.set('v.required',false);
            
            let letMasterItem = component.find('Master_Item__c');
            letMasterItem.set('v.disabled',false);
            letMasterItem.set('v.required',true);
            
        }
        
        */
        if((strPriceHistoryBy == "MasterItem_and_Attributes" || 
            strPriceHistoryBy == "Only_Attributes") && strCategoryName == "Component - Memory" ){
            
            let letMemorySpeed = component.find('MemorySpeed');
            letMemorySpeed.set('v.disabled',false);
            
            let letMemory_Capacity__c = component.find('Memory_Capacity__c');
            letMemory_Capacity__c.set('v.disabled',false);
            
            let letMemory_Type__c = component.find('Memory_Type__c');
            letMemory_Type__c.set('v.disabled',false);
        }
        
        if((strPriceHistoryBy == "MasterItem_and_Attributes" || 
            strPriceHistoryBy == "Only_Attributes") && strCategoryName == "Component - Hard Drive" ){
            
            let letHard_Drive_Speed__c = component.find('Hard_Drive_Speed__c');
            letHard_Drive_Speed__c.set('v.disabled',false);
            
            let letHard_Drive_Type__c = component.find('Hard_Drive_Type__c');
            letHard_Drive_Type__c.set('v.disabled',false);
            
            let letHard_Drive_Capacity__c = component.find('Hard_Drive_Capacity__c');
            letHard_Drive_Capacity__c.set('v.disabled',false);
            
        }
        if((strPriceHistoryBy == "MasterItem_and_Attributes" || 
            strPriceHistoryBy == "Only_Attributes") 
           && (strCategoryName == "PC - Laptop" || strCategoryName == "PC - Desktop" || strCategoryName == "Component - CPU") ){
            var strCPUSearchBy = component.find('radioInstalledCPUSearchBy').get('v.value');
            
         //   alert(strCPUSearchBy);
            //            if (letradioInstalledCPUSearchBy == 'Exact Match')
            
            if (strCPUSearchBy = 'Exact Match'){
                let letInstalledCPUModel_lookup = component.find('InstalledCPUModel_lookup');
                letInstalledCPUModel_lookup.set('v.disabled',false);
                
                
                let letInstalledCPUModel_text = component.find('InstalledCPUModel_text');
                letInstalledCPUModel_text.set('v.disabled',true);
            }
            else
            {
                let letInstalledCPUModel_lookup = component.find('InstalledCPUModel_lookup');
                letInstalledCPUModel_lookup.set('v.disabled',true);
                
                
                let letInstalledCPUModel_text = component.find('InstalledCPUModel_text');
                letInstalledCPUModel_text.set('v.disabled',false);
                
            }
        }
        
        
    }
    
    
})