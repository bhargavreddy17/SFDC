({
    GetMasterItemDetails : function(component, event, helper) {
        var MIRecordId= component.get("v.MIRecordId");
        var action = component.get("c.findMasterItemAttribute");
        action.setParams({
            MIRecordId : MIRecordId
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                var MasterItemAttri = response.getReturnValue();
                component.set("v.MasterItemAttri",MasterItemAttri);
                let {Default_Disposition__c} = MasterItemAttri;
                
                if(Default_Disposition__c == "Part Harvest - Resale"){
                    component.set("v.nextstageValue", "Testing And Data Destruction");
                    component.find('ddNextstage').set('v.value', "Testing And Data Destruction");
                }
                if(Default_Disposition__c == "Part Harvest - Recycle"){
                    component.set("v.nextstageValue", "Recycle");
                    component.find('ddNextstage').set('v.value', "Recycle");
                }
                if(Default_Disposition__c== "Wrong Part No"){
                    component.set("v.backGroundColour", "changebackground");
                    console.log("here " + component.get("v.backGroundColour"));
                }
            }
        });
        
        $A.enqueueAction(action);
        
    },
    
   	GetWFHAssets : function(component, event, helper){
      	
        var LPackagerecordID= component.get("v.selectedRecordIdofLot");
        var action = component.get("c.getWFHPackageAssets");
        action.setParams({
            LPackagerecordID : LPackagerecordID
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                var wfhassetsItem = response.getReturnValue();
                console.log('wfhassetsItem--'+wfhassetsItem);
                component.set("v.WFHAssets",wfhassetsItem);
                
                if(wfhassetsItem.length==0){ 
                	component.set("v.WFHAssetId", '');
                }
                
                
            }
        });
        
        $A.enqueueAction(action); 
    },
    
    create : function(component, event, helper) {
        //debugger;
        
        //  component.set("v.showSpinner",true);
        console.log('Create record');
        //    var AttributeList = component.get("v.AttributeList");
        var hasConfirmed = component.get("v.hasConfirmed");
        //alert('hasConfirmed : '+hasConfirmed);
        var isValid = true;
        
        if(!hasConfirmed){
            for(var i = 0; i < AttributeList.length; i++){
                //alert(AttributeList[i].Attribute_Value__c);
                //alert(AttributeList[i].Attribute_UOM__c);
                if(AttributeList[i].Attribute_Value__c == '' || AttributeList[i].Attribute_UOM__c == ''
                   || $A.util.isUndefinedOrNull(AttributeList[i].Attribute_Value__c) 
                   || $A.util.isUndefinedOrNull(AttributeList[i].Attribute_UOM__c)){
                    isValid = false;
                    break;
                }
            }
        }
        
        if(isValid){
            var autogenerateSerialNo = component.get("v.autogenerateSerialNo");
            if(autogenerateSerialNo == true){
                //console.log('called');
                //return;
                helper.createAssest(component , event , helper);
            }
            else{
                var Assets = component.get("v.Assets");
                var selectedRecordId = component.get("v.selectedRecordId");
                var selectedRecordIdofLocation = component.get("v.selectedRecordIdofLocation");
                
                //Calling the Apex Function
                var action = component.get("c.isSerialNumberExist");
                
                //Setting the Apex Parameter    
                action.setParams({
                    "masterItemId" : selectedRecordId,
                    "locationId" : selectedRecordIdofLocation,
                    "serialNo" : Assets.Serial_Number__c
                });
                
                action.setCallback(this,function(response){
                    var state = response.getState();
                    
                    if(state == "SUCCESS"){
                        // console.log('response.getReturnValue() ' + response.getReturnValue());
                        if(!response.getReturnValue()){
                            //   return;
                            helper.createAssest(component , event , helper);
                        }
                        else{
                            component.set("v.isModalOpen",true);
                            component.set("v.body","Serial number already exist.");
                            component.set("v.showSpinner",false);
                        }
                    }
                    else if(state === "ERROR"){
                        var errors = action.getError();
                        if (errors) {
                            if (errors[0] && errors[0].message) {
                                alert(errors[0].message);
                            }
                        }
                        component.set("v.showSpinner",false);
                    }else if (status === "INCOMPLETE") {
                        alert('No response from server or client is offline.');
                    }
                    /**    else if(state == "ERROR"){
                        helper.showToastError(component, event, helper, "Please Try later");
                        component.set("v.showSpinner",false);
                    }
                    **/
                });
                $A.enqueueAction(action);
            }
        }
        else{
            //   component.set("v.showSpinner",false);
            //  component.set("v.isModalOpen",true);
        }
    },
    
    checkForSerialNumber : function(component,event,helper){
        try{
            var Assets = component.get("v.AssetOBJ");
            var selectedRecordId = component.get("v.MIRecordId");
            var selectedRecordIdofLocation = component.get("v.selectedRecordIdofLocation");
            var action = component.get("c.isSerialNumberExist");
            
            action.setParams({
                "masterItemId" : selectedRecordId,
                "locationId" : selectedRecordIdofLocation,
                "serialNo" : Assets.Serial_Number__c
            });
            
            action.setCallback(this,function(response){
                var state = response.getState();
                
                if(state == "SUCCESS"){
                    // console.log('response.getReturnValue() ' + response.getReturnValue());
                    if(!response.getReturnValue()){
                        //   return;
                        helper.createAssest(component , event , helper);
                    }
                    else{
                        helper.showToast(component , event , helper, 'Error', 'Serial number already exists', 'error');
                    }
                }
                else if(state === "ERROR"){
                    var errors = action.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            alert(errors[0].message);
                        }
                    }
                    component.set("v.showSpinner",false);
                }else if (status === "INCOMPLETE") {
                    alert('No response from server or client is offline.');
                }
                
            });
            $A.enqueueAction(action);
            
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    createAssest : function(component , event , helper){
        
       
        var allValid = component.find('input-field').reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
        
        if(! allValid){
            return;
        }       
        
        var Assets = component.get("v.AssetOBJ");
        var picklistNextstage=component.find('ddNextstage').get('v.value');
        
        let isValidAsset = helper.vaildateAssetRecord(component , event , helper, Assets);
        
        
        if(! isValidAsset){
            return;
        }
        
        if(picklistNextstage == '' || picklistNextstage == undefined){
            picklistNextstage = component.get("v.MasterItemAttri.Default_Disposition__c ");
        }
        var getprintonserialno= component.get("v.PrintonSerialNum");
       // alert('getprintonserialno'+getprintonserialno);
        var getManufacturePicklist = component.get("v.MasterItemAttri.Manufacturers__c");
      //  var getcategoryPicklist = component.get("v.MasterItemAttri.Category__c");
      //  var getSubcategoryPicklist = component.get("v.MasterItemAttri.Sub_Category__c");
        
        
        var DefaultDispositionName =component.get("v.MasterItemAttri.Default_Disposition__c")
        var selectedRecordIdofLot = component.get("v.selectedRecordIdofLot");
        var selectedRecordIdofParentAst = component.get("v.selectedRecordIdofParentAsset");
       	//alert('selectedRecordIdofParentAst->'+selectedRecordIdofParentAst);
        var selectedRecordId = component.get("v.MIRecordId");  
        var assetIds = component.get("v.assetIds");
        var quantity = component.get("v.quantity");
        var selectedRecordIdofLocation = component.get("v.selectedRecordIdofLocation");
        if(!$A.util.isUndefinedOrNull(component.find("wfhassets"))){
        	var wfhassetsId = component.find("wfhassets").get("v.value");
        }
        else{
             var wfhassetsId = '';
        }
        var IsworkfromHome = component.get("v.WorkfromHome");
        
        //alert("Location Id:-"+selectedRecordIdofLocation);
        //var HardDriveCapacity = component.get("v.MasterItemAttri.Hard_Drive_Capacity__c")
        //var HardDriveSpeed = component.get("v.MasterItemAttri.Hard_Drive_Speed__c")
        //var HardDriveType = component.get("v.MasterItemAttri.Hard_Drive_Typee__c")
        //var CPUModel =component.get("v.MasterItemAttri.CPU_Model__c")
        //var ScreenSize =component.get("v.MasterItemAttri.Screen_Size__c")
        //var MemorySpeed = component.get("v.MasterItemAttri.Memory_Speed__c")
        //var SODIMM = component.get("v.MasterItemAttri.SODIMM__c")
        //var MemoryCapacity = component.get("v.MasterItemAttri.Memory_Capacity__c")
        //var HDcapacityUOM = component.get("v.MasterItemAttri.Hard_Drive_Capacity_UOM__c");
        var LotReturnfromLPackage = component.get("v.LotReturnfromLPackage.Id");
        var Reasonforchange2 = component.get("v.Reasonforchange2");
        var action = component.get("c.createRecord");
        console.log('check ' + component.get("v.IssingleSerialadded"));
        action.setParams({
            Assets : Assets ,
            "Reasonforchange2": Reasonforchange2,
            //"HDcapacityUOM" :HDcapacityUOM,
            "picklistNextstage" : picklistNextstage,
            //"ddcondition" :ddcondition,
            "selectedRecordIdofLocation" :selectedRecordIdofLocation,
            "DefaultDispositionName" :DefaultDispositionName,
            "getManufacturePicklist" :getManufacturePicklist,
          //  "getSubcategoryPicklist"  :getSubcategoryPicklist,
            "selectedRecordIdofLot"  :selectedRecordIdofLot,            
            "selectedRecordId" :selectedRecordId,
          //  "getcategoryPicklist" :getcategoryPicklist,
            "AssetIDSet" : assetIds,
            "quantity" : quantity,
            /*"HardDriveCapacity" : HardDriveCapacity,  
            "HardDriveSpeed" : HardDriveSpeed,  
            "HardDriveType" :HardDriveType , 
            "CPUModel" : CPUModel, 
            "ScreenSize" : ScreenSize, 
            "MemorySpeed" :MemorySpeed ,  
            "SODIMM" :SODIMM ,  
            "MemoryCapacity" :MemoryCapacity ,*/
            "LotReturnfromLPackage":LotReturnfromLPackage,
            "selectedRecordIdofParentAst" : selectedRecordIdofParentAst,
            "CpuModelId": component.get("v.SelectedCPUId"),
            "singleasset" : component.get("v.IssingleSerialadded")
            
            //  "strAttributeList" : JSON.stringify(AttributeList)
        });
        action.setCallback(this,function(a){
            var state = a.getState();
            console.log('res ' + JSON.stringify(a.getReturnValue()));
            if(state == "SUCCESS"){
                var Asset = {'sobjectType': 'Asset__c', 'Condition__c' : Assets.Condition__c};
                
                component.set("v.AssetOBJ",Asset);
                
                helper.showToastSuccess(component, event, helper);
                component.set("v.assetIds",a.getReturnValue());
                var assettids =a.getReturnValue();
                var splits = assettids.toString();
                var lastIndex = splits.lastIndexOf(",")
                var astid = splits.substring(lastIndex + 1);
                //alert('s1'+astid);
                if(getprintonserialno){
                window.open('/apex/PrintBarcodes?assetIds='+astid);
                }
                if( IsworkfromHome==true){
                  	console.log('IsworkfromHome-'+IsworkfromHome);
                    
                    helper.updateWFHAsset(component, event, helper);
                    helper.GetWFHAssets(component, event, helper);
                    
                }
                
                // component.set("v.Showresonforchangefield",false);
                // var qwe = component.get("v.DefaultDispositionName");
                // component.set("v.lstNextstage",qwe);
                // component.set("v.showSpinner",false);
                //component.set("v.lstNextstage","v.DefaultDispositionName")
                // alert('edeffef');
                helper.doinithelper(component , event , helper);
                component.set("v.quantity",1);
               // component.set("v.selectedRecordParentAsset", "");
               // component.set("v.selectedRecordIdofParentAsset",null);


               
            }
            else if(state === "ERROR"){
                var errors = action.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        alert(errors[0].message);
                    }
                }
                component.set("v.showSpinner",false);
            }else if (status === "INCOMPLETE") {
                alert('No response from server or client is offline.');
                //  component.set("v.showSpinner",false);
            }
            /**    else if(state == "ERROR"){
                helper.showToastError(component, event, helper, "Please Try later");
                component.set("v.showSpinner",false);
            } **/
        });
        
        $A.enqueueAction(action); 
    },
    
    updateWFHAsset :  function(component,event,helper){
        var assetsID = component.get("v.assetIds");
        var wfhassetsId = component.find("wfhassets").get("v.value");
        var action = component.get("c.UpdWFHAsset");
        var assetLength = assetsID.length; 
       // alert('assetsIDNo-'+assetLength-1);
        
        
        
        action.setParams({
            AssetId : assetsID[assetLength-1],
            wfhassetsId : wfhassetsId            
        });
        
         action.setCallback(this,function(a){
            var state = a.getState();
            console.log('res ' + JSON.stringify(a.getReturnValue()));
            if(state == "SUCCESS"){
              
            }
           
            
        });
         $A.enqueueAction(action);
    },
    
     updateAssest : function(component,event,helper){
        try{
                      
            var serialnoID = event.currentTarget.dataset.id;
            var serialno = event.currentTarget.dataset.serial;
            var action = component.get("c.updtSerialNumber");
            
            
            action.setParams({
                "serialId" : serialnoID,
                "serialno" : serialno
            });
            
            action.setCallback(this,function(response){
                var state = response.getState();
               
                if(state == "SUCCESS"){
                     console.log('response.getReturnValue() ' + response.getReturnValue());
                    if(!response.getReturnValue()){
                        //   return;
                         helper.showToast(component , event , helper, 'Error', '11111', 'success');
                    }
                    else{
                        helper.showToast(component , event , helper, 'Success', 'Serial Updated successfully!', 'success');
                    }
                }
                else if(state === "ERROR"){
                    var errors = action.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            alert(errors[0].message);
                        }
                    }
                    component.set("v.showSpinner",false);
                }else if (status === "INCOMPLETE") {
                    alert('No response from server or client is offline.');
                }
                
            });
            $A.enqueueAction(action);
            
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    showToastSuccess :function(component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: 'Asset is save Success',
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    refreshscreen : function(component,event,helper){
        $A.get('e.force:refreshView').fire();
    },
    
    showToastSuccessMaster :function(component, event, helper) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: 'Package is completed Successfully',
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    showToastError : function(component, event, helper, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message: message,
            duration:' 5000',
            key: 'info_alt',
            type: 'error',
            mode: 'pester'
        });
        toastEvent.fire();
    },
    
    doinithelper  :function(component , event , helper){
        // component.set("v.showSpinner",true);
        //debugger;
        //  alert('reach there....');
        var assetIds = component.get("v.assetIds");
        ;
        var action = component.get("c.findAll");
        action.setParams({
            "AssetIDSet" : assetIds
        });
        action.setCallback(this, function(a) {
            
            component.set("v.contacts", a.getReturnValue());
            console.log(component.get("v.contacts") +'' + JSON.stringify(component.get("v.contacts")));
            //  component.set("v.showSpinner",false);
        });
        $A.enqueueAction(action);
    },
    
    refreshAssetVaues : function(c, e, h){
        c.set("v.AssetOBJ.Installed_Memory_GB__c", "");
        c.set("v.AssetOBJ.Installed_CPU_Model__c", "");
        c.set("v.AssetOBJ.Installed_Storage_Capacity_GB__c", "");
        c.set("v.AssetOBJ.Service_Assigned__c", "");
        c.set("v.AssetOBJ.IsLicenses__c", false);
        c.set("v.AssetOBJ.Service_Applied__c", false);
        c.set("v.AssetOBJ.Caddy__c", false);
        c.set("v.AssetOBJ.Handset__c", false);
        c.set("v.AssetOBJ.Stand__c", false);
        c.set("v.AssetOBJ.R2_Status__c", "");
        c.set("v.AssetOBJ.Destruction_Override__c", "");
        c.set("v.nextstageValue", "");
        //c.set("v.selectedRecordIdofLocation", "");
        c.set("v.AssetOBJ.Defects__c", "");
        c.set("v.AssetOBJ.Reason_for_change__c", "");
        //c.set("v.LotReturnfromLPackage", {});
        //c.set("v.selectedRecordIdofLot", "");
        //c.set("v.selectedRecordNameLot", "");
        
    },
    
    vaildateAssetRecord : function(c, e ,h, assetRecord){
        let masterItem = c.get("v.MasterItemAttri");
        let nextStage = c.get("v.nextstageValue");
        
        let {Data_Destruction__c, Default_Disposition__c} = masterItem;
        
        let {Condition__c} = assetRecord;
        
        if(Data_Destruction__c){
            if(Condition__c == "Used"){
                if(nextStage == "Recycle"){
                    let {Category__c, Sub_Category__c} = masterItem;
                    
                    if(Category__c == 'Component' && Sub_Category__c == 'Hard Drive	'){
                        h.showToast(c, e, h, "Error", "Hard Drive cannot be recycled directly", "error");
                        return false;
                    }
                }
            }
        }
        
        if(Condition__c == "New" && nextStage == "Recycle"){
            h.showToast(c, e, h, "Error", "New asset cannot be recycled", "error");
            return false;
        }
        
        return true;
    },
    
    setFieldAttributes : function(c, e, h, nextStage){
        try{
            let assetObj = c.get("v.AssetOBJ");
            let masterItem = c.get("v.MasterItemAttri");
            
            let {Data_Destruction__c, Default_Disposition__c} = masterItem;
            let {Condition__c} = assetObj;
            
            if(Data_Destruction__c){
                if(Condition__c == "Used"){
                    
                    if(nextStage == "Resale"){
                        
                       // c.set("v.isR2StatusRequired", true);
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.AssetOBJ.R2_Status__c", 'R2 Ready For Repair');
                        c.set("v.isDestructionRequired", true);
                    } else if(nextStage == "Recycle"){
                        c.set("v.isR2StatusRequired", false);
                         c.set("v.AssetOBJ.R2_Status__c", '--None--');
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Testing And Data Destruction"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.AssetOBJ.R2_Status__c", 'R2 Ready For Repair');
                        c.set("v.isDestructionRequired", false);
                    } 
                } else if(Condition__c == "New"){
                    
                    if(nextStage == "Resale"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Recycle"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Testing And Data Destruction"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } 
                    
                }
            } else{
                if(Condition__c == "Used"){
                    
                    if(nextStage == "Resale"){
                      //  c.set("v.isR2StatusRequired", true);
                      c.set("v.isR2StatusRequired", false);
                      //   alert('1111');
                        c.set("v.AssetOBJ.R2_Status__c", 'R2 Ready For Repair');
                      //  alert('v.AssetOBJ.R2_Status__c---'+v.AssetOBJ.R2_Status__c);
                     //   alert('2222');
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Recycle"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.AssetOBJ.R2_Status__c", '--None--');
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Testing And Data Destruction"){
                        c.set("v.isR2StatusRequired", false);
                        
                        c.set("v.AssetOBJ.R2_Status__c", 'R2 Ready For Repair');
                        alert('v.AssetOBJ.R2_Status__c---'+v.AssetOBJ.R2_Status__c);
                       
                        c.set("v.isDestructionRequired", false);
                    } 
                } else if(Condition__c == "New"){
                    
                    if(nextStage == "Resale"){
                        //c.set("v.isR2StatusRequired", true);
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Recycle"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } else if(nextStage == "Testing And Data Destruction"){
                        c.set("v.isR2StatusRequired", false);
                        c.set("v.isDestructionRequired", false);
                    } 
                }
            }
            
            if(nextStage == Default_Disposition__c){
                c.set("v.Showresonforchangefield", false);
            } else if(Default_Disposition__c != "Part Harvest - Recycle"
                      && Default_Disposition__c != "Part Harvest - Resale"){
                c.set("v.Showresonforchangefield", true);
            }
            
        } catch(ex){
            console.log(ex.message);
        }
        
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