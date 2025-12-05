({
    doInit : function(c, e, h) {
        try{
            h.doInitHelper(c, e, h);
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    cancelClick : function(c, e, h){
        h.closeModal(c, e, h);
    },
    
    saveClick : function(c, e, h){
        try{
            var allValid = c.find('input-field').reduce(function (validSoFar, inputCmp) {
                inputCmp.showHelpMessageIfInvalid();
                return validSoFar && inputCmp.get('v.validity').valid;
            }, true);
            
            if(! allValid){
                return;
            }
            if(c.get("v.isResale")){
                h.saveAssetDetails(c, e, h);
                return;
            }
            let isAssetValid = h.checkAssetValidity(c, e, h);
            if(isAssetValid){
                h.saveAssetDetails(c, e, h);
            }
        } catch(ex){
            console.log(ex.message);
        }
    }
    
})