public class AccountTriggerCOntroller {
    
    public static void  GenerateWFHCode(list<Account> accountList){
        
        
        for(Account a:accountList){
            if(a.WFHCode__c == null){
            a.WFHCode__c = GenCode(5);
            }
            
        }

    } 
    
    public static void updateGenerateWFHCode(list<Account> accountList, map<ID,Account> oldAccountmap){
         system.debug('test ' + accountList);
        list<Account> toGenerateAccount= new list<Account>();    
        for(Account a:accountList){
            if(a.CustomerPortalAccess__c== true && a.CustomerPortalAccess__c!= oldAccountmap.get(a.Id).CustomerPortalAccess__c){
            system.debug('test ' + a);
                if(a.WFHCode__c == '' || a.WFHCode__c == null){
                a.WFHCode__c = GenCode(5);
                }
                
            } 
        }

    }
    
    public static string GenCode(Integer len){
        final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        while (randStr.length() < len) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        
        return randStr;
        
    }
    
    public static void account_portal_access_to_upstream_type(list<Account> acclist){
        for(Account acc:acclist){
            if(acc.CustomerPortalAccess__c == true){
                acc.Type = 'Upstream';
            }
        }
    }
     public static void phone_format(list<Account> acclist){
        
        for(Account acc:acclist){
            if(acc.Phone != null){
                
           
            string phn=acc.Phone.replaceAll('[^a-zA-Z0-9]',' ');
            string phnstr =phn.replaceAll( '\\s+', '');
            system.debug('acc.Phone.isAlphaSpace() '+phnstr+' '+phnstr.isAlphaNumeric()); 
            if(acc.Phone.length()==10){
                acc.Phone_US__c=acc.Phone;
            }
            else if(acc.Phone.length()>10 && phnstr.isNumeric()){
                
                acc.Phone_US__c=phnstr.right(10);
            }
            else if(acc.Phone.length()<10 || phnstr.isAlphaNumeric()){
                acc.Phone_US__c='';
            }
            } 
        }
        
    }

}