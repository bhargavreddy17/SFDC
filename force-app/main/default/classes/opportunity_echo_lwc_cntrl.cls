public class opportunity_echo_lwc_cntrl {
    @AuraEnabled
    public static string get_opp_return_type(string oppid){
      string record_id;
        record_id =Schema.SObjectType.opportunity.getRecordTypeInfosByName().get('Echo').getRecordTypeId();
        system.debug('record_id '+record_id);
        return record_id;
    }

}