({
    doInit : function(c, e, h){
        try{
            h.doInitHelper(c, e, h);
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
    }
})