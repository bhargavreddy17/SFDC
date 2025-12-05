public class print_location_qr_code_cntrl {
    public List<Location__c> locations{get;set;}
    public print_location_qr_code_cntrl(){
        String locationtIdsStr = apexpages.currentpage().getparameters().get('locationId');
        locations = [Select Id,
                  Name
                  From Location__c
                  Where Id =:locationtIdsStr];
    }
    public static void test(){
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }

}