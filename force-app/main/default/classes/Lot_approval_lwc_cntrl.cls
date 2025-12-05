public class Lot_approval_lwc_cntrl {
    @AuraEnabled
    public static wrapper_details get_discrepancy_assets(id lot_id){
        system.debug('lot_id '+lot_id);
        Set<Id> set_process_instanc_id = New Set<Id>();
        list<lot__c> lot_list = [Select id,Name 
                                 ,(Select Comments From ProcessSteps ORDER BY CreatedDate DESC limit 1)
                                 ,(SELECT Id,Status,Lastactor.Name,lastmodifieddate FROM ProcessInstances ORDER BY CreatedDate DESC limit 1) 
                                 from lot__c where id =:lot_id];
        for(lot__c lot:lot_list){
           set_process_instanc_id.add(lot.ProcessInstances[0].Id); 
        }
        Map<String,ProcessInstanceStep> map_instance =New Map<String,ProcessInstanceStep>();
        List<ProcessInstanceStep> list_instanc=[SELECT id,Comments,StepStatus,ProcessInstanceId,CreatedDate FROM ProcessInstanceStep where ProcessInstanceId =:set_process_instanc_id ORDER BY CreatedDate DESC];
        system.debug('list_instanc '+list_instanc);
        
        list<asset__c> returned_astlist = new list<asset__c>();
        list<asset__c> astlist = [select id,name,sold_price__c,FMV_for_Settlement__c 
                                  from asset__c 
                                  where lot_no__c =:lot_id];
        system.debug('astlist '+astlist);
        for(asset__c ast:astlist){
            if(ast.Sold_Price__c != ast.FMV_for_Settlement__c){
                returned_astlist.add(ast);
            }
        }
        wrapper_details wrap_obj = new wrapper_details(); 
        wrap_obj.asset_list = returned_astlist;
        if(list_instanc[0].StepStatus == 'Started'){
          wrap_obj.pending = false;  
        }else{
          wrap_obj.pending = true; 
        }
        return wrap_obj;
    }
    
    public class wrapper_details {
        
        @AuraEnabled
        public boolean pending;
        
        @AuraEnabled
        public list<asset__c> asset_list;
    }
    
    @AuraEnabled
    public static string approve_lot(id lot_id){
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId =:lot_id
            And ActorId =: UserInfo.getUserId()
        ];
        Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
        List < Approval.ProcessWorkitemRequest > approvalRequests = new List < Approval.ProcessWorkitemRequest >();    
            req.setAction( 'Approve' );
            req.setWorkitemId( listPIWs[0].Id );
            approvalRequests.add( req );
            Approval.process( approvalRequests );
        
        lot__c lot_obj = new lot__c();
        lot_obj.id = lot_id;
        lot_obj.Lot_Status__c= 'Settled';
        lot_obj.Pending_For_Approval__c = false;
        lot_obj.isSettled__c = true;
        update lot_obj;
           return 'Success';
     
    }
    
    @AuraEnabled
    public static string reject_lot(id lot_id){
        
        List < ProcessInstanceWorkitem > listPIWs = [
            SELECT Id, ActorId, ProcessInstance.Status, ProcessInstance.TargetObjectId,
            ProcessInstance.TargetObject.Name, ProcessInstance.TargetObject.Type
            FROM ProcessInstanceWorkitem
            WHERE ProcessInstance.TargetObjectId =:lot_id
            And ActorId =: UserInfo.getUserId()
        ];
        Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
        List < Approval.ProcessWorkitemRequest > approvalRequests = new List < Approval.ProcessWorkitemRequest >();    
            req.setAction( 'Reject' );
            req.setWorkitemId( listPIWs[0].Id );
            approvalRequests.add( req );
            Approval.process( approvalRequests );
         lot__c lot_obj = new lot__c();
        lot_obj.id = lot_id;
        lot_obj.Pending_For_Approval__c = false;
        update lot_obj;
           return 'Success';
     
    }
  
    
}