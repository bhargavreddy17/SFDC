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
                       || response.assetObj.Asset_Stage__c == "Resale"){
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
                        let {value} = option;
                        if(response.assetObj.Asset_Stage__c == "Resale"){
                            if(value == "Consumed" || value == "Not Found"){
                                stageOptions.push(option);
                            }
                        } else if(value == "Resale" || value == "Recycle"){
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
                if(response.assetR2StatusOptions){
                    c.set("v.assetR2StatusOptions", response.assetR2StatusOptions);
                }
                if(response.assetDestructiveOptions){
                    c.set("v.assetDestructiveOptions", response.assetDestructiveOptions);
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
        let dataDestruction = assetObj.Model__r.Data_Destruction__c;
        let {Asset_Stage__c, Condition__c} = assetObj;
        //  console.log(dataDestruction + '--' + Asset_Stage__c + '--' + Condition__c + '--' + c.get("v.hasDestructionItem"));
        
        if(dataDestruction){
            if(Condition__c == 'Used'){
                if(Asset_Stage__c == 'Resale') {
                    let {Destruction_Override__c, R2_Status__c} = assetObj;
                    if(c.get("v.hasDestructionItem") == false){
                        if(R2_Status__c == undefined || R2_Status__c == ''){
                            h.showToast(c, e, h, 'Error', 'Please select R2 Status', 'error');
                            return false;
                        }
                        if(Destruction_Override__c == undefined || Destruction_Override__c == ''){
                            h.showToast(c, e, h, 'Error', 'Please select Destruction Override', 'error');
                            return false;
                        }
                    }
                } else if(Asset_Stage__c == 'Recycle'){
                    if(assetObj.Model__r.Category__c == 'Component' && assetObj.Model__r.Sub_Category__c == 'Hard Drive	'){
                        h.showToast(c, e, h, "Error", "Hard Drive cannot be recycled directly", "error");
                        return false;
                    }
                }
            }
        }
        
        if(Condition__c == "New" && Asset_Stage__c == "Recycle"){
            h.showToast(c, e, h, "Error", "New asset cannot be recycled", "error");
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