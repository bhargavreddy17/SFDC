public class contract_lwc_controller {
    
    @AuraEnabled
    public static string user_info(){
        
        Id profileId= userinfo.getProfileId();
        String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
        system.debug('ProfileName'+profileName);
        
        return profileName;
    }
}