trigger Case_trigger on Case (before insert, before update,After Update,After Insert) {
    switch on Trigger.operationType {        
        when BEFORE_INSERT {
            Case_trigger_cntrl.beforeInsert(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
        when BEFORE_UPDATE {
            Case_trigger_cntrl.beforeUpdate(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
        when AFTER_INSERT {
            Case_trigger_cntrl.afterInsert(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
        when AFTER_UPDATE {
            Case_trigger_cntrl.afterUpdate(Trigger.New,Trigger.Newmap,Trigger.Old,Trigger.Oldmap);
        }
    }
}