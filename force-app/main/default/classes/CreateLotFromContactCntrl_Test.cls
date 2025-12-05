@isTest
public class CreateLotFromContactCntrl_Test {
 @isTest(seeAllData=True)
    static void Method1(){
       Id recordid;
        
        //SandBox
        //CreateLotFromContactCntrl.GetContact('003P000001O5lm0IAB');
        //Production
        CreateLotFromContactCntrl.GetContact('0032E00002Uz5BXQAZ');
        
     //   CreateLotfromopportunityCntrl.fetchRecordTypeValues();
    }
    @isTest static void Method2(){
        CreateLotFromContactCntrl.fetchRecordTypeValues();
        CreateLotFromContactCntrl.getRecTypeId('Master');
    }
}