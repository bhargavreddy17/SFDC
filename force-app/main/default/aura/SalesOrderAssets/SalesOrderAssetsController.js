({
    doInit : function(component, event, helper) {
        helper.setDefaultValues(component, event, helper);
       // helper.doInitHelper(component, event, helper);
        component.set("v.Quantity",5);
         component.set('v.dtcolumns', [
            {label: 'SKU', fieldName: 'SKU__c', type: 'text'},
            {label: 'Serial NO.', fieldName: 'Serial_Number__c', type: 'text'},
            {label: 'Name', fieldName: 'Name', type: 'text'}           
        ]);
        
    },
    
    getDTData : function(component, event, helper) {
        
         component.set('v.dtcolumns', [
            {label: 'SKU', fieldName: 'sku', type: 'text'},
            {label: 'Serial NO.', fieldName: 'serialno', type: 'text'},
            {label: 'Name', fieldName: 'name', type: 'text'}           
        ]);

        
    },
    
    parentFieldChange : function(component, event, helper) {
        var controllerValue = component.find("parentField").get("v.value");// We can also use event.getSource().get("v.value")
        var pickListMap = component.get("v.pickListMap");
        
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
            
        } else {
            component.set("v.childList", ['-- None --']);
            component.set("v.disabledChildField" , true);
        }
    },
    
    keyCheck : function(component, event, helper){
        var blnisQtyChange = component.get("v.isQtyChange");
        if (blnisQtyChange == true){
            helper.SerialNoFilter(component, event, helper);
            component.set("v.isQtyChange",false);
        }
        
        if (event.which == 13 ){
            
            helper.SerialNoFilter(component, event, helper);
            /*
            var Liimit = 0;
            var parentField= component.get("v.parentValue");
            var ChildField =component.get("v.childValue");
            Liimit = component.get("v.Quantity");
            var Text = component.get("v.Text");
            component.set("v.ShowTable",true);   
            if(isNaN(Liimit) ){
                Liimit =0;
            }
            var action = component.get("c.getAssetList");
            action.setParams  ({
                parentField   :component.get("v.parentValue"),
                ChildField  :component.get("v.childValue"),
                Liimit  : Liimit,
                Text :component.get("v.Text")
            });
            
            action.setCallback(this, function(result){
                var state = result.getState();
                //isvalid.chagids cshate im the state estate();
                //console.log('component.isValid()  ' +component.isValid() );
                if (component.isValid() && state === "SUCCESS"){
                    component.set("v.assetsList",result.getReturnValue());   
                }
            });
            $A.enqueueAction(action);*/
        }
        
        
    },
    
    LocationkeyCheck : function(component, event, helper){
        
        var Liimit = 0;
        var LocationId= component.get("v.LocationId");
        var assetsList;
        
        Liimit = component.get("v.Quantity");
        
        component.set("v.ShowTable",true);   
        if(isNaN(Liimit) ){
            Liimit =0;
        }
        var action = component.get("c.getLocationAssetsList");
        action.setParams  ({
            locationId   :component.get("v.LocationId"),
            Liimit  : Liimit,
            SalesorderId : component.get("v.recordId")
        });
        
        action.setCallback(this, function(result){
            var state = result.getState();
            //isvalid.chagids cshate im the state estate();
            //console.log('component.isValid()  ' +component.isValid() );
            if (component.isValid() && state === "SUCCESS"){
                assetsList = result.getReturnValue();
                component.set("v.assetsList",result.getReturnValue());
                component.set("v.assetsCount",assetsList.length);

                var  dtObj = result.getReturnValue();
                component.set("v.dtObj",result.getReturnValue());
            }
        });
        $A.enqueueAction(action);
        
    },
    
    handleQtyChange : function(component, event, helper){
        
        component.set('v.dtcolumns', [
            {label: 'SKU', fieldName: 'SKU__c', type: 'text'},
            {label: 'Serial NO.', fieldName: 'Serial_Number__c', type: 'text'},
            {label: 'Name', fieldName: 'Name', type: 'text'}           
        ]);
        
        var varfilterBy = component.get("v.filterBy")
        if (varfilterBy == 'SerialNo'){
            component.set("v.isQtyChange", true);
            var action = component.get('c.keyCheck');
        } else if (varfilterBy == 'Location'){
            var action = component.get('c.LocationkeyCheck');
        } else if (varfilterBy == 'Category'){
            var action = component.get('c.categoryConfigKeyCheck');
        }
        
        $A.enqueueAction(action);
        
    },
    
    categoryConfigKeyCheck : function(component, event, helper){
        
        var recordLimit = 0;
        var assetsList;
        var CategoryConfigId= component.get("v.CategoryConfigId");
        recordLimit = component.get("v.Quantity");
        
        
        component.set("v.ShowTable",true);   
        if(isNaN(recordLimit) ){
            recordLimit =0;
        }
        
        //alert("recordLimit-->"+recordLimit)
        var action = component.get("c.getCategoryAssetsList");
        action.setParams  ({
            CategoryConfigId : CategoryConfigId,
            recordLimit  : recordLimit,
            SalesorderId : component.get("v.recordId")
        });
        
        action.setCallback(this, function(result){
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS"){
                component.set("v.assetsList",result.getReturnValue());
                assetsList = result.getReturnValue();
                component.set("v.assetsCount",assetsList.length);
                
                var  dtObj = result.getReturnValue();
                component.set("v.dtObj",result.getReturnValue());
           }
        });
        $A.enqueueAction(action);
        
    },
    
    
    
    //Select all Assets
    handleSelectAllAssets: function(component, event, helper) {
        var getID = component.get("v.assetsList");
        var checkvalue = component.find("selectAll").get("v.value");        
        var checkAsset = component.find("checkAsset"); 
        
        
        if(checkvalue == true){
            for(var i=0; i<checkAsset.length; i++){
                checkAsset[i].set("v.value",true);
            }
        }
        else{ 
            for(var i=0; i<checkAsset.length; i++){
                checkAsset[i].set("v.value",false);
            }
        }
    },
    
    handleRadioChange: function(component, event, helper) {
        component.set("v.filterBy",event.getParam("value"));
        //alert(component.get("v.filterBy"));
    },
    
   updateSelectedText: function (cmp, event) {
       var selectedRows = event.getParam('selectedRows');
       
       var selectedAssets = [] ; 
       for (var i = 0; i < selectedRows.length; i++){
           selectedAssets.push(selectedRows[i].Id);
       }
       
       //console.log('selectedAssets-'+selectedAssets);
       //alert(selectedAssets[0]);
       
       cmp.set("v.selectedAsset", selectedAssets);
    },
    
    handleSelectedAssets: function(component, event, helper) {
        /*var selectedRows = event.getParam('selectedRows');
        alert(selectedRows);
        console.log('selectedRows-'+selectedRows);
        return;*/
        
        let submitButton = event.getSource();
        try{
            
            submitButton.set("v.disabled", true);
            //debugger;
            /*
            var selectedAssets = [];
            var checkvalue = component.find("checkAsset");
            // alert('checkvalue   ::'+checkvalue);
            if(checkvalue){
                if(!Array.isArray(checkvalue)){
                    if (checkvalue.get("v.value") == true) {
                        selectedAssets.push(checkvalue.get("v.text"));
                    }
                }else{
                    for (var i = 0; i < checkvalue.length; i++) {
                        if (checkvalue[i].get("v.value") == true) {
                            selectedAssets.push(checkvalue[i].get("v.text"));
                        }
                    }
                }
            }
            */
            var action = component.get("c.updateSelectedAssets");
            var  recordid = component.get("v.recordId") ;
            var SellingPrice = component. get("v.SellingPrice") ; 
            var selectedAssetVal = component.get("v.selectedAsset");
            console.log('selectedAssetVal11-'+selectedAssetVal);
            
            action.setParams  ({
                selectedAssets   :selectedAssetVal,
                recordid :  component.get("v.recordId"),
                SellingPrice :SellingPrice
            });
            action.setCallback(this, function(result){
                var state = result.getState();
                submitButton.set("v.disabled", false);
                if (state === "SUCCESS"){
                    //helper.toastMessageSuccess(component, event, helper);
                    helper.setDefaultValues(component, event, helper);
                    //helper.doInitHelper(component, event, helper);
                    $A.get('e.force:refreshView').fire();
                }
                /**  else if (state=="ERROR") {
                var errorMsg = action.getError()[0].message;
                console.log(errorMsg);
                var error = "Error";
                $A.createComponent(
                    "c:ErrorComponent",
                    {
                      "errorMsg": errorMsg,
                        "title" : error
                     },
                    function(errComponent){
                        if (component.isValid()) {
                            var targetComp = component.find("errorDialogPlaceholder");
                            var body = component.get("v.body");
                            body.push(errComponent);
                            component.set("v.body", body);             
                        }
                    }            
                );
            }
        });
        $A.enqueueAction(action);
    }
    **/
                else if(state === "ERROR"){
                    var errors = action.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            //alert(errors[0].message);
                            helper.showToastError(component, event, helper, errors[0].message);
                            
                        }
                    }
                }else if (status === "INCOMPLETE") {
                    alert('No response from server or client is offline.');
                }
            });       
            $A.enqueueAction(action);
        } catch(ex){
            submitButton.set("v.disabled", false);
            console.log(ex.message);
        }
        
    }
})