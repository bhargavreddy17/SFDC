({
    doInitHelper : function(c, e, h){
        h.toggleSpinner(c, e, h);
        var action = c.get("c.getInitData");
        action.setCallback(this, function(response) {
            h.toggleSpinner(c, e, h);
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                
                if(result.industryOptions){
                    var ManufacturerMap = [];
                    for(var key in result.industryOptions){
                        ManufacturerMap.push({key: key, value: result.industryOptions[key]});
                    }
                    c.set("v.ManufacturerMap", ManufacturerMap);
                }
                
                if(result.dispositionOptions){
                    var DispositionMap = [];
                    for(var key in result.dispositionOptions){
                        let val = result.dispositionOptions[key];
                        if(val == 'Resale' || val == 'Testing And Data Destruction' || val == 'Recycle'  || val == 'Part Harvest - Recycle' || val == 'Part Harvest - Resale'){
                           DispositionMap.push({key: key, value: val}); 
                        }
                        
                    }
                    c.set("v.DispositionMap", DispositionMap);
                }
                
                if(result.hardDriveTypeOptions){
                    var ManufacturerMap = [];
                    for(var key in result.hardDriveTypeOptions){
                        ManufacturerMap.push({key: key, value: result.hardDriveTypeOptions[key]});
                    }
                    c.set("v.HarddriveMap", ManufacturerMap);
                }
                
                if(result.memoryTypeOptions){
                    var ManufacturerMap = [];
                    for(var key in result.memoryTypeOptions){
                        ManufacturerMap.push({key: key, value: result.memoryTypeOptions[key]});
                    }
                    c.set("v.MemoryTypeMap", ManufacturerMap);
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    setMasterItemAttributes : function(c, e, h, CatSubcatcong){
        if(CatSubcatcong.IsHard_Drive_Capacity__c){
            c.set("v.MasterItemAttri.IsPermanent_MasterItemAttri__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_MasterItemAttri__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Speed__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Speed__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Speed__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Type__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_type__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_type__c", false);
        }
        
        if(CatSubcatcong.IsScreen_Size__c){
            c.set("v.MasterItemAttri.IsPermanent_Screen_Size__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Screen_Size__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Speed__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Speed__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Speed__c", false);
        }
        
        if(CatSubcatcong.IsSODIMM__c){
            c.set("v.MasterItemAttri.IsPermanent_SODIMM__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_SODIMM__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Capacity__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Capacity__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Capacity__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Size__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Size__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Size__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Type__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Type__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Type__c", false);
        }
        
    },
    
    showToast : function(c, e, h, title, msg, type){
        var toastEvent = $A.get("e.force:showToast");
        if(toastEvent){
            toastEvent.setParams({
                title : title,
                message: msg,
                duration:' 5000',
                type: type,
                mode: 'pester'
            });
            toastEvent.fire();
        }
    },
    
    toggleSpinner : function(c, e, h){
        c.set("v.showSpinner", ! c.get("v.showSpinner"));
    },
    
})