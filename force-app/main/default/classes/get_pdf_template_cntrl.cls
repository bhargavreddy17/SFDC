public class get_pdf_template_cntrl {
    @AuraEnabled 
    public static void getPdfFileAsBase64String(string pg_name,string opp_id) {
        id Account_id;
        id pick_loc;
        PageReference pdfPage  = new PageReference(pg_name);
        if(pg_name=='Itemized_Pricing'){
            pdfPage = Page.Itemized_pricing;   
        }
        if(pg_name=='Line_Items_Unpriced'){
            pdfPage = Page.Line_Items_Unpriced;   
        }
        if(pg_name=='No_Line_Items'){
            pdfPage = Page.No_Line_Items;   
        }
        if(pg_name=='Itemized_Pricing_Value_Items_Only'){
            pdfPage = Page.Itemized_Pricing_Value_Items_Only;   
        }
        
        pdfPage.getParameters().put('opportunityIds',opp_id);
        pdfPage.setRedirect(true);
        
        
        list<opportunity> opp_list = [select id
                    ,name
                    ,Quote_Number__c
                    ,AccountId
                    ,Pickup_Location__c
                    ,Quote_Version__c                  
                    from opportunity 
                    where id=:opp_id];
        Account_id = opp_list[0].AccountId;
        if(opp_list[0].Pickup_Location__c!=null){
        	pick_loc =opp_list[0].Pickup_Location__c;
        }
        list<Logistics_Cost_by_Location__c> logistic_cost_by_loc = [select id,name from Logistics_Cost_by_Location__c where id =:pick_loc];
        list<account> accnt_list = [select id,name from account where id=:Account_id];
        Opportunity_Quote_Content__c opp_quot_obj = new Opportunity_Quote_Content__c();
        opp_quot_obj.Active__c = true;
        opp_quot_obj.opportunity__c = opp_id ;
        if(opp_list[0].Pickup_Location__c!=null){
        opp_quot_obj.name =accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c;
        }else{
        opp_quot_obj.name =accnt_list[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c;
        }
        insert opp_quot_obj;
        Attachment attach = new Attachment();
        Blob b ;
        if (Test.IsRunningTest()) {
            b = Blob.valueOf('My awesome pdf, but txt');
        } else {
            b = pdfPage.getContentAsPDF();
        }
        
        attach.Body = b;
        attach.Name =  accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c+'.pdf';
        attach.IsPrivate = false;
        attach.ParentId = opp_quot_obj.id;
        insert attach;
        list<Opportunity> opp_queried_list = [select id,Quote_Version__c from opportunity where id=:opp_id];
        opportunity opp_obj = new opportunity();
        opp_obj.Id = opp_id;
        opp_obj.Quote_Template__c =  accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c;
        opp_obj.Quote_Version__c = opp_queried_list[0].Quote_Version__c + 1;
        DateTime dt = system.now() +7;
        Date expiry_date = date.newinstance(dt.year(), dt.month(), dt.day());
        opp_obj.Quote_Expiration_Date__c = expiry_date;
        update opp_obj;
    }
    
    @AuraEnabled 
    public static void push_to_portal(string pg_name,string opp_id) {
        integer version = 0;
        id Account_id;
        id pick_loc;
        String templateName;
        PageReference pdfPage  = new PageReference(pg_name);
        if(pg_name=='Itemized_Pricing'){
            pdfPage = Page.Itemized_pricing;
            templateName='Itemized Pricing';
        }
        if(pg_name=='Line_Items_Unpriced'){
            pdfPage = Page.Line_Items_Unpriced;
            templateName ='Line Items Unpriced';
        }
        if(pg_name=='No_Line_Items'){
            pdfPage = Page.No_Line_Items;
            templateName ='No Line Items';
        }
        if(pg_name=='Itemized_Pricing_Value_Items_Only'){
            pdfPage = Page.Itemized_Pricing_Value_Items_Only; 
            templateName='Itemized Pricing (Value Items Only)';
        }
        
        pdfPage.getParameters().put('opportunityIds',opp_id);
        pdfPage.setRedirect(true);
        
        
        
        list<opportunity> opp_list = [select id
                    ,name
                    ,Quote_Number__c
                    ,AccountId
                    ,Pickup_Location__c
                    ,Quote_Version__c                  
                    from opportunity 
                    where id=:opp_id];
        Account_id = opp_list[0].AccountId;
        pick_loc =opp_list[0].Pickup_Location__c;
        
        list<Logistics_Cost_by_Location__c> logistic_cost_by_loc = [select id,name from Logistics_Cost_by_Location__c where id =:pick_loc];
        list<account> accnt_list = [select id,name from account where id=:Account_id];
        list<Opportunity> opp_queried_list = [select id,Quote_Version__c from opportunity where id=:opp_id];
        opportunity opp_obj = new opportunity();
        opp_obj.Id = opp_id;
        opp_obj.Quote_Template__c =  accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c;
        opp_obj.Quote_Version__c = opp_queried_list[0].Quote_Version__c + 1;
        opp_obj.Template_Type__c =templateName;
        DateTime dt = system.now() +7;
        Date expiry_date = date.newinstance(dt.year(), dt.month(), dt.day());
        opp_obj.Quote_Expiration_Date__c = expiry_date;
        update opp_obj;
        Opportunity_Quote_Content__c opp_quot_obj = new Opportunity_Quote_Content__c();
        opp_quot_obj.Push_To_Portal__c = true;
        opp_quot_obj.Active__c = true;
        opp_quot_obj.name =accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c;
        opp_quot_obj.opportunity__c = opp_id ;
        insert opp_quot_obj;
        system.debug('opp_quot_obj '+opp_quot_obj);
        Attachment attach = new Attachment();
        Blob b ;
        if (Test.IsRunningTest()) {
            b = Blob.valueOf('My awesome pdf, but txt');
        } else {
            b = pdfPage.getContentAsPDF();
        }
        
        attach.Body = b;
     //   attach.Name = pg_name+'.pdf';   
     //   attach.Name = pdfPage.getHeaders().get('inline; filename=');
        attach.Name =  accnt_list[0].name+' - '+logistic_cost_by_loc[0].name+' - '+opp_list[0].Quote_Number__c+'- v'+opp_list[0].Quote_Version__c+'.pdf';
        attach.IsPrivate = false;
        attach.ParentId = opp_quot_obj.id;
        
        insert attach;
        
    }
    
    @AuraEnabled 
    public static void email_pdf(string pg_name,string opp_id) {
        system.debug('pg_name --'+pg_name);
        system.debug('opp_id --'+opp_id);
        list<string> send_to = new list<string>();
        list<Messaging.SingleEmailMessage> maillist = new list<Messaging.SingleEmailMessage>();
        send_to.add('vishal.shrotriya.1819@gmail.com');
        PageReference pdfPage = new PageReference(pg_name);
        if(pg_name=='Itemized_Pricing'){
            pdfPage = Page.Itemized_pricing;   
        }
        if(pg_name=='Line_Items_Unpriced'){
            pdfPage = Page.Line_Items_Unpriced;   
        }
        if(pg_name=='No_Line_Items'){
            pdfPage = Page.No_Line_Items;   
        }
        if(pg_name=='Itemized_Pricing_Value_Items_Only'){
            pdfPage = Page.Itemized_Pricing_Value_Items_Only;   
        }
        system.debug('pdfPage '+pdfPage);
        pdfPage.getParameters().put('opportunityIds',opp_id); 
        pdfPage.setRedirect(true);
        Blob b;
        if (Test.IsRunningTest()) {
            b = Blob.valueOf('My awesome pdf, but txt');
        } else {
            b = pdfPage.getContentAsPDF();
        }
        
        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName(pg_name+'.pdf');
        efa.setBody(b);
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSubject('Quote Template');
        mail.setToAddresses(send_to);
        //mail.setReplyTo('support@availrecovery.com');
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] {efa});  
        
        String htmlBody = 'abcd';
        
        mail.setHtmlBody(htmlBody);
        maillist.add(mail);
        System.debug('maillist'+maillist);
        system.debug('mail '+mail);
        if(maillist.size() > 0){
            System.debug('maillist 1234'+maillist); 
            messaging.sendEmail(maillist);
        } 
    }
    @AuraEnabled 
    public static String Download_pdf(string pg_name,string opp_id) {
        PageReference pdfPage = new PageReference(pg_name);
        if(pg_name=='Itemized_Pricing'){
            pdfPage = Page.Itemized_pricing;   
        }
        if(pg_name=='Line_Items_Unpriced'){
            pdfPage = Page.Line_Items_Unpriced;   
        }
        if(pg_name=='No_Line_Items'){
            pdfPage = Page.No_Line_Items;   
        }
        if(pg_name=='Itemized_Pricing_Value_Items_Only'){
            pdfPage = Page.Itemized_Pricing_Value_Items_Only;   
        }
        //       PageReference pdfPage = Page.pg_name;
      //  pdfPage.getParameters().put('opportunityIds',opp_id); 
      //  pdfPage.setRedirect(true);
       // Blob pdfBlob = pdfPage.getContent();
       // String base64Pdf = EncodingUtil.base64Encode(pdfBlob);
        return 'base64Pdf';
    }
    @AuraEnabled
    public static void update_template_name_on_opportunity(string pg_name,id oppid){
        system.debug('pg_name '+pg_name);
        system.debug('oppid '+oppid);
        
        opportunity oppobj = new opportunity();
        oppobj.id = oppid;
        oppobj.Quote_Template__c = pg_name;
        system.debug('at 181');
        update oppobj;
    }
    @AuraEnabled
    public static void update_opp_service(string service_name,id oppid){
        list<Opportunity_Services__c> opp_service_list =new list<Opportunity_Services__c>();
        list<Opportunity_Services__c> opp_service_existing_list = [select id
                                                                   ,name
                                                                   ,Services__c
                                                                   ,Opportunity_RO__c
                                                                   ,Services_RO__c
                                                                   ,Unit_Price__c
                                                                   ,Unit_price_1__c
                                                                   ,Total_Price__c
                                                                   ,Manually_Updated__c
                                                                   ,Quantity__c,Opportunity__c
                                                                   from Opportunity_Services__c 
                                                                   where Opportunity__c =:oppid ];
        
        
        map<Id,opportunity> opportunity_newmap =new map<id,opportunity>([select id,WHTGLV_Customer_Price__c,
                                                                        WHTGLV_Value_Items_Only_Customer_Price__c,
                                                                       LTL_Customer_Price__c,LTL_Value_Items_Only_Customer_Price__c
                                                                       from opportunity where id=:oppid]);
        system.debug(opp_service_existing_list);
        for(Opportunity_Services__c opp_ser:opp_service_existing_list){
             if(opp_ser.Name =='EasyShip'){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                IF(service_name=='Itemized Pricing and other' && opportunity_newmap.get(opp_ser.Opportunity__c).WHTGLV_Customer_Price__c!=null){
                //    opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_ser.Opportunity__c).WHTGLV_Customer_Price__c;
                }ELSE IF(service_name=='Itemized Pricing Value Items Only' &&  opportunity_newmap.get(opp_ser.Opportunity__c).WHTGLV_Value_Items_Only_Customer_Price__c!=NULL){
                //    opp_ser_obj.Unit_Price__c =opportunity_newmap.get(opp_ser.Opportunity__c).WHTGLV_Value_Items_Only_Customer_Price__c;
                }ELSE{
                //    opp_ser_obj.Unit_Price__c = 0; 
                }
               // opp_ser_obj.id = opp_ser.id;
               // opp_service_list.add(opp_ser_obj); 
            }
            else if(opp_ser.Name =='Logistics (Freight Only)'){
                Opportunity_Services__c opp_ser_obj = new Opportunity_Services__c();
                If(opp_ser.Manually_Updated__c==False){
                IF(service_name=='Itemized Pricing and other' && opportunity_newmap.get(opp_ser.Opportunity__c).LTL_Customer_Price__c!=NULL){
     //               opp_ser_obj.Unit_Price__c = opportunity_newmap.get(opp_ser.Opportunity__c).LTL_Customer_Price__c;
                }ELSE IF(service_name=='Itemized Pricing Value Items Only' && opportunity_newmap.get(opp_ser.Opportunity__c).LTL_Value_Items_Only_Customer_Price__c!=NULL){
      //              opp_ser_obj.Unit_Price__c =opportunity_newmap.get(opp_ser.Opportunity__c).LTL_Value_Items_Only_Customer_Price__c;
                }ELSE{
                    opp_ser_obj.Unit_Price__c = 0; 
                }
                opp_ser_obj.id = opp_ser.id;
                opp_service_list.add(opp_ser_obj); 
                }
            }
        }
        
        if(!opp_service_list.isEmpty()){
    //        update opp_service_list; 
        }
        
    }
    @AuraEnabled
    public static wrap_opp get_opp_details(id oppid){
        system.debug('inside 291');
    boolean pickup_loc; 
    opportunity opportunity_obj = [select id,account.name,Account_Address__c,Pickup_Location__c from opportunity where id =:oppid];
    wrap_opp wrap_obj = new wrap_opp();   
        if(opportunity_obj.Pickup_Location__c == null){
            pickup_loc = true;
            wrap_obj.pickup_not_found = true;
        }else{
            pickup_loc = false;
             wrap_obj.pickup_not_found = false;
        }
        
        if(opportunity_obj.account.name.contains(',')){
             wrap_obj.contains_comma = true;
        }else{
            wrap_obj.contains_comma = false;
        }
        system.debug('wrap_obj '+wrap_obj);
        return wrap_obj;
    }
    
      public class wrap_opp {
      @AuraEnabled public boolean pickup_not_found { get; set; }    
      @AuraEnabled public boolean contains_comma { get; set; }
    }
    
}