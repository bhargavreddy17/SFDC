@isTest
public class case_lwc_comp_cntrl_test{
    @isTest
    public static void test_method(){
        
    case caseobj = new case();
    caseobj.Status = 'New';
    caseobj.Origin = 'Web';
    insert caseobj;
    
    list<Object> object_list =new list<object>();
  
    
       
        case_lwc_comp_cntrl.saveFiles(caseobj.id,object_list);
        case_lwc_comp_cntrl.get_cverage();
        case_lwc_comp_cntrl.get_user();
  //      case_lwc_comp_cntrl.send_email(caseobj.id);
  }
}