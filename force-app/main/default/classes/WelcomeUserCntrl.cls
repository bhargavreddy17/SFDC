public class WelcomeUserCntrl {
   
    @AuraEnabled 
    public static user fetchUser(){
        List<User> u = [select id , Account.Name , Contact.Name, IsportalEnabled  from user
                  where id =: userInfo.getUserId() and IsportalEnabled =true
                  LIMIT 1];
        return (! u.isEmpty())? u[0] : new User();
    }
}