({
    
    handlecancel:function(component,event,helper){
        var fromOpp = component.get("v.fromcontactopp");
        if(fromOpp){
            var elements = document.getElementsByClassName("QuoteMaster");
            elements[0].style.display = 'none';   
        }else{
            var homeEvt = $A.get("e.force:navigateToObjectHome");
            homeEvt.setParams({
                "scope": "Account_Address__c"
            });
            homeEvt.fire();
        }
    },
    handlesubmit:function(component,event,helper){
       
        try{
            //var today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");    
            //alert('1111');
            event.preventDefault();
            var fields = event.getParam("fields");
            //alert('2222');
            //fields["Received_Date__c"] =today;  
            component.find("Accountaddressrecordform").submit(fields);
            
            //alert('3333');
        } catch(ex){
            console.log(ex.message);
            alert(ex.message);
            return;
        }      
        var fromOpp = component.get("v.fromcontactopp");        
        if(!fromOpp){ 
            $A.get("e.force:closeQuickAction").fire();
        }
        else{
            var elements = document.getElementsByClassName("QuoteMaster");
            elements[0].style.display = 'none';
        }    
    }, 
    handleOnSuccess : function(component, event, helper) {
     alert('Reached there');
        var record = event.getParam("response");
         var handleaccadd =component.getEvent("AccountAddressshandle");
        handleaccadd.setParams({"AccountAddress": record.id});
        handleaccadd.fire();
    try{
        

        var fromOpp = component.get("v.fromcontactopp");
        var record = event.getParam("response");
        var value = [{ 
            type: 'Account_Address__c', 
            id: record.id, 
            label: "navigate", 
        }]; 

        //alert(record.id);
//		component.find("AccountAddress").get("v.body")[0].set("v.values", record.id); 
        
        component.find("AccountAddress").set("v.value",record.id);
        if(!fromOpp){ 
            
        var record = event.getParam("response");
        var navEvt = $A.get("e.force:navigateToSObject");
           // alert(record.id);
        navEvt.setParams({
            "recordId": record.id,
            "slideDevName": "detail"
        });
        navEvt.fire();  
        }
        else{
                var elements = document.getElementsByClassName("QuoteMaster");
                elements[0].style.display = 'none';
            	var record = event.getParam("response");
        }   
            
        
    } catch(ex){
        console.log(ex.message);
    }
    
    
} ,
})