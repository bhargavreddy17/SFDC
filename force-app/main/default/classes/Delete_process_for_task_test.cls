@istest
public class Delete_process_for_task_test {
    
    @isTest static void Delete_process_for_asset_test(){
        List<task> t = new List<task>{ new task(
  //      WhatID = opp[0].id,
        Subject='Donni',
        Status='Completed',
        Priority='Normal'
      )};

        insert t;  
          Database.executeBatch(new Delete_process_for_task(),1);
    }

}