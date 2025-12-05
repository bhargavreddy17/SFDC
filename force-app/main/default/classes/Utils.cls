/**
* @author       Ivan Klyuchevv
* @date         29/09/2021
* @description  Send email method. 
*/
public class Utils {
    
    public static void sendEmail(String subject, List<String> emailRecepients, String body, String attachment)
    {
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject(subject);
        mail.setHtmlBody(body); 
        mail.setToAddresses(emailRecepients);
        
        if(attachment <> null)
        {
            Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
            attach.setContentType('application/txt');
            attach.setFileName('Details.txt');
            attach.setInline(false);
            attach.Body = Blob.valueOf(attachment);
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attach });
        }
        
        mails.add(mail);

        Messaging.sendEmail(mails); 
    }
    
    /*public static Messaging.SingleEmailMessage createEmail(String subject, List<String> emailRecepients, String body, String attachment)
    {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject(subject);
        mail.setHtmlBody(body); 
        mail.setToAddresses(emailRecepients);
        
        if(attachment <> null)
        {
            Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
            attach.setContentType('application/csv');
            attach.setFileName('Details.csv');
            attach.setInline(false);
            attach.Body = Blob.valueOf(attachment);
            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attach });
        }
        
        return mail;
    }*/
}