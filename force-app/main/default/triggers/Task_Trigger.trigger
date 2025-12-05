trigger Task_Trigger on Task (Before Delete,After insert,After Update, After Delete, before Insert) {
    If(Trigger.isbefore){
        if(trigger.isInsert){
            Task_Trigger_Controller.task_with_account(Trigger.New);
        }
    }
    If(Trigger.isbefore){
        if(trigger.isDelete){
            Task_Trigger_Controller.prevent_task_delete(Trigger.Old);
        }
    }
    If(Trigger.isAfter){
        If(Trigger.isInsert || Trigger.isUpdate){
            Task_Trigger_Controller.Task_Check_box(Trigger.new);
        }
        If(Trigger.isDelete){
            Task_Trigger_Controller.Task_Check_box(Trigger.old);
        }   
        
    }
}