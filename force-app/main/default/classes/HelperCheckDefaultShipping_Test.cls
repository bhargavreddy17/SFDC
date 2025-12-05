/*
Created By   :Emp 1100                                              Created date  :29/1/2020
ControlledBy :HelperCheckDefaultShippingAonLoc                                     :Test class 
Purpose      :Test class of HelperCheckDefaultShippingAonLoc                     
controlled by   :HelperCheckDefaultShipping                         88%  covered By
*/
@Istest
public class HelperCheckDefaultShipping_Test {
    @isTest static void Method1(){
    Location__c loc=   Testdatafactory.CreateLocation(True);
     list<Location__c>  localist = new list<Location__c>();
        localist.add(loc);
         HelperCheckDefaultShippingAonLoc.ShowError(localist);
    }
    
}