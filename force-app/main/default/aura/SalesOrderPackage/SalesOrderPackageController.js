({
    
    getSOPackages : function(component, event, helper){
        
         component.set('v.dtcolumns', [
            {label: 'SKU', fieldName: 'SKU__c', type: 'text'},
            {label: 'Name', fieldName: 'Name', type: 'text'},          
            {label: 'Serial Number', fieldName: 'Serial_Number__c', type: 'text'}
           
           
        ]);
       
        var action = component.get("c.getSOPackageList");
        
        
        action.setParams({
            recordId : component.get("v.recordId")
        });
        action.setCallback(this, function(result){
           var SOPackages = result.getReturnValue();
           console.log("SOPackage-->"+SOPackages);
           component.set("v.pkgObject",SOPackages);

            /*component.set("v.pkgObj",{'sobjectType':'SO_Package__c'
                , 'Name' :'abc'
                             , 'Package_Length__c': 1
                             , 'Package_Height__c': 2
                             , 'Package_Width__c': 3
                             , 'Weight__c': 4});*/
            
        });
        $A.enqueueAction(action);
    },
    
 
    CreateSOItemRecord : function(component, event, helper){
        component.set("v.ShowLookup",false);
        component.set("v.ShowFields",true);
    },
    
    newPackage : function(component, event, helper){
      component.set("v.newPackage", true);
      component.set("v.packageExists", false);
      var action = component.get("c.getSOPackageListsize");
        action.setParams({
            recordId : component.get("v.recordId")
        });  
        action.setCallback(this, function(result){
           var SOPackages = result.getReturnValue();
            var assetno = parseInt(SOPackages[0].noodpackage)+parseInt(1);
            console.log('SOPackages'+SOPackages);
     	 component.set("v.pkgObj",{'sobjectType':'SO_Package__c'
                , 'Name' :SOPackages
                             , 'Package_Length__c': ''
                             , 'Package_Height__c': ''
                             , 'Package_Width__c': ''
                             , 'Weight__c': ''});
             });
        $A.enqueueAction(action);
            
    },
    
    keyCheck : function(component, event, helper){
        if (event.keyCode === 13) {
            //debugger;
            var action = component.get("c.verifySerialNo");
            var SerialNumber = component.get("v.SerialNumber");
            
            action.setParams({
                SerialNumber : SerialNumber,
                recordId : component.get("v.recordId")
            });
            
            action.setCallback(this, function(response){
                debugger;
                var status = response.getState();
                if(status == "SUCCESS"){
                    var bol = response.getReturnValue();
                   // alert(bol);
                    if(bol== "Message3"){
                        helper.updateAssetPackage(component, event, helper);
                        helper.getAssetsInPackagehelper(component,event,helper);
                        helper.showToastSuccess(component, event, helper,"SO Item Saves Successfully");
                        component.set("v.SerialNumber", '');
                        
                    }
                    else if(bol=="Message1"){
                        helper.showToastError(component, event, helper, "Serial Number or Id does not Exists");     
                    }
                        else if(bol=="Message2"){
                            helper.showToastError(component, event, helper, "Serial Number or Id is already allocated ");     
                        }
                    
                }
                else if(state == "ERROR"){
                    alert('please try again ');
                }
            });
            
            $A.enqueueAction(action);
        }
    },
    
    
    createPackage :function(component, event, helper){
        //debugger;
        var packageObj = component.get("v.pkgObj");
        var RecordId = component.get("v.recordId");
        
        if($A.util.isEmpty(packageObj.Name) || $A.util.isUndefined(packageObj.Name)){
            //alert('Name is Required');
            var input = component.find("pkgName");
            input.focus();
            //input.set("v.errors", [{message:"Package Name is required"}]);
            return;
        }            
       if($A.util.isEmpty(packageObj.Package_Length__c) || $A.util.isUndefined(packageObj.Package_Length__c)){
            var input = component.find("pkgLength");
            input.focus();
            //input.set("v.errors", [{message:"Package Length is required"}]);
            return;
        }
        
        if($A.util.isEmpty(packageObj.Package_Height__c) || $A.util.isUndefined(packageObj.Package_Height__c)){
            var input = component.find("pkgHeight");
            input.focus();
            return;
        }
        if($A.util.isEmpty(packageObj.Package_Width__c) || $A.util.isUndefined(packageObj.Package_Width__c)){
            var input = component.find("pkgWidth");
            input.focus();
            return;
        }
        if($A.util.isEmpty(packageObj.Weight__c) || $A.util.isUndefined(packageObj.Weight__c)){
            var input = component.find("pkgWeight");
            input.focus();
            return;
        }
        //Calling the Apex Function
        var action = component.get("c.createRecord");
        
        //Setting the Apex Parameter
        action.setParams({
            RecordId :component.get("v.recordId"),
            Sopackage : packageObj
        });

        action.setCallback(this,function(a){
            var state = a.getState();
            if(state == "SUCCESS"){
                component.set("v.soPackageName",packageObj.Name);
                component.set("v.packageObj",'');
                component.set("v.SOPackageID",a.getReturnValue());
                component.set("v.ShowFields",false);
                
                //component.find("salesorderPackage").set("v.value",a.getReturnValue());

                var a = component.get('c.getSOPackages');
        		$A.enqueueAction(a);
                
                var back = component.get('c.Back');
                $A.enqueueAction(back);
                
            } else if(state == "ERROR"){
                alert('Error in calling server side action');
            }
        });
        $A.enqueueAction(action);
    },
    
    getAssetsInPackage : function(component,event,helper) {
        //PackageId-->'+component.get("v.SOPackageID"));
      helper.getAssetsInPackagehelper(component,event,helper);
      helper.getPkgInfo(component,event,helper);
        
    },
    
    getLocationItemsInPackage : function(component,event,helper) {
        //alert('update');
        	var LocationId= component.get("v.LocationId");       
            var action = component.get("c.addLocationAssets");
             var SOPackageID = component.get("v.SOPackageID");
            
        	if(!SOPackageID){
            helper.showToastError(component, event, helper, "Please Select Package"); 
            return;
        	}
        
     
            action.setParams({
                LocationId : LocationId,
                recordId : component.get("v.recordId"),
                SOPackageID : SOPackageID
            });
            
            action.setCallback(this, function(response){
                
                var status = response.getState();
                console.log(JSON.stringify(status));
                if(status == "SUCCESS"){
                   helper.getAssetsInPackagehelper(component,event,helper);
                    helper.showToastSuccess(component, event, helper,"Location Items Saves Successfully");
                    component.set("v.ShowSOTable",true);
                }
                else if(state == "ERROR"){
                    alert('please try again ');
                }
            });
            
            $A.enqueueAction(action);
        
    },
    
    
    Back :function(component,event,helper) {
      component.set("v.newPackage", false);
      component.set("v.packageExists", true);
      helper.getPkgInfo(component,event,helper);
        
        //component.set("v.ShowFields",false);
        //$A.get("e.force:closeQuickAction").fire() ;
        
    },
    
    ShowLookupc:function(component,event,helper) {
        component.set("v.ShowFields",false);
        component.set("v.ShowLookup",true);
    }
    
    
})