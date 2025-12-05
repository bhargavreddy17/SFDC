global class SFDC2Portal_entity_count_Schedulable implements Schedulable
{
    global void execute(SchedulableContext sc)
    {
        SFDC2Portal_entity_count_Batch entity = new SFDC2Portal_entity_count_Batch ();
        database.executebatch(entity,10);
    }
   
}