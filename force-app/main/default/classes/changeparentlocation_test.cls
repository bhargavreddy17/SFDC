@istest
public class changeparentlocation_test {
    @istest
    public static void test1(){
        Location__c locObj = new Location__c();
        locObj.Name = 'Location1';
        locObj.Type__c='Warehouse'; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj.Default_Shipping__c=false;
        insert locObj;
        
        Location__c locObj1 = new Location__c();
        locObj1.Name = 'Location1';
        locObj1.Type__c='Box'; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj1.Default_Shipping__c=false;
        insert locObj1;
        
        changeparentlocation.update_parent_location(locObj.id,locObj1.id);
    }

}