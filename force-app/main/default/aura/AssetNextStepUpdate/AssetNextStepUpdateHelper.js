({
    
    callServer : function(c, method, callback, params){
        try{
            let action = c.get(method);
            if(params){
                action.setParams(params);
            }
            action.setCallback(this, function(response){
                let state = response.getState();
                if(state == "SUCCESS"){
                    callback.call(this, response.getReturnValue());
                } else if(state == "ERROR"){
                    if(c.get("v.isActive")){
                        c.set("v.isActive", false)
                        alert("Try Again");
                    }
                    let errors = response.getError();
                    if(errors){
                        console.log("Errors :: " + JSON.stringify(errors));
                        if(errors[0] && errors[0].message){
                            throw new Error("Error :: " + errors[0].message);
                        } else{
                            throw new Error("unknown error");
                        }
                    }
                }
            }); $A.enqueueAction(action);
        } catch(error){
            console.log(error.message);
        }
    },
    
    doInitHelper : function(c, e, h) {
        try{
            h.toggleSpinner(c, e, h); 
            
            h.callServer(c, "c.initializeScreen", function(response){
                h.toggleSpinner(c, e, h);
                //console.log(JSON.stringify(response));
                if(response.assetObj){
                    c.set("v.assetObj", response.assetObj);
                    c.set("v.currentStage", response.assetObj.Asset_Stage__c);
                    if(response.assetObj.Asset_Stage__c == "Testing And Data Destruction"
                       || response.assetObj.Asset_Stage__c == "Resale" || response.assetObj.Asset_Stage__c == "QC"){
                        if(response.assetObj.Asset_Stage__c == "Resale"){
                            c.set("v.isResale", true);
                        }
                        c.set("v.isActionRequired", true);
                    } else{
                        c.set("v.isActionRequired", false);
                        return;
                    }
                }
                if(response.assetStageOptions){
                    let stageOptions = [];
                    for(let option of response.assetStageOptions){
                        console.log('option',option);
                        let {value} = option;
                        if(response.assetObj.Asset_Stage__c == "Resale"){
                            if(value == "Consumed" || value == "Not Found"){
                                stageOptions.push(option);
                            }
                        }else if(response.assetObj.Asset_Stage__c == "QC"){
                            if(value == "Resale" || value == "Recycle"){
                                stageOptions.push(option);
                            }
                        } else if(value == "QC" || value == "Recycle"){
                            stageOptions.push(option);
                        }
                        
                    }
                    c.set("v.assetStageOptions", stageOptions);
                }
                if(response.hasDestructionItem == true){
                    c.set("v.hasDestructionItem", true);
                } else{
                    c.set("v.hasDestructionItem", false);
                }
                
                
            },{
                "recordId" : c.get("v.recordId")
            });
        } catch(ex){
            console.log(ex.message);
            if(c.get("v.showSpinner")){
                h.toggleSpinner(c, e, h);
            }
        }
    },
    
    checkAssetValidity : function(c, e, h){

        let assetObj = c.get("v.assetObj");
        let {Condition__c} = assetObj
        let assetdefect =assetObj.Defects__c;
        console.log('assetObj.Defects__c--',assetObj.Defects__c);
        let assetStage = c.find("Next_Step").get("v.value");
        let DestructionOverride =(c.find("Destruction_Override__c") ? c.find("Destruction_Override__c").get("v.value"):'');
        //let DestructionOverride = c.find("Destruction_Override__c").get("v.value");
        //let r2Status = c.find("R2_Status__c").get("v.value");
        let r2Status = (c.find("R2_Status__c") ? c.find("R2_Status__c").get("v.value"):'');

        let dataDestruction = assetObj.Model__r.Data_Destruction__c;
        
        /*
        alert(Condition__c);
        alert(assetStage);
        alert("DestructionOverride-->"+DestructionOverride);
        alert("r2Status"+r2Status);
        alert("dataDestruction-->" + dataDestruction)
        alert("HasDateDestruction-->"+c.get("v.hasDestructionItem"));
        */
        //let {Asset_Stage__c, Condition__c} = assetObj;
        //  console.log(dataDestruction + '--' + Asset_Stage__c + '--' + Condition__c + '--' + c.get("v.hasDestructionItem"));
        
        if(dataDestruction){
            if(Condition__c == 'Used'){
                if(assetStage == 'Resale') {
                    //let {Destruction_Override__c, R2_Status__c} = assetObj;
                    
                        if(r2Status == undefined || r2Status == ''){
                            h.showToast(c, e, h, 'Error', 'Please select R2 Status', 'error');
                            return false;
                        }

                    if(c.get("v.hasDestructionItem") == false){
                        if(DestructionOverride == undefined || DestructionOverride == ''){
                            h.showToast(c, e, h, 'Error', 'There is no Data Destruction record, please select Destruction Override', 'error');
                            return false;
                        }
                    }
                } else if(assetStage == 'Recycle'){
                    if(assetObj.Model__r.Category__c == 'Component' && assetObj.Model__r.Sub_Category__c == 'Hard Drive	'){
                        h.showToast(c, e, h, "Error", "Hard Drive cannot be recycled directly", "error");
                        return false;
                    }
                }
            }
        }
        
        if(Condition__c == "New" && assetStage == "Recycle"){
            h.showToast(c, e, h, "Error", "New asset cannot be recycled", "error");
            return false;
        }
        if((assetdefect ==null || assetdefect =='') && (assetStage == "Recycle")){
            h.showToast(c, e, h, "Error", "Asset must have defect", "error");
            return false;
        }
        return true;
    },
    
    saveAssetDetails : function(c, e, h){
        h.toggleSpinner(c, e, h); 
        
        h.callServer(c, "c.updateAssetDetails", function(response){
            h.toggleSpinner(c, e, h);
            if(response.error){
                h.showToast(c, e, h, 'Error', response.error, 'error');
            } else{
                h.showToast(c, e, h, 'Success', "Status Updated", 'success');
                $A.get('e.force:refreshView').fire();
                h.closeModal(c, e, h);
            }
            
        },{
            "assetObj" : c.get("v.assetObj")
        });
    },
    
    closeModal : function(c, e, h){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();  
    },
    
    toggleSpinner : function(c, e, h){
        c.set("v.showSpinner", ! c.get("v.showSpinner"));
    },
    
    showToast : function(c, e, h, title, msg, type){
        var toastEvent = $A.get("e.force:showToast");
        if(toastEvent){
            toastEvent.setParams({
                title : title,
                message: msg,
                duration:'5000',
                type: type,
                mode: 'pester'
            });
            toastEvent.fire();
        } else{
            alert(msg);
        }
    },
})