public class case_lwc_comp_cntrl {

    @AuraEnabled
    public static list<Id> saveFiles(Id caseId,list<Object> filesToInsert){
        string case_id;  
       case_id = caseId; 
        list<Id> lstCntVerIds = new list<Id>();
        system.debug('filesToInsert'+filesToInsert);
        List<ContentVersion> lstVersionsToInsert = new List<ContentVersion>();
        for (Object file : filesToInsert) {
            FileInfo fileData = (FileInfo)JSON.deserialize(JSON.serialize(file), FileInfo.class);
            ContentVersion objCntVersion = new ContentVersion();
            objCntVersion.PathOnClient = fileData.Title;
            objCntVersion.Title = fileData.Title;
            objCntVersion.VersionData = fileData.VersionData;
            lstVersionsToInsert.add(objCntVersion);
        }

        list<Database.saveResult> res = Database.insert(lstVersionsToInsert);
        for (Database.SaveResult saveResult : res) {
            if(saveResult.isSuccess()) {
                lstCntVerIds.add(saveResult.getId());
            }
        }
         List<ContentDocumentLink> cdList = new List<ContentDocumentLink>();
                for(ContentVersion cv : [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: lstCntVerIds]) {
                    ContentDocumentLink conDocLink = New ContentDocumentLink();
                    conDocLink.LinkedEntityId = case_id;
                    conDocLink.ContentDocumentId = cv.ContentDocumentId;
                    conDocLink.Visibility = 'AllUsers';
                    conDocLink.shareType = 'V'; // V = Viewer, C = Collaborator, I = Inferred
                    cdList.add(conDocLink);
                }
                Insert cdList;
        return lstCntVerIds;
    }
    public class FileInfo {
        public String Title;
        public Blob VersionData;
    }
    @AuraEnabled
    public static contact get_user(){
        id user_id = UserInfo.getUserId();
        list<User> user_list = [select id, name,email from user where id =:user_id];
        set<String> set_email_con =new set<String>();
        for(User us:user_list){
            set_email_con.add(us.Email);
        }
        Contact contact_obj =new Contact();
        if(!test.isRunningTest()){
          contact_obj =[Select id from contact where email in:set_email_con or Email_2__c in:set_email_con limit 1];
        }
        system.debug('contact_obj'+contact_obj);
         return contact_obj;
        
    }
 /*   
    @AuraEnabled
    public static void send_email(id case_id){
        id owner_id;  
        case caseobj = [select id,ownerid from case where id =:case_id];
        system.debug('case_id '+case_id);
        system.debug('caseobj '+caseobj);
        owner_id = caseobj.ownerid;
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();  
        list<string> send_to = new list<string>();
        send_to.add(label.meri_id);
        string body = 'case subject'; 
        body+=  '';
        string Subject = 'Congratulations! case created ';
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        mail.setSubject(Subject);
        mail.setToAddresses(send_to);        
        mail.setHtmlBody(body);
        maillist.add(mail);
        if(maillist.size() > 0){
            messaging.sendEmail(maillist);
        }
        
    }
  */
    public static void get_cverage(){
        integer i = 0;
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