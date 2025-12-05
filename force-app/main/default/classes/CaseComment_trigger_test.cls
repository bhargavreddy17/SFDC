@istest
public class CaseComment_trigger_test {
    @istest
    public static void test1(){
        Case case_obj =new Case();
        Case_obj.Subject ='Testing High';
        Case_obj.Priority ='High';
        Case_obj.SuppliedEmail ='testing@gamil.com';
        insert Case_obj;
        CaseComment fc =new CaseComment();
        fc.CommentBody ='test from Anonymous';
        fc.ParentId =Case_obj.id;
        insert fc;
        fc.CommentBody ='test from Anonymous1';
        update fc;
    }
}