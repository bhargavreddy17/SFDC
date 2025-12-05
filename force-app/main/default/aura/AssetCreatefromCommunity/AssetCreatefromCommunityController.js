({
    handleChangeMI : function(component, event, helper) {
        try{
           // alert('childassetcheck',childassetcheck);
            if(component.get("v.childassetcheck")){
                //alert('child');
            component.set("v.autogenerateSerialNo", false);
            component.set("v.AssetOBJ.Serial_Number__c", "");
            component.set("v.quantity", 1);
            component.set("v.AssetOBJ.Asset_Tags__c", "");
            component.set("v.selectedRecordNameLocation", null);
            component.set("v.AssetOBJ.Condition__c", "Used");
            }else{           
            //refresh 3rd section fields
            component.set("v.autogenerateSerialNo", false);
            component.set("v.AssetOBJ.Serial_Number__c", "");
            component.set("v.quantity", 1);
            component.set("v.AssetOBJ.Asset_Tags__c", "");
            component.set("v.selectedRecordParentAsset", "");
            component.set("v.selectedRecordIdofParentAsset",null);
            component.set("v.selectedRecordNameLocation", "");
            component.set("v.AssetOBJ.Condition__c", "Used");
          //  component.set("v.LotReturnfromLPackage.Name", "");
        //    component.set("v.selectedRecordNameLot", "");
           //     component.set("v.selectedRecordIdofLot", "");
            }
            var MIRecordId= component.get("v.MIRecordId");
            var action = component.get("c.findsubCatconfig");
            helper.refreshAssetVaues(component, event, helper);
            action.setParams({
                MIRecordId : MIRecordId
            });
            action.setCallback(this,function(response){
                var state=response.getState();
                if(state=="SUCCESS"){
                    var response = response.getReturnValue();
                    if(response.categoryObj){
                        component.set("v.CatSubCategoryOBJ", response.categoryObj);
                    }
                    if(response.installedCpuOptions){
                        component.set("v.installedCpuOptions", response.installedCpuOptions);
                    }
                    if(response.serviceAssignedOptions){
                        component.set("v.serviceAssignedOptions", response.serviceAssignedOptions);
                    }
                    if(response.categoryDefectOptions){
                        component.set("v.categoryDefectOptions", response.categoryDefectOptions);
                    }
                    
                    helper.GetMasterItemDetails(component,event,helper);  
                    
                }
            });
            
            $A.enqueueAction(action);
        } catch(ex){
            console.log(ex.message);
        }
    },
    addmasteritem:function(component, event, helper){
     window.open('/s/add-master-item');
},
    handleChangeParentAsset:function(component, event, helper) {
     var selectedRecordIdofParentAsset= component.get("v.selectedRecordIdofParentAsset");
            var action = component.get("c.ParentAssetDetail");
            action.setParams({
                assetRecordId : selectedRecordIdofParentAsset
            });
			action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                var lotnumber = response.getReturnValue();
                console.log(lotnumber);
                component.set("v.selectedRecordNameLot",lotnumber.Lot_Packagename );
                component.set("v.selectedRecordIdofLot",lotnumber.Lot_Package );
                console.log('lot package',lotnumber.Lot_Package);
                //component.set("v.LotReturnfromLPackage",lotnumber);
              

            }
        });
        
        $A.enqueueAction(action); 
        
},
    
    handleChangeRecordIdofLP:function(component, event, helper) {
        
        var LPackagerecordID= component.get("v.selectedRecordIdofLot");
        var action = component.get("c.findLotfromLotPackage");
        action.setParams({
            LPackagerecordID : LPackagerecordID
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                var CatSubConfig = response.getReturnValue();
                component.set("v.LotReturnfromLPackage",CatSubConfig);
               // alert(CatSubConfig.isWFHLot__c);                
                component.set("v.WorkfromHome",CatSubConfig.isWFHLot__c);
                //alert(component.get("v.WorkfromHome"));
                helper.GetWFHAssets(component,event,helper);
            }
        });
        
        $A.enqueueAction(action); 
        
       
        
    },
    
    updateCpu :function(component,event,helper){
        console.log('i am here ' + component.get("v.SelectedCPUId"));
    },
    
    doInit : function(component, event, helper) {
        
        
        /*
        var action = component.get("c.getDependentPicklist");
        action.setParams({
            ObjectName : component.get("v.objectName"),
            parentField : component.get("v.parentFieldAPI"),
            childField : component.get("v.childFieldAPI")
        });
        
        action.setCallback(this, function(response){
            var status = response.getState();
            if(status === "SUCCESS"){
                var pickListResponse = response.getReturnValue();
                
                //save response 
                component.set("v.pickListMap",pickListResponse.pickListMap);
                component.set("v.parentFieldLabel",pickListResponse.parentFieldLabel);
                component.set("v.childFieldLabel",pickListResponse.childFieldLabel);
                
                // create a empty array for store parent picklist values 
                var parentkeys = []; // for store all map keys 
                var parentField = []; // for store parent picklist value to set on lightning:select. 
                
                // Iterate over map and store the key
                for (var pickKey in pickListResponse.pickListMap) {
                    parentkeys.push(pickKey);
                }
                
                //set the parent field value for lightning:select
                if (parentkeys != undefined && parentkeys.length > 0) {
                    parentField.push('--- None ---');
                }
                
                for (var i = 0; i < parentkeys.length; i++) {
                    parentField.push(parentkeys[i]);
                }  
                // set the parent picklist
                component.set("v.parentList", parentField);
                
            }
        });
        
        $A.enqueueAction(action); */
    },
    
    parentFieldChange : function(component, event, helper) {
        var controllerValue = component.find("parentField").get("v.value");
        
        // We can also use event.getSource().get("v.value")
        var pickListMap = component.get("v.pickListMap");
        //  alert(controllerValue);
        if (controllerValue != '--- None ---') {
            //get child picklist value
            var childValues = pickListMap[controllerValue];
            var childValueList = [];
            childValueList.push('--- None ---');
            for (var i = 0; i < childValues.length; i++) {
                childValueList.push(childValues[i]);
            }
            // set the child list
            
            component.set("v.childList", childValueList);
            
            
            if(childValues.length > 0){
                component.set("v.disabledChildField" , false);  
            }else{
                component.set("v.disabledChildField" , true); 
            }
            
        }
        else {
            component.set("v.childList", ['--- None ---']);
            component.set("v.disabledChildField" , true);
        }
    },
    
    ChildFieldChange :function(component, event, helper){
        
        var subcategoryVal = component.get("v.childValue");
        var categoryVal = component.get("v.parentValue");
        var action = component.get("c.CheckCatAndSubCatConfg");
        
        action.setParams({
            subcategoryVal : subcategoryVal,
            categoryVal : categoryVal
            
        });
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var CatSubcatcong = response.getReturnValue();
                component.set("v.CatSubcatcong",CatSubcatcong) 
            }
        });
        $A.enqueueAction(action);
        
    },
    
    keyCheck : function(component, event, helper){
        //debugger;
        var MIRecordId = component.get("v.MIRecordId");
        var varwfhassets = component.find("wfhassets");
        var wfhassetsId = '';

        //  alert('MIRecordId'+MIRecordId);
        var selectedRecordIdofLocation = component.get("v.selectedRecordIdofLocation");
        var selectedRecordIdofLot = component.get("v.selectedRecordIdofLot");
        var picklistNextstage = component.get('v.nextstageValue');
        var DefaultDispositionName = component.get("v.MasterItemAttri.Default_Disposition__c");
        var reasonForChange = component.get("v.AssetOBJ.Reason_for_change__c");
        
        if (event.which == 13){
            // alert('MIRecordId'+MIRecordId);
            if(component.get("v.backGroundColour")!="changebackground"){
            if(!$A.util.isUndefinedOrNull(MIRecordId)){
                if(!$A.util.isUndefinedOrNull(selectedRecordIdofLocation)){
                    if(!$A.util.isUndefinedOrNull(selectedRecordIdofLot)){
                        
                        var serialNo = component.get("v.AssetOBJ.Serial_Number__c");
                        var autogenerateSerialNo = component.get("v.autogenerateSerialNo");
                        
                        var IsworkfromHome = component.get("v.WorkfromHome");
                        
                        if(!$A.util.isUndefinedOrNull(varwfhassets)){
                        wfhassetsId = component.find("wfhassets").get("v.value");
                        }
                        
                        if(($A.util.isUndefinedOrNull(serialNo) || serialNo == '') && !autogenerateSerialNo){
                            helper.showToastError(component, event, helper, "Please Enter Serial Number");
                        }
                        else if( wfhassetsId == '' && IsworkfromHome==true){
                           helper.showToastError(component, event, helper, "Please Select WFH Assets!"); 
                           return;
                        }
                        else{
                            // alert('frrf');
                            // helper.createAssest(component,event,helper);
                            
                            if(component.get("v.StayonSN")== true){
                                  component.set("v.body","");
                                  component.find("body").focus();
                            }else{
                                  component.find("AssetTag").focus();
                            }
                            
                            if(autogenerateSerialNo){
                                helper.createAssest(component,event,helper);
                            } else{
                                helper.checkForSerialNumber(component,event,helper);
                            }
	                              
                            
                        }
                        
                        
                    }
                    else{
                        helper.showToastError(component, event, helper, "Please Select Lot Package");
                    }
                }
                else{
                    helper.showToastError(component, event, helper, "Please Select Location");
                }
                
            }
            else{
                helper.showToastError(component, event, helper, "Please Select Master Item");
            }   
            }
            else{
                 helper.showToastError(component, event, helper, "This Master Item has wrong Part No.");
            }
        }
    },
    
     keyCheck2 : function(component, event, helper){
        //debugger;
        //
        if (event.which == 13){
        	
            var del=confirm("Are you sure you want to update Serial Number?");
            if (del!=true){
                return del;
            }
            var recId = event.currentTarget.dataset.id;
            var serial = event.currentTarget.dataset.serial;
       
         
        if(serial != ''){
                 helper.updateAssest(component,event,helper);
        }     
            
            
        return;
        }    
       
    },
    
    autogeneratesingleasset: function(component, event, helper){
         var MIRecordId = component.get("v.MIRecordId");
        var varwfhassets = component.find("wfhassets");
        var wfhassetsId = '';
        component.set("v.IssingleSerialadded",true);

        //  alert('MIRecordId'+MIRecordId);
        var selectedRecordIdofLocation = component.get("v.selectedRecordIdofLocation");
        var selectedRecordIdofLot = component.get("v.selectedRecordIdofLot");
        var picklistNextstage = component.get('v.nextstageValue');
        var DefaultDispositionName = component.get("v.MasterItemAttri.Default_Disposition__c");
        var reasonForChange = component.get("v.AssetOBJ.Reason_for_change__c");
        
                if(component.get("v.backGroundColour")!="changebackground"){
            if(!$A.util.isUndefinedOrNull(MIRecordId)){
                if(!$A.util.isUndefinedOrNull(selectedRecordIdofLocation)){
                    if(!$A.util.isUndefinedOrNull(selectedRecordIdofLot)){
                        
                        var serialNo = component.get("v.AssetOBJ.Serial_Number__c");
                        var autogenerateSerialNo = component.get("v.autogenerateSerialNo");
                        
                        	var IsworkfromHome = component.get("v.WorkfromHome");
                        
                        if(!$A.util.isUndefinedOrNull(varwfhassets)){
                        wfhassetsId = component.find("wfhassets").get("v.value");
                        }

                        else if( wfhassetsId == '' && IsworkfromHome==true){
                           helper.showToastError(component, event, helper, "Please Select WFH Assets!"); 
                           return;
                        }
                        else{
                            // alert('frrf');
                            // helper.createAssest(component,event,helper);
                            if(autogenerateSerialNo){
                                helper.createAssest(component,event,helper);
                            } else{
                                helper.checkForSerialNumber(component,event,helper);
                            }
                                component.find("AssetTag").focus();
                            
                        }
                        
                        
                    }
                    else{
                        helper.showToastError(component, event, helper, "Please Select Lot Package");
                    }
                }
                else{
                    helper.showToastError(component, event, helper, "Please Select Location");
                }
                
            }
            else{
                helper.showToastError(component, event, helper, "Please Select Master Item");
            }   
            }
            else{
                 helper.showToastError(component, event, helper, "This Master Item has wrong Part No.");
            }
    },
    
    serialNumberCheck : function(component, event, helper){
        var checkVal = event.getSource().get("v.checked");
        if(checkVal){
            component.set("v.autogenerateSerialNo",true);
            component.set("v.AssetOBJ.Serial_Number__c", "");
        } else{
            component.set("v.autogenerateSerialNo",false);
        }
        
    },
    PrintonSerialNoCheck : function(component, event, helper){
        var checkVal = event.getSource().get("v.checked");
        if(checkVal){
            component.set("v.PrintonSerialNum",true);
           
        } else{
            component.set("v.PrintonSerialNum",false);
        }
        
    },
    Childasset : function(component, event, helper){
        var checkVal = event.getSource().get("v.checked");
        if(checkVal){
            component.set("v.childassetcheck",true);
           
        } else{
            component.set("v.childassetcheck",false);
        }
        
    },
    
    createRecordM : function(component, event, helper) {
        //alert('dede');
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:MasterItemButton"
            //componentAttributes :{ }
        });
        
        evt.fire();
        
    },
    
    getSelectedValueNextstage:function(component, event, helper){
        //var picklist=component.find('ddNextstage');
        //var picklistvalue=picklist.get('v.value');
        var oldvalue = component.get("v.MasterItemAttri.Default_Disposition__c");
        var choice = event.getSource().get("v.value");
        
        helper.setFieldAttributes(component, event, helper, choice);
        component.set("v.nextstageValue", choice);
        
        /*if(choice == "Resale"){
            //component.set("v.Showresonforchangefield", true);
            component.set("v.ChangefromTestDataDestToResale", true);
            component.set("v.isR2StatusRequired", true);
            if(component.get("v.AssetOBJ.Condition__c") == "Used"){
                
                component.set("v.AssetOBJ.R2_Status__c", "R2 Ready For Repair");
            } else{
                if(component.get("v.MasterItemAttri.Data_Destruction__c") == false){
                    component.set("v.isR2StatusRequired", false);
                }
            }
        } else{
            component.set("v.isR2StatusRequired", false);
            component.set("v.ChangefromTestDataDestToResale", true);
            if(component.get("v.AssetOBJ.Condition__c") != "Used"){
                if(component.get("v.MasterItemAttri.Data_Destruction__c") == false){
                    component.set("v.isR2StatusRequired", false);
                }
            }
            component.set("v.Showresonforchangefield", false);
        }*/
        
        //component.set("v.nextstageValue", picklistvalue);
        
        /*if(oldvalue =='Testing And Data Destruction' && picklistvalue =='Resale'){
            //component.set("v.ChangefromTestDataDestToResale",true);
            component.set("v.Showresonforchangefield",false);  
        } else {
            component.set("v.Showresonforchangefield",true);
            if(choice != "Resale"){
                component.set("v.ChangefromTestDataDestToResale",false);
            }
        }*/
        
        /*if(choice == "Resale" || choice == "Testing And Data Destruction	"){
            component.set("v.showDefectOptions", true);
        } else{
            component.set("v.showDefectOptions", false);
        }
        
        if(value == c.get("v.MasterItemAttri.Default_Disposition__c")){
            component.set("v.Showresonforchangefield", false);
        }*/
    },
    
    doNextstageInit : function(component, event, helper) {
        // var action = component.get("c.lstNextstage");
        var action = component.get("c.getPickListOptions");
        action.setCallback(this, function(e) {
            if(e.getState()=='SUCCESS'){
                var response = e.getReturnValue(); 
                
                if(response.r2StatusOptions){
                    component.set("v.r2StatusOptions", response.r2StatusOptions);
                }
                if(response.conditionOptions){
                    component.set("v.conditionOptions", response.conditionOptions);
                }
                if(response.destructionOptions){
                    component.set("v.destructionOptions", response.destructionOptions);
                }
                if(response.assetStageOptions){
                    let stageOptions = [];
                    for(let option of response.assetStageOptions){
                        let {value} = option;
                        if(value == "Testing And Data Destruction" || value == "Resale" 
                           || value == "Recycle"){
                            stageOptions.push(value);
                        }
                        
                    }
                    component.set("v.lstNextstage", stageOptions);
                }
                //component.set("v.lstNextstage",result);
            }
        });
        $A.enqueueAction(action);
    },
    
    HDCapacityUOM: function(component, event) {
        var action = component.get("c.getIndustry");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var industryMap = [];
                for(var key in result){
                    industryMap.push({key: key, value: result[key]});
                }
                component.set("v.industryMap", industryMap);
            }
        });
        $A.enqueueAction(action);
    },
    
    handleCompanyOnChange : function(component, event, helper) {
        var indutry = component.get("v.MasterItemAttri.Hard_Drive_Capacity_UOM__c");
        // alert(indutry);
    },
    
    PrintAll:function(component,event,helper){
        //alert('print All Barcode scanner');
        var selectedContacts = [];
            var checkvalue = component.find("checkContact");
            // alert('checkvalue   ::'+checkvalue);
            if(checkvalue){
                if(!Array.isArray(checkvalue)){
                    if (checkvalue.get("v.value") == true) {
                        selectedContacts.push(checkvalue.get("v.text"));
                    }
                }else{
                    for (var i = 0; i < checkvalue.length; i++) {
                        if (checkvalue[i].get("v.value") == true) {
                            selectedContacts.push(checkvalue[i].get("v.text"));
                        }
                    }
                }
            }
        
        var checkedIds = selectedContacts.toString();
        
        if(checkedIds === ""){
             helper.showToastError(component, event, helper, "Please Select Asset(s) to print barcode!");
            return;
        }
        
        var assetIds = component.get("v.assetIds");
        window.open('/apex/PrintBarcodes?assetIds='+selectedContacts.toString());
    },
    
    LPComplete :function(component,event,helper){
        var selectedRecordIdofLot = component.get("v.selectedRecordIdofLot");
        var action = component.get("c.selectedRecordIdofLot");
        action.setParams({
            selectedRecordIdofLot : selectedRecordIdofLot
        });
        action.setCallback(this,function(response){
            
            var state=response.getState();
            if(state=="SUCCESS"){
                helper.showToastSuccessMaster(component, event, helper);
                var Lot = {'sobjectType': 'Lot__c',
                           'Id': '',     'Name': '' }; 
                var selectedRecordIdofLot = ''; 
                component.set("v.LotReturnfromLPackage",Lot);
                component.set("v.selectedRecordIdofLot",'');
                component.set("v.selectedRecordNameLot",'');
                
            }
        });
        
        $A.enqueueAction(action);
        
    },
    
    ddNextstagechange :function(component, event, helper){
        
    },
    
    // code start here by Deepak Arora 
     //Select all contacts
    handleSelectAllContact: function(component, event, helper) {
        var getID = component.get("v.contacts");
        var checkvalue = component.find("selectAll").get("v.value");        
        var checkContact = component.find("checkContact"); 
        
        
        if(checkvalue == true){
            
            for(var i=0; i<=(getID.length)-1; i++){
                checkContact[i].set("v.value",true);               
            }
        }
        else{ 
            for(var i=0; i<=(getID.length)-1; i++){
                checkContact[i].set("v.value",false);
            }
        }
    },
    
     editSerial: function(component, event, helper) {
      //var editSerialValue = component.find("editerial").get("v.value"); 
      var recId = event.currentTarget.dataset.id;
      var serial = event.currentTarget.dataset.serial;
             
      var calssname = 'serial-'+recId;
      var calssname2 = 'cmId-'+recId;   
      //alert(calssname);
      //alert(calssname2);   
         
      //document.getElementsByClassName(calssname)[0].style.visibility = 'hidden';
            
      var elements = document.getElementsByClassName(calssname2);
      elements[0].style.display = 'block';
         
      /*var elements = document.getElementsByClassName("serial_td");
      elements[0].style.display = 'none';
      var elements = document.getElementsByClassName("editserial");
      elements[0].style.display = 'block';*/
         
    },
    //Code ended here by Deepak Arora 
    
    
    
    UpdateNextChangefield :function(component,event,helper){
        //alert('readjjj');
        var value= component.get("v.MasterItemAttri.Default_Disposition__c");
        // alert('vaaaalue'+vaaaalue);
        component.set("v.nextstageValue",value);
        component.find('ddNextstage').set('v.value', value);
        
        helper.setFieldAttributes(component, event, helper, value);
        
        /*if(value == "Resale"){
            //component.set("v.Showresonforchangefield", true);
            //component.set("v.ChangefromTestDataDestToResale", true);
        }
        if(value == "Resale" || value == "Testing And Data Destruction	"){
            component.set("v.showDefectOptions", true);
        }
        if(value == c.get("v.MasterItemAttri.Default_Disposition__c")){
            component.set("v.Showresonforchangefield", false);
        }*/
    },
    
    handleConditionOption : function(c, e, h){
        try{
            let choice = e.getSource().get("v.value");
            h.setFieldAttributes(c, e, h, c.find('ddNextstage').get("v.value"));
            
            /*if(choice == "Used"){
                if(c.get("v.MasterItemAttri.Data_Destruction__c")){
                    //c.set("v.isR2StatusRequired", true);
                } else{
                    c.set("v.isR2StatusRequired", false);
                }
            } else if(choice == "New"){
                c.set("v.isR2StatusRequired", false);
            }*/
        } catch(ex){
            console.log(ex.message);
        }
    },
    
    handleDefects : function(c, e, h){
        
    },
    
    handleAssetTagKey : function(c, e, h){
        if (e.which == 13){
            c.find("body").focus();
        }
    },
    
    deleteasset : function(component, event) {
        console.log(event.target.id);
    	 var assetIds = component.get("v.assetIds");
        var action = component.get("c.deleteassetapex");
        action.setParams({assetId:event.target.id, AssetIDSet :assetIds });
        action.setCallback(this, function(response) {
            var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: 'Asset is deleted Successfully',
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester'
        });
        toastEvent.fire();
         component.set("v.contacts",response.getReturnValue());
        });
        $A.enqueueAction(action);
	 },
    
    
})