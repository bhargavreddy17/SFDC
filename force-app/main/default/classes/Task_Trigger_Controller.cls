Public class Task_Trigger_Controller {
    Public Static void Task_Check_box(list<Task> Task_List){
        system.debug('Task_List->'+Task_List);
        Set<Id> Con_Ids = New Set<Id>();
        For(Task task_obj:Task_List){
            Con_Ids.add(task_obj.WhoId);
        }
        List<Contact> Conlist =[Select Id, Name From Contact where Id In:Con_Ids];
        
        if(Conlist.size() >0)
        {
            List<Contact> Con_list_update= New List<Contact>();
            
            List<AggregateResult> Arg_task_list =[Select Count(Id),WhoId from Task 
                                                  where WhoId IN:Con_Ids 
                                                  AND (Status='Open' OR Status='Not Started') 
                                                  Group By WhoId];
            
            Map<Id,AggregateResult> Map_Task= New Map<Id,AggregateResult>();
            
            For(AggregateResult Tack_obj:Arg_task_list){
                Map_Task.put((Id)Tack_obj.get('WhoId'),Tack_obj);
            }
            
            For(Contact Con:conlist){
                Contact Con_Obj= New Contact();
                Con_Obj.Id=Con.Id;
                If(Map_Task.containsKey(Con.Id)){
                    Con_obj.Have_Open_Tasks__c=True;
                }else{
                    Con_obj.Have_Open_Tasks__c=False;
                }
                Con_list_update.add(Con_obj);
            }
            
            Update Con_list_update;
        }
    }
    Public Static void task_with_account(list<Task> Task_List){
        system.debug('Task_List->'+Task_List);
        Set<Id> Con_Ids = New Set<Id>();
        For(Task task_obj:Task_List){
            Con_Ids.add(task_obj.WhoId);
        }
        Set<Id> Acc_Set=New Set<Id>();
        Map<Id,Id> Map_Con_Acc = New Map<Id,Id>();
        List<Contact> List_Contact =[Select Id,AccountId From Contact Where Id In :Con_Ids];
        For(Contact con:List_Contact){
            Acc_Set.add(con.AccountId);
            Map_Con_Acc.put(Con.ID,con.AccountId);
        }
       // Map<Id,Account> Map_account = New Map<Id,Account>([Select Id From Account Where Id In :Acc_Set]);
       // Map<Id,Id> Map_Con_Acc = New Map<Id,Id>();
        For(Task task_obj:Task_List){
           task_obj.WhatId=Map_Con_Acc.get(task_obj.WhoId);
        }
        
    }
    
    Public Static void prevent_task_delete(list<Task> Task_List){
  //      datetime taskdate = system.now().date().addDays((-1)*Integer.valueof(label.Task_completed_date));
        for(Task task_obj:Task_List){
            if(task_obj.Status != 'Completed'){
                task_obj.adderror('Task Cannot Be Deleted');  
            }
          
        }
        
    }
}