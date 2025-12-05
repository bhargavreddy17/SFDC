@istest
public class Quote_calc_mass_Approval_cntrl_test {
    
    @testSetup static void test_data_set_up(){
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Account accountObj = TestDataFactory_New.createAccount(true,'Upstream');
        Account_Address__c accountAddress = TestDataFactory_New.createAccountAddress(true,accountObj.Id,'Pickup');
        Contact contactObj = TestDataFactory_New.createContact(true, accountObj.Id);
        Location__c location = TestDataFactory_New.createLocation(false, 'Warehouse',true);
        Insert location;
        Cat_Subcat_Config__c catConfigObj  = TestDataFactory_New.CreateCatConfig(true); 
        Master_Item__c MasterItemObj  = TestDataFactory_New.CreateMasterItem(true, catConfigObj.id ); 
        
        test.startTest();
        Opportunity oppObj = TestDataFactory_New.CreateOpportunity(true, accountObj.Id, contactObj.Id );
        RecursiveTriggerHandler.isFirstTime=true;
        Quote_Calculation__c QCalc = New Quote_Calculation__c();
        QCalc.Master_Item__c = MasterItemObj.id;
        QCalc.CategoryConfig__c = catConfigObj.id;
        QCalc.Opportunity__c = oppObj.id;                        
        qcalc.Quantity__c=1;
        qcalc.Unit_Weight_Manual__c=1;
        qcalc.Extended_Weight__c=1;
        qcalc.Unit_Value_Manual__c=1;
        qcalc.Offer_Price_Manual__c = 10;
        insert qcalc;  
        test.stopTest();
        system.debug('oppObj 1' +oppObj); 
        oppObj.approval_required__c = true;
        update oppObj;
       
    }
    
    @istest
    public static void fetchPendingApprovalRecords_test(){
         Opportunity oppObj =[Select id,approval_required__c,name from Opportunity];
        Quote_calculation_mass_Approval_cntrl.fetchPendingApprovalRecords(oppObj.id);
    }       
    
    @istest
    public static void massApproveRecords_test(){
        List<Quote_Calculation__c> OppQuoteCalc =[select id,name,Unit_Offer_Price__c,Offer_Price_Manual__c from Quote_Calculation__c];
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(OppQuoteCalc[0].id);
		Approval.ProcessResult result = Approval.process(app);
        Master_Item__c MasterItemObj =[Select id from Master_Item__c limit 1];
        Cat_Subcat_Config__c catConfigObj =[Select id from Cat_Subcat_Config__c limit 1];
        Opportunity oppObj =[Select id from Opportunity];
		Quote_Calculation__c QCalc = New Quote_Calculation__c();
        QCalc.Master_Item__c = MasterItemObj.id;
        QCalc.CategoryConfig__c = catConfigObj.id;
        QCalc.Opportunity__c = oppObj.id;                        
        qcalc.Quantity__c=1;
        qcalc.Unit_Weight_Manual__c=1;
        qcalc.Extended_Weight__c=1;
        qcalc.Unit_Value_Manual__c=1;
        qcalc.Offer_Price_Manual__c = 10;
        insert qcalc; 
        string quote_id = OppQuoteCalc[0].id;
        string comments = '"hello"';
        
        String comment_data =  '[{'+
            '   \"comments\":\"hello\"'+ 
            '}]';
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId IN:OppQuoteCalc
            
        ];
         String selected_data =  '[{'+
            '   \"name\":\"'+OppQuoteCalc[0].Name+'\",'+
            '   \"objectRecordId\":\"'+OppQuoteCalc[0].id+'\",'+
            '   \"objType\":\"Quote_Calculation__c",'+
            '   \"PIWId\":\"'+listPIWs[0].Id+'\",'+
            '   \"status\":"pending",'+
            '   \"unitOfferPrice\":\"'+OppQuoteCalc[0].Unit_Offer_Price__c+'\",'+
            '   \"unitPriceManual\":\"'+OppQuoteCalc[0].Offer_Price_Manual__c+'\"'+
            '}]';
         String selected_datacustom=  '[{'+
            '   \"name\":\"'+OppQuoteCalc[0].Name+'\",'+
            '   \"objectRecordId\":\"'+OppQuoteCalc[0].id+'\",'+
            '   \"objType\":\"Quote_Calculation__c",'+
            '   \"Id\":\"'+qcalc.Id+'\",'+
            '   \"status\":"pending",'+
            '   \"unitOfferPrice\":\"'+OppQuoteCalc[0].Unit_Offer_Price__c+'\",'+
            '   \"unitPriceManual\":\"'+OppQuoteCalc[0].Offer_Price_Manual__c+'\"'+
            '}]';
        String obj_data =  '[{'+
            '   \"Id\":\"'+OppQuoteCalc[0].id+'\",'+
            '   \"unitPriceManual\":\"'+OppQuoteCalc[0].Unit_Offer_Price__c+'\"'+
            '}]';
        system.debug('comment_data '+comment_data); 
        Custom_quote_approval_cntrl.get_opp_details(oppObj.id);  
        Custom_quote_approval_cntrl.sendapprovalRecords(selected_datacustom,oppObj.id);  
        Custom_quote_approval_cntrl.update_Quote_calc(obj_data);
        Quote_calculation_mass_Approval_cntrl.massApproveRecords(selected_data,comment_data,oppObj.Id,'testing');
        
         
    }
        @istest
    public static void massrejectRecords_test(){
        List<Quote_Calculation__c> OppQuoteCalc =[select id,name,Unit_Offer_Price__c,Offer_Price_Manual__c from Quote_Calculation__c];
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(OppQuoteCalc[0].id);
		Approval.ProcessResult result = Approval.process(app);
		
        string quote_id = OppQuoteCalc[0].id;
        string comments = '"hello"';
        Opportunity oppObj =[Select id from Opportunity];
        String comment_data =  '[{'+
            '   \"comments\":\"hello\"'+ 
            '}]';
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId IN:OppQuoteCalc
            
        ];
        String selected_data =  '[{'+
            '   \"name\":\"'+OppQuoteCalc[0].Name+'\",'+
            '   \"objectRecordId\":\"'+OppQuoteCalc[0].id+'\",'+
            '   \"objType\":\"Quote_Calculation__c",'+
            '   \"PIWId\":\"'+listPIWs[0].Id+'\",'+
            '   \"status\":"pending",'+
            '   \"unitOfferPrice\":\"'+OppQuoteCalc[0].Unit_Offer_Price__c+'\",'+
            '   \"unitPriceManual\":\"'+OppQuoteCalc[0].Offer_Price_Manual__c+'\"'+
            '}]';
        system.debug('selected_data '+selected_data);
        system.debug('comment_data '+comment_data);
        Quote_calculation_mass_Approval_cntrl.massRejectRecords(selected_data,comment_data,oppObj.Id,'testing');
    }
       @istest
    public static void partialmassrejectRecords_test(){
        List<Quote_Calculation__c> OppQuoteCalc =[select id,name,Unit_Offer_Price__c,Offer_Price_Manual__c from Quote_Calculation__c];
        Approval.ProcessSubmitRequest app = new Approval.ProcessSubmitRequest();
		app.setObjectId(OppQuoteCalc[0].id);
		Approval.ProcessResult result = Approval.process(app);
		
        string quote_id = OppQuoteCalc[0].id;
        string comments = '"hello"';
        Opportunity oppObj =[Select id from Opportunity];
        String comment_data =  '[{'+
            '   \"comments\":\"hello\"'+ 
            '}]';
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId IN:OppQuoteCalc
            
        ];
        String selected_data =  '[{'+
            '   \"name\":\"'+OppQuoteCalc[0].Name+'\",'+
            '   \"objectRecordId\":\"'+OppQuoteCalc[0].id+'\",'+
            '   \"objType\":\"Quote_Calculation__c",'+
            '   \"PIWId\":\"'+listPIWs[0].Id+'\",'+
            '   \"status\":"pending",'+
            '   \"unitOfferPrice\":\"'+OppQuoteCalc[0].Unit_Offer_Price__c+'\",'+
            '   \"unitPriceManual\":\"'+OppQuoteCalc[0].Offer_Price_Manual__c+'\"'+
            '}]';
        system.debug('selected_data '+selected_data);
        system.debug('comment_data '+comment_data);
        Quote_calculation_mass_Approval_cntrl.rejectSelectedRecord(selected_data,comment_data,selected_data,oppObj.id,'testing');
        Quote_calculation_mass_Approval_cntrl.send_consolidated_email(oppObj.Id);
    }
    
    
}