({
    
    
     doInit : function(c, e, h) {
        try{
           // h.toggleSpinner(c, e, h);
            h.callServer(c, "c.getInitData", function(response){
                if(c.get("v.showSpinner")){
                   // h.toggleSpinner(c, e, h);
                }
                console.log(JSON.stringify(response));
                if(response.defectOptions && response.defectOptions.length > 0){
                    c.set("v.defectOptions", response.defectOptions);
                    c.set("v.hasDefectOptions", true);
                    
                }
                if(response.assetObj){
                    c.set("v.assetObj", response.assetObj);
                    if(response.assetObj.Defects__c){
                        console.log('Inside Response Pradeep');
                        c.set("v.selectedValues", response.assetObj.Defects__c.split(';'));
                    }
                }
                 if(response.CatConfig_Obj){
                    c.set("v.categoryObj", response.CatConfig_Obj);
                    c.set("v.displayContent", true);
                }
            },{
                "recordId" : c.get("v.recordId")
            });
        } catch(ex){
            if(c.get("v.showSpinner")){
              //  h.toggleSpinner(c, e, h);
            }
        }
    },
    
    handleChange : function(c, e, h){
        try{
            c.set("v.assetObj.Defects__c", e.getParam("value").toString().replaceAll(',' , ';'));
            if(c.get("v.assetObj.From_Securaze__c")===true){
                return;
            }
            //defectsfield
            console.log(' e.getParam("value")', e.getParam("value").toString());
            console.log(e.getParam("value").toString().includes('tuta h'));
            if(e.getParam("value").toString().includes('No Power')){
                c.set("v.System_Powers_On",'No');
            }else{
                c.set("v.System_Powers_On",'Yes');
            }
            if(e.getParam("value").toString().includes('Keyboard Malfunction')){
                c.set("v.Keyboard_Test",'');
            }
            else{
                c.set("v.Keyboard_Test",'All Keys Worked');
            }
            if(e.getParam("value").toString().includes('No Keyboard') || e.getParam("value").toString().includes('Keyboard: Total Failure') || e.getParam("value").toString().includes('Missing Key(s)') || e.getParam("value").toString().includes('Keyboard Partial Failure')){
                c.set("v.Keyboard_Test",'>3 Keys did not work');
            }
            else{
                c.set("v.Keyboard_Test",'All keys worked');
            }
            if(e.getParam("value").toString().includes('Touchpad Non-functional')){
                if(c.get("v.categoryObj.Category__c")=='PC - Desktop' || c.get("v.categoryObj.Category__c")=='PC - Thin Client'){
                    c.set("v.Mouse_Pointer_Works",'');
                }else{
                	c.set("v.Mouse_Pointer_Works",'Does Not Work');
                }
            }
            else{
                c.set("v.Mouse_Pointer_Works",'Works');
            }
            if(e.getParam("value").toString().includes('Missing Ram')){
                c.set("v.Detects_All_Installed_Memory",'No');
            }
            else{
                 c.set("v.Detects_All_Installed_Memory",'Yes');
            }
            if(e.getParam("value").toString().includes('No Power')){
                c.set("v.Detects_CPU_without_Errors",'No');
            }else{
                 c.set("v.Detects_CPU_without_Errors",'Yes');
            }
            if(e.getParam("value").toString().includes('Hard Drive Malfunction') || e.getParam("value").toString().includes('Missing Hard Drive')){
                c.set("v.System_Tested_with_Hard_Drive",'No');
            }
            else{
                 c.set("v.System_Tested_with_Hard_Drive",'Yes');
            }
            
            if(e.getParam("value").toString().includes('Battery Missing')){
                console.log('Line 80');
                if(c.get("v.categoryObj.Category__c")=='PC - Desktop' || c.get("v.categoryObj.Category__c")=='PC - Thin Client'){
                    c.set("v.Has_Battery",'Desktop');
                }else{
                    console.log('Line 84');
                	c.set("v.Has_Battery",'No');
                    }
            }
            else{
                 c.set("v.Has_Battery",'Yes');
            }
            if(e.getParam("value").toString().includes('Screen') || e.getParam("value").toString().includes('Display')){
                 if(c.get("v.categoryObj.Category__c")=='PC - Desktop' || c.get("v.categoryObj.Category__c")=='PC - Thin Client'){
                    c.set("v.Screen_Test",'Desktop');
                }else{
                	c.set("v.Screen_Test",'');
                    console.log('Line 109');
                }
                console.log('Line 110');
            }
            else{
                console.log('Line 112');
                 c.set("v.Screen_Test",'No lines or damage');
                console.log('Line 115');
            }
        } catch(ex){
            console.log(ex.message);
        }
    },
    
	enabledEditMode : function(c, e, h){
        c.set("v.editMode", true);
    },
    
    disableEditMode : function(c, e, h){
        c.set("v.editMode", false);
    },
    
    handleSubmit : function(c, e, h){
        c.set("v.showSpinner", true);
    },
    
    handleSuccess : function(c, e, h) {
        c.set("v.editMode", false);
    },
    
    handleLoad : function(c, e, h){
        try{
            c.set("v.showSpinner", true);
            window.setTimeout(
                $A.getCallback(function() {
                    c.set("v.showSpinner", false);
                }), 1000
            );
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    handleSectionToggle: function (cmp, event) {
        var openSections = event.getParam('openSections');

        if (openSections.length === 0) {
            cmp.set('v.activeSectionsMessage', "All sections are closed");
        } else {
            cmp.set('v.activeSectionsMessage', "Open sections: " + openSections.join(', '));
        }
    },
    
        handleOnSubmit : function(component, event, helper) {
        try{
            event.preventDefault();
            //var fields = event.getParam("fields");
            //component.find("form").submit(fields);
            component.find("form").submit();
            
        } catch(ex){
            console.log(ex.message);
        }
        $A.get("e.force:closeQuickAction").fire();
        
    },
    
        cancelAction:function(component, event, helper){
        //$A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    
    changeSystemPower:function(component, event, helper){
        console.log('I am in' + event.getParam('value') +' '+ component.get("v.categoryObj.Category__c"));
        var category= component.get("v.categoryObj.Category__c");
        try{
        if(event.getParam('value')== "No"){
            if(category== 'PC'){
                component.find("KeyboardTest__c").set("v.value", "Unable to Test");
                component.find("MousePointerWorks__c").set("v.value", "Does Not Work");
                component.find("DetectsAllInstalledMemory__c").set("v.value", "No");
                component.find("DetectsCPUWithoutErrors__c").set("v.value", "No");
                component.find("TestedWithHardDrive__c").set("v.value", "No");
                component.find("HasBattery__c").set("v.value", "No");
                component.find("ScreenTest__c").set("v.value", "Screen does not display");
                component.find("AppNameUsedTestSystem__c").set("v.value", "Onboard OS");
            }else if(category== 'Networking'){
                component.find("InterfaceMethod__c").set("v.value", "Will not Interface");
                component.find("OSIntact__c").set("v.value", "No");
                component.find("FactoryResetPossible__c").set("v.value", "No");
                component.find("NetworkingPortsFunctional__c").set("v.value", "<= 3/4 licensed ports");
                
            }else if(category== 'Mobile'){
                component.find("TouchScreenFunctional__c").set("v.value", "No");
                component.find("MousePointerWorks__c").set("v.value", "Does Not Work");
                component.find("DetectsAllInstalledMemory__c").set("v.value", "No");
                component.find("DetectsCPUWithoutErrors__c").set("v.value", "No");
                 component.find("AppNameUsedTestSystem__c").set("v.value", "Onboard OS");
                
            }
            
        }
        }
        catch(e){
            console.log('error ' + e)
        }
    }

})