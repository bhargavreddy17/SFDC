public with sharing class lwc_delete_record_cntrl {

    @AuraEnabled
    public static Records deleted_record(string objectname,string recordid){
          Records rec = new Records();

       List<AggregateResult> asset = new  List<AggregateResult>();
        String query = 'SELECT Id,max(name) rcname FROM ' + objectName +' WHERE Id =\''+recordid +'\' Group By Id';
         system.debug(query);
        asset = Database.query(query);
        system.debug(objectname);
        rec.objname = objectname;
        rec.rec_Id = (string)asset[0].get('id');
        rec.rec_name = (string)asset[0].get('rcname');
        rec.deletdby=UserInfo.getUserId();
        rec.deletdate=system.now();
    /*    List<String> Deletebylist =New List<String>();
        String check ;
        String strdeleteby=label.deletebylabel;
		Deletebylist  =strdeleteby.split(','); 
        map<String,String> map_del =New Map<String,String>();
        for(String str:Deletebylist){
            map_del.put(str,str);
        }
        if(map_del.containsKey(UserInfo.getUserId())){
        rec.deletdbyCheck=true;   
        }else{
           rec.deletdbyCheck=false;
        } */
     return rec;
   }
    @AuraEnabled
    public static string save_and_delete(string objtname,string recdid,string recname,
                                          string dlt_by,datetime dlt_date,string reasn){
            Deleted_Records__c dltrcd=new Deleted_Records__c();
               dltrcd.Name=recname;
               dltrcd.Deleted_by__c=dlt_by;
               dltrcd.Deleted_Date__c=dlt_date;
               dltrcd.Reason__c=reasn;
               dltrcd.Object_Name__c=objtname;
               dltrcd.Record_Id__c=recdid;
               insert dltrcd;
        
        sObject sObj = Schema.getGlobalDescribe().get(objtname).newSObject() ;
             Del_Record rec_obj =new Del_Record();
             list<String>str =new list<string>();
                                              str.add(recdid);
             rec_obj.rec_Id=str;
             rec_obj.objname =objtname;
             deleterecportal(Json.serialize(rec_obj));                            
             sObj.id=recdid;
             delete sObj;
        return objtname;
    }
    public class Del_Record {
      public String objname { get; set; }    
      public list<String> rec_Id { get; set; }
    }
     public class Records {
      @AuraEnabled
      public String objname { get; set; }
      @AuraEnabled
      public String rec_Id { get; set; }
      @AuraEnabled
      public String rec_name { get; set; }
      @AuraEnabled
      public String deletdby { get; set; }
      @AuraEnabled
      public Datetime deletdate { get; set; }
    //  @AuraEnabled
    //  public Boolean deletdbyCheck { get; set; }
    }
     @future(callout=true)    
    public static void deleterecportal(string Account_detail){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://sfdcm.itadusa.com/api/removeFromPortal');        
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(120000);
        request.setMethod('POST');
        request.setBody(Account_detail);
        system.debug(Account_detail);
       HttpResponse response = http.send(request);
        if (response.getStatusCode() == 200) {
           
            System.debug('DEBUFF-'+response.getBody());
        } else {
            System.debug('DEBUFF-'+response.getBody());
        }
        
    }
   
}