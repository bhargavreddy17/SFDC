@isTest
public class Attachment_trigger_cntrl_test {
 @istest
    public static void test_method(){
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseAccGenerator());
        Opportunity_Quote_Content__c opp_quot_obj = new Opportunity_Quote_Content__c();
        opp_quot_obj.Active__c = true;
        
        opp_quot_obj.name ='pdf';
        insert opp_quot_obj;

        Attachment attach = new Attachment();
        Blob b ;
        b = Blob.valueOf('My awesome pdf, but txt');
        attach.Body = b;
        attach.Name =  'pdf.pdf';
        attach.IsPrivate = false;
        attach.ParentId = opp_quot_obj.id;
        insert attach;
    }
}