({
    doInit : function(c, e, h) {
        try{
            h.toggleSpinner(c, e, h);
            h.callServer(c, "c.getInitData", function(response){
                if(c.get("v.showSpinner")){
                    h.toggleSpinner(c, e, h);
                }
                console.log(JSON.stringify(response));
                if(response.defectOptions && response.defectOptions.length > 0){
                    c.set("v.defectOptions", response.defectOptions);
                    c.set("v.hasDefectOptions", true);
                    
                }
                if(response.assetObj){
                    c.set("v.assetObj", response.assetObj);
                    if(response.assetObj.Defects__c){
                        c.set("v.selectedValues", response.assetObj.Defects__c.split(';'));
                    }
                }
            },{
                "recordId" : c.get("v.recordId")
            });
        } catch(ex){
            if(c.get("v.showSpinner")){
                h.toggleSpinner(c, e, h);
            }
        }
    },
    
    handleChange : function(c, e, h){
        try{
            c.set("v.assetObj.Defects__c", e.getParam("value").toString().replace(',' , ';'));
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    saveClick : function(c, e, h){
        try{
            if(c.get("v.assetObj.Defects__c") != undefined){
                h.toggleSpinner(c, e, h);
                h.callServer(c, "c.updateAssetRecord", function(response){
                    if(c.get("v.showSpinner")){
                        h.toggleSpinner(c, e, h);
                    }
                    if(response == 'success'){
                        h.showToast(c, e, h, 'Success', 'Record Saved', 'success');
                        h.closeModal(c, e, h);
                    } else{
                        h.showToast(c, e, h, 'Error', response, 'error');
                    }
                    
                    console.log(JSON.stringify(response));
                },{
                    "assetObj" : c.get("v.assetObj")
                });
            }
        } catch(ex){
            console.log(ex.message);
            if(c.get("v.showSpinner")){
                h.toggleSpinner(c, e, h);
            }
        }
    },
    
    cancelClick : function(c, e, h){
        h.closeModal(c, e, h);
    }
})