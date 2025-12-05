({
	doInit : function(component, event, helper) {
		helper.doinithelper(component, event, helper);
	},
    handleaccountaddressfromcreate : function(component, event, helper){
        var receivedaddress = event.getParam("AccountAddress");
        component.find('AccountAddress').set('v.value',receivedaddress);
      //  component.set('v.Account_Address__c',receivedaddress);
        alert(receivedaddress);
    },
    
     PerformAction : function(component, event, helper) {
        component.set("v.openmodel",true);
        
    },
        closeModal:function(component,event,helper){  
            alert('11');
        var cmpTarget = component.find('editDialog');
        var cmpBack = component.find('overlay');
        $A.util.removeClass(cmpBack,'slds-backdrop--open');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        component.set('v.openmodel',false);
        component.set('v.fromcontactopp',false);
        component.set('v.Accountaddressid','a1T2h000000QDlEEAW');
            alert('a1T2h000000QDlEEAW');
        
    },

    
    handlesubmit :function(component, event, helper) {
        event.preventDefault();
        try{
        var fields= event.getParam('fields');
        console.log(JSON.stringify(fields));
           helper.uploadOpp(component, event, helper,fields);
            //helper.uploadHelper(component, event,fields);
        }
        catch(e){
            console.log(e);
        }
    },
    
    
    handlecancel:function(component,event,helper){
        $A.get("e.force:closeQuickAction").fire();
    }
   
})