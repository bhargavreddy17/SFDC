@isTest
public class CreateDataDestruction_Test {
    
    @istest static void CreateDDRecords(){
     /*    Lot__c lots = TestDataFactory.CreateLot(True);
         Cat_Subcat_Config__c cats = TestDataFactory.createcategory(True); */
        
        CreateDataDestruction.CreateDDRecords('a1h2E0000020iRYQAY','a1X2E000003I2NjUAK','Recycled Out');
        //a1h2h000000lpHJAAY
        //CreateDataDestruction.CreateDDRecords('a1h2h000000lpHJAAY','a1X2E000003I2NjUAK','Recycled Out');
        
    }

}