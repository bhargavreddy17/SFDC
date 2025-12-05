({
    doInit : function(component, event, helper) {
        
        helper.setDefaultValues(component, event, helper);
        helper.doInitHelper(component, event, helper);
        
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
        if (event.which == 13){
            var Liimit = 0;
            var parentField= component.get("v.parentValue");
            var ChildField =component.get("v.childValue");
            Liimit = component.get("v.Quantity");
            var Text = component.get("v.Text");
            component.set("v.ShowTable",true);   
            //alert(isNaN(Liimit));
           // alert(Liimit);
            if(isNaN(Liimit) ){
                Liimit =0;
            }
           //alert(Liimit);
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
                    component.set("v.contactList",result.getReturnValue());   
                }
            });
            $A.enqueueAction(action);
        }    
    },
    
     LocationkeyCheck : function(component, event, helper){
             
            var Liimit = 0;
            var LocationId= component.get("v.LocationId");
           
            Liimit = component.get("v.Quantity");
            
            component.set("v.ShowTable",true);   
            //alert(isNaN(Liimit));
           // alert(Liimit);
            if(isNaN(Liimit) ){
                Liimit =0;
            }
           //alert(Liimit);
            var action = component.get("c.getLocationAssetsList");
            action.setParams  ({
                locationId   :component.get("v.LocationId"),
                Liimit  : Liimit,
                });
            
            action.setCallback(this, function(result){
                var state = result.getState();
                //isvalid.chagids cshate im the state estate();
                //console.log('component.isValid()  ' +component.isValid() );
                if (component.isValid() && state === "SUCCESS"){
                    component.set("v.contactList",result.getReturnValue());   
                }
            });
            $A.enqueueAction(action);
            
    },
    
    //Select all contacts
    handleSelectAllContact: function(component, event, helper) {
        var getID = component.get("v.contactList");
        var checkvalue = component.find("selectAll").get("v.value");        
        var checkContact = component.find("checkContact"); 
        
        
        if(checkvalue == true){
            for(var i=0; i<checkContact.length; i++){
                checkContact[i].set("v.value",true);
            }
        }
        else{ 
            for(var i=0; i<checkContact.length; i++){
                checkContact[i].set("v.value",false);
            }
        }
    },
    handleSelectedContacts: function(component, event, helper) {
        let submitButton = event.getSource();
        try{
            
            submitButton.set("v.disabled", true);
            //debugger;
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
            
            
            //console.log('selectedContacts-' + selectedContacts);
            
            var action = component.get("c.AddSelectedRecordinSalesOrderItem");
            var  recordid = component.get("v.recordId") ;
            var SellingPrice = component. get("v.SellingPrice") ;
            action.setParams  ({
                selectedContacts   :selectedContacts,
                recordid :  component.get("v.recordId"),
                SellingPrice :SellingPrice
            });
            action.setCallback(this, function(result){
                var state = result.getState();
                submitButton.set("v.disabled", false);
                if (state === "SUCCESS"){
                    //helper.toastMessageSuccess(component, event, helper);
                    helper.setDefaultValues(component, event, helper);
                    helper.doInitHelper(component, event, helper);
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