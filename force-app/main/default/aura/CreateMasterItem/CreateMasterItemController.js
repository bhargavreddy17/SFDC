({
myAction : function(component, event, helper) {    
    
    
},
     PerformAction : function(component, event, helper) {
        component.set("v.openmodel",true);
    },
     handleopenmodel: function(component, event, helper){
        var receivedboolean = event.getParam("closemodel");
         component.set('v.openmodel',receivedboolean);
        
     },

     closeModal:function(component,event,helper){    
       // alert('333')
        var cmpTarget = component.find('editDialog');
        var cmpBack = component.find('overlay');
        $A.util.removeClass(cmpBack,'slds-backdrop--open');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        component.set('v.openmodel',false);
        component.set('v.fromOppQuote',false);
        
        
    }, 
     handleComponentEvent : function(component, event, helper){
        var receivedcpu = event.getParam("cpumasteritem");
        component.find('cpumasteritems').set('v.value',receivedcpu);
      //  alert(receivedcpu);
    },
   
    handleOnSubmit : function(component, event, helper) {
    try{
        //var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");    
        event.preventDefault();
        var fields = event.getParam("fields");
        //fields["Received_Date__c"] =today;  
        component.find("form").submit(fields);        
        
        
        
        
    } catch(ex){
        console.log(ex.message);
        alert(ex.message);
        return;
    }
        
        var fromOpp = component.get("v.fromOppQuote");
        
        if(!fromOpp){ 
            $A.get("e.force:closeQuickAction").fire();
        }
            else{
                var elements = document.getElementsByClassName("QuoteMaster");
                elements[0].style.display = 'none';
            }
    
},

handleOnSuccess : function(component, event, helper) {
    // alert('Reached there');
    var record = event.getParam("response");
    var handlemaster =component.getEvent("handlemasteritem");
        handlemaster.setParams({"masteritem": record.id});
        //alert('fire event');
        handlemaster.fire();
       // alert('fire event done');
    
            
        var handleaccadd =component.getEvent("handleopenmodel2");
        handleaccadd.setParams({"closemodel": false});
        handleaccadd.fire();
    try{
       
        var fromOpp = component.get("v.fromOppQuote");
        
        if(!fromOpp){ 
       
            
        var record = event.getParam("response");
           
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": record.id,
            "slideDevName": "detail"
        });
        navEvt.fire();  
        }
        else{
       
                var elements = document.getElementsByClassName("QuoteMaster");
                elements[0].style.display = 'none';
        }   
            
        
    } catch(ex){
        console.log(ex.message);
    }
    
    
} ,
errorInformation : function(c, e, h){

     c.find('notifLib').showToast({
            "title":e.getParam("detail"),
            "message": e.getParam("message"),
            "variant": "error"
        });
    try{
        var errorParamsRaw = e.getParams();
        var errorParamsJSON = JSON.stringify(errorParamsRaw);
        console.log(errorParamsJSON);
        //alert(errorParamsJSON);
       
        
    } catch(ex){
        console.log(ex.message);
    }
},
GetCatandsubCategOfCatconfg :function(component, event, helper){
    
    var varCategoryConfigID = event.getParam('value');
  //  alert(varCategoryConfigID);
    var selectedRecordId = String(varCategoryConfigID);
    if(selectedRecordId)
    {
    var action = component.get("c.CheckCatAndSubCatConfgformI");
    
    action.setParams({
        selectedRecordId : selectedRecordId
    });
    action.setCallback(this, function(response) {
        var state = response.getState();
        
        if (state === "SUCCESS") {
            var CatSubcatcong = response.getReturnValue();
            console.log('CatSubcatcong'+CatSubcatcong);
            component.set("v.MasterItemAttri", {'sobjectType': 'Master_Item__c'});
            helper.setMasterItemAttributes(component, event, helper, CatSubcatcong);
            component.set("v.CatSubcatcong",CatSubcatcong);
        }
    });
    $A.enqueueAction(action);
}
},
cancelAction:function(component, event, helper){
    //$A.get('e.force:refreshView').fire();
    component.set("v.submit",false);
    var fromOpp = component.get("v.fromOppQuote");
    if(fromOpp){
      //  alert('reached here');
       var handleaccadd =component.getEvent("handleopenmodel2");
       handleaccadd.setParams({"closemodel": false});
        handleaccadd.fire();
     //   alert('reached here 11');
        var elements = document.getElementsByClassName("QuoteMaster");
        elements[0].style.display = 'none';   
    }else{
      //  alert('reached here in else');
        var homeEvt = $A.get("e.force:navigateToObjectHome");
        homeEvt.setParams({
            "scope": "Master_Item__c"
        });
        homeEvt.fire();
    }
    
    
}, 
     submitbutton:function(component, event, helper){
     }
})