({
	GetCount : function(component, event, helper) {
		 var lotrecordId =component.get("v.recordId");
      //  alert('11 '+opprecordId);
		console.log('I am in data');
         var action = component.get("c.count_of_assets");
       action.setParams({
            lotRecordId : lotrecordId
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                var countdd = response.getReturnValue();
                component.set("v.Assethddcount",countdd.AssetsHardDrive);
                              
                component.set("v.Assettptmcount",countdd.AssetsTapeMedia);
                
                component.set("v.DDhddcount",countdd.DDestructionsHardDrive);
                              
                component.set("v.DDtptmcount",countdd.DDestructionsTapeMedia);
                
                component.set("v.hddDiff",countdd.HardDriveDiff);
                if(countdd.HardDriveDiff > 0){
                    component.set("v.alert_HDDdifference_color", "alert_difference");
                    component.set('v.isButtonActive',true);
                    
                }else if(countdd.HardDriveDiff == 0){
                     component.set("v.alert_HDDdifference_color", "back_normal");
                }
                
                
                if(countdd.TapeMediaDiff > 0){
                    component.set("v.alert_TMdifference_color", "alert_difference");
                    component.set('v.isButtonActive',true);
                }else if(countdd.TapeMediaDiff == 0){
                     component.set("v.alert_TMdifference_color", "back_normal");
                    
                }
                if(countdd.TapeMediaDiff == 0 && countdd.HardDriveDiff == 0){
                    component.set('v.isButtonActive',false);
                    component.set('v.iscorrectActive',true);
                    
                }
                              
                component.set("v.tptmdiff",countdd.TapeMediaDiff);
            }
        });
        
        $A.enqueueAction(action); 
       
        }, 
    submitbutton:function(component, event, helper) {
         var lotrecordId =component.get("v.recordId");
       // alert(lotrecordId);
    	 var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url":"/apex/DataDestructionReportVfPage?Id="+lotrecordId
        });
        urlEvent.fire();
	},
    cancelAction:function(component, event, helper){
        $A.get("e.force:closeQuickAction").fire();
    },
    handlecorrection:function(component, event, helper){
        var lotrecordId =component.get("v.recordId");
      //  alert('11 '+opprecordId);
		console.log('I am in data');
         var action = component.get("c.CreateDDRecords");
       action.setParams({
            LotId : lotrecordId
        });
         action.setCallback(this,function(response){
            
            var state=response.getState();
             if(state=="SUCCESS"){
               $A.enqueueAction(component.get('c.GetCount'));
                 
             }
         });
         $A.enqueueAction(action);
       
    }
})