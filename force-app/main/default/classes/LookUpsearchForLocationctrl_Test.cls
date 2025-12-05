/**  Apex class : 
 * Emp 1100    
 * Controlled by :: LookUpsearchforLocationscntrl
 * 
 * **/
@isTest
public class LookUpsearchForLocationctrl_Test {
     @isTest static void getResults(){
        Id recId;
         
            
         Location__c location = new Location__c();
         location.Name = 'Test1';  
         location.Type__c = 'Warehouse';
         insert location;
         
        LookUpsearchforLocationscntrl.getResults('Location__c ','Name', 'test', 'Warehouse');
        LookUpsearchforLocationscntrl.SObJectResult sr = new  LookUpsearchforLocationscntrl.SObJectResult('Location__c ',location.ID);
     
    }
    
}