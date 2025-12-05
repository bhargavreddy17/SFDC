@isTest
public class deleteAccountrelatedRecord_Test {
    
    @isTest(SeeAllData=true)
    static void deleteAccountRelated() {
          
            test.startTest();
              deleteAccountrelatedRecord.deleterelatedrecord();
            deleteAccountrelatedRecord testsche = new deleteAccountrelatedRecord();
		String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, testsche );
           
            test.stopTest();
        
        
    }

}