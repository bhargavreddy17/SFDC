({
	doInit : function(c, e, h) {
        try{
            h.doInitHelper(c, e, h);
        } catch(ex){
            
        }
	},
    
    cancelClick : function(c, e, h){
        h.closeModal(c, e, h);
    },
    
    saveClick : function(c, e, h){
        try{
            c.set("v.assetObj.Asset_Stage__c", "Not Found");
            h.saveAssetDetails(c, e, h);
        } catch(ex){
            
        }
    },
})