/**
 * Apex class:                    Purpose : 
 * Controlled by:        called by:  
 * **/
@Istest 
public class CreateLotfromopportunityCntrl_Test {
    @istest static void Method1(){
       Id recordid;
        
        opportunity opp = Testdatafactory.CreateOpportunity(True);
        CreateLotfromopportunityCntrl.GetOpportunity(recordid);
     //   CreateLotfromopportunityCntrl.fetchRecordTypeValues();
    }
    @isTest static void Method2(){
        CreateLotfromopportunityCntrl.fetchRecordTypeValues();
        CreateLotfromopportunityCntrl.getRecTypeId('Master');
    }

}