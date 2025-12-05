public class contractforLotServiceVf_cntrl {
    public list<contractDataWrapper> contractList{get;set;}
     public list<contractaccWrapper> contractaccList{get;set;}
    public list<revshare> revshareList{get;set;}
    
    
 public contractforLotServiceVf_cntrl(ApexPages.StandardController stdController) {    
     contractList= new List<contractDataWrapper>();
     List<contractDataWrapper> contractList1= new List<contractDataWrapper>();
     contractaccList= new List<contractaccWrapper>();
      revshareList= new List<revshare>();
       Id accId = stdController.getId();
      //   system.debug('lotId'+lotId);
      //   Id lotId = 'a1h2h000000ffO8AAI'; 
      account acc=[Select name, OwnerId from Account where Id=:accId];
      list<user> uss=[Select Name,Phone,Email from User where id=:acc.OwnerId];
     string account=accId;
     for(user us: uss){
         contractaccWrapper condata =new contractaccWrapper();
         condata.AM_Name=us.Name;
         condata.Am_Phone=us.Phone;
         condata.Am_Email=us.Email;
         contractaccList.add(condata);
     }
	       
      list<Contract__c> Contracts=[Select Id,Account__r.name,
                                   Contract_Type__c,
                                   Category_Config__r.name,
                                   Master_Item__c ,
                                   Calculate_Settlement_by__c ,
                                   Logistics_Charge_Parameter__c,
                                   Unit_Price__c,Description__c
                                   ,Default_Contract__c 
                             	  from Contract__c 
                                  where Account__c =:accId
                                  or Default_contract__c=true ORDER BY Contract_Type__c ASC NULLS FIRST];
     
      Map<String,Contract__c> Map_Contractrev=New Map<String,Contract__c>();
 		for(Contract__c contract:Contracts){
                string Search_String;
                if(contract.Contract_Type__c=='Revenue Share'){
                    Search_String=account+'_'+contract.Category_Config__c;
                }
               if(contract.account__c==null && !Map_Contractrev.containskey(Search_String) && Search_String!=null){
                	Map_Contractrev.put(Search_String,contract); 
                }if(contract.account__c!=null && Search_String!=null){
                    Map_Contractrev.put(Search_String,contract);
                }
        }
     for(Contract__c cntrt : Map_Contractrev.values()){
         revshare revobj= new revshare();
         Integer rev;
         if(cntrt.Calculate_Settlement_by__c=='50% Rev Share'){
             rev=50;
         }
         if(cntrt.Calculate_Settlement_by__c=='60% Rev Share'){
            rev =60;
         }
         if(cntrt.Calculate_Settlement_by__c=='70% Rev Share'){
             rev=70;
         }
         if(cntrt.Calculate_Settlement_by__c=='75% Rev Share'){
             rev=75;
         }
         revobj.revsh=rev;
         revshareList.add(revobj);
     }
     Map<String,Contract__c> Map_Contract=New Map<String,Contract__c>();
     Map<String,Contract__c> Map_Default_Contract=New Map<String,Contract__c>();
            for(Contract__c contract:Contracts){
                string Search_String;
                if(contract.Contract_Type__c=='Category Config'){
                    Search_String=account+'_'+contract.Category_Config__c;
                }
                if(contract.Contract_Type__c=='Data Destruction'){
                    Search_String=account+'_DataDestruction';
                }
                if(contract.Contract_Type__c=='Logistics'){
                    Search_String=account+'_Logistics';
                }                
                if(contract.Default_contract__c==true && !Map_Contract.containskey(Search_String) && Search_String!=null){
                	Map_Contract.put(Search_String,contract); 
                }if(contract.account__c!=null && Search_String!=null){
                    Map_Contract.put(Search_String,contract);
                }
                 if(contract.Default_contract__c==true && Search_String!=null){
                     string defaultstr;
                     if(contract.Contract_Type__c=='Category Config'){
                     	defaultstr='Category '+contract.Category_Config__r.name;
                     }else if(contract.Contract_Type__c=='Data Destruction'){
                         defaultstr=contract.Contract_Type__c;
                     }else if(contract.Contract_Type__c=='Logistics'){
                         defaultstr=contract.Contract_Type__c+' '+contract.Logistics_Charge_Parameter__c;
                     }
                     system.debug('defaultstr'+defaultstr);
                	Map_Default_Contract.put(defaultstr,contract); 
                }
                
              system.debug('1112'+Search_String+'----'+contract);  
            }
     system.debug('1112---'+Map_Contract.size());
        String FileName = 'ITAD Contract - '+acc.name+' - '+system.today().format()+'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
        List<String> assetsId = new List<String>();
     system.debug('0000--'+Contracts);
        for(Contract__c cntrt : Map_Contract.values()){
            system.debug('0000--'+cntrt);
            contractDataWrapper condata =new contractDataWrapper();
                condata.Contract_type=cntrt.Contract_Type__c;
            if(cntrt.Contract_Type__c=='Category Config'){
                condata.Contract_type='Category';
                condata.Category_log=cntrt.Category_Config__r.name;
      /*          if(cntrt.Category_Config__r.name=='Tape Storage - Tape Media'){
                    condata.Unit_price=1;
                    condata.Description='NIST 800-88 Erasure or Physical Destruction';
                   // contractList.add(condata);
                }else if(cntrt.Category_Config__r.name=='Printer - Copier'){
                    condata.Unit_price=40;
                    condata.Description='R2 certified processing';
                  //  contractList.add(condata);
                }
                else if(cntrt.Category_Config__r.name=='Display - CRT Monitor'){
                    condata.Unit_price=30;
                    condata.Description='R2 certified processing';
                   // contractList.add(condata);
                }else if(cntrt.Category_Config__r.name=='Display - Television'){
                    condata.Unit_price=30;
                    condata.Description='R2 certified processing';
                  //  contractList.add(condata);
                }else if(cntrt.Category_Config__r.name=='Printer - LaserJet'){
                    condata.Unit_price=5;
                    condata.Description='R2 certified processing';
                   // contractList.add(condata);
                }
                else if(cntrt.default_contract__c==true){
                    condata.Unit_price=0;
                    condata.Description=cntrt.Description__c;
                   // contractList.add(condata);
                }
                else{   */
                    condata.Unit_price='$'+cntrt.Unit_Price__c; 
                    condata.Description=cntrt.Description__c;
          //      }
                contractList1.add(condata);
            }else if(cntrt.Contract_Type__c=='Data Destruction'){
                condata.Contract_type=cntrt.Contract_Type__c;
               // condata.Category_log='Hard Drive';
                
                condata.Unit_price='$'+cntrt.Unit_Price__c; 
                
                
                condata.Description=cntrt.Description__c;
                contractList1.add(condata);
            }else if(cntrt.Contract_Type__c=='Logistics'){
                condata.Contract_type=cntrt.Contract_Type__c;
                
                if(cntrt.Logistics_Charge_Parameter__c =='Percentage Markup'){
                  condata.Unit_price= 'Market Rate';
                    condata.Category_log='';
                }else{
                  condata.Unit_price='$'+cntrt.Unit_Price__c;
                    condata.Category_log=cntrt.Logistics_Charge_Parameter__c;
                }
               
                condata.Description=cntrt.Description__c;
                contractList1.add(condata);
            }
        }
     for(Contract__c cntrt : Map_Default_Contract.values()){
         system.debug('12121212'+cntrt);
     }
     for(contractDataWrapper contlist:contractList1){
         system.debug('12121212'+Map_Default_Contract);
         system.debug('12121212'+contlist);
         string defaultstr;
         if(contlist.Contract_type=='Category'){
                     	defaultstr=contlist.Contract_type+' '+contlist.Category_log;
                     }else if(contlist.Contract_type=='Data Destruction'){
                         defaultstr=contlist.Contract_type;
                     }else if(contlist.Contract_type=='Logistics'){
                         defaultstr=contlist.Contract_type+' '+contlist.Category_log;
                     }
         system.debug('12121212'+defaultstr);
         system.debug('12121212'+Map_Default_Contract.get(defaultstr));
         if(Map_Default_Contract.containskey(defaultstr)){
         contlist.Description=Map_Default_Contract.get(defaultstr).Description__c==null ? '':Map_Default_Contract.get(defaultstr).Description__c;
         }
             contractList.add(contlist);
         system.debug('12121212'+contlist);
         system.debug('12121212');
     }
     system.debug('111--'+contractList1);
 }
     public class contractDataWrapper{
        public String Contract_type{get;set;}
        public String Category_log {get;set;} 
        public String Description{get;set;}
        public String Unit_price {get;set;}
 		
    }
     public class contractaccWrapper{
        public String AM_Name{get;set;}
        public String Am_Phone {get;set;} 
        public String Am_Email{get;set;}
     }
     public class revshare{
        public Integer revsh{get;set;}
       
     }
}