public class lot_receive_form_controller {
    @AuraEnabled
    public static recordWrap getdetails(id lotId){
        lot__c lot =[select name,Lot_Value__c,Work_Instruction__c from lot__c where id=:lotId limit 1];
        list<Lot_package__c> Lot_package =[Select id,Name,Package_Type__c,Weight__c from lot_Package__c where lot__c =:lotId];
        list<lot_package> wrapLp_list =new list<lot_package>();
        for(Lot_package__c lp:Lot_package){
            lot_package wrapLp =new Lot_package();
            wrapLp.lot_p_id=lp.Id;
            wrapLp.Lot_p_weight=lp.Weight__c;
            wrapLp.Lot_p_name=lp.Name;
            wrapLp.lot_p_type =lp.Package_Type__c;
            wrapLp.editable_check =false;
            wrapLp.rowClass='blue';
            wrapLp_list.add(wrapLp);
        }
        recordWrap rcd =new recordWrap();
        rcd.lot_receive_name = lot.name;
        rcd.EstimatedValue = lot.Lot_Value__c;
        rcd.LotWorkInstructions = lot.Work_Instruction__c;
        rcd.Lot_package_list=wrapLp_list;
        rcd.packagetype = getPicklistValues('Lot_Package__c', 'Package_Type__c');
        Return rcd;       
    }
    public class recordWrap{
        @AuraEnabled public String lot_receive_name{get;set;}
        @AuraEnabled public Decimal EstimatedValue{get;set;}
        @AuraEnabled public String LotWorkInstructions{get;set;}
        @AuraEnabled public date lot_receive_date{get;set;}
        @AuraEnabled public list<lot_package> Lot_package_list{get; set;}
        @AuraEnabled public List<PickListWrapper> packagetype{get; set;}
    }
    public class lot_package{
        @AuraEnabled public String lot_p_id{get;set;}
        @AuraEnabled public Decimal Lot_p_weight{get;set;}
        @AuraEnabled public String Lot_p_name{get;set;}
        @AuraEnabled public string lot_p_type{get;set;}
        @AuraEnabled public String format{get;set;}
        @AuraEnabled public String rowClass{get;set;}
        @AuraEnabled public boolean editable_check{get;set;}
    }
    @AuraEnabled
    public static list<lot_package> Add_lot_package(id lotid,string packagetype,decimal lpweight,integer lpquantity,string first_batchname,id selected_batch_id){
         
        list<Lot_Package__c> lot_package_list = new list<Lot_Package__c>();
        Lot_Receive_Batch__c lot_batch_obj = new Lot_Receive_Batch__c();
         Lot_Receive_Batch__c new_inserted_lot_batch_obj = new Lot_Receive_Batch__c();
        decimal lot_pkg_weight = lpweight;
        Decimal batch_old_weight;
         Decimal batch_old_quantity;
        system.debug('lotid'+lotid);
        system.debug('lpweight '+lpweight);
        system.debug('lpquantity '+lpquantity);
        system.debug('first_batchname '+first_batchname);
        system.debug('selected_batch_id '+selected_batch_id);
        system.debug('packagetype '+packagetype);
        system.debug('UserInfo.getUiThemeDisplayed '+ UserInfo.getUiThemeDisplayed());
        
        if(selected_batch_id != null){
        lot_batch_obj = [select id,name,Weight__c,Package_Quantity__c from Lot_Receive_Batch__c where id =:selected_batch_id];
        batch_old_weight = lot_batch_obj.Weight__c;
        batch_old_quantity = lot_batch_obj.Package_Quantity__c;
        }
       
        if(lpquantity>1){
           lot_pkg_weight = lpweight/lpquantity; 
        }       
       
        
        if(selected_batch_id == null){
            Lot_Receive_Batch__c lot_rec_obj = new Lot_Receive_Batch__c();
            lot_rec_obj.name = first_batchname;
            lot_rec_obj.Lot__c = lotid;
            lot_rec_obj.Received_Date__c = system.today();
            lot_rec_obj.Weight__c = lpweight;
            lot_rec_obj.Package_Quantity__c = lpquantity;
            lot_rec_obj.Package_Type__c = packagetype;
            
      //      insert lot_rec_obj;
      //      new_inserted_lot_batch_obj = [select id,name from Lot_Receive_Batch__c where id =:lot_rec_obj.id];
        }
        
       
        
            for(integer i=1;i<=lpquantity;i++){
            Lot_Package__c lp_obj =new Lot_Package__c();
            lp_obj.Lot__c =lotid;
            lp_obj.Package_Type__c=packagetype;
            lp_obj.Weight__c =lot_pkg_weight;
                if(selected_batch_id != null){
                   lp_obj.Lot_Receive_Batch__c =selected_batch_id;   
                }else{
                     lp_obj.Lot_Receive_Batch__c = new_inserted_lot_batch_obj.id;  
                }    
          
            lot_package_list.add(lp_obj);
        }
             insert lot_package_list; 
             system.debug('lot_package_list '+lot_package_list);
        
        list<Lot_package__c> Lot_package =[Select id,Name,Package_Type__c,Weight__c from lot_Package__c where id in:lot_package_list];
        list<lot_package> wrapLp_list =new list<lot_package>();
        for(Lot_package__c lp:Lot_package){
            lot_package wrapLp =new Lot_package();
            wrapLp.lot_p_id=lp.Id;
            wrapLp.Lot_p_weight=lp.Weight__c;
            wrapLp.Lot_p_name=lp.Name;
            wrapLp.lot_p_type =lp.Package_Type__c;
            wrapLp.format = 'slds-text-color_success';
            wrapLp.editable_check =true;
            wrapLp.rowClass='red';
            wrapLp_list.add(wrapLp);
        }
        return wrapLp_list;
    }
    public static List<PickListWrapper> getPicklistValues(String objectApiName, String fieldName) {
        List<PickListWrapper> pickListWrapperList = new List<PickListWrapper>();
        try {
            Schema.SObjectType targetType = Schema.getGlobalDescribe().get(objectApiName); //From the Object Api name retrieving the SObject
            Sobject objectName = targetType.newSObject();
            Schema.sObjectType sObjectType = objectName.getSObjectType(); //grab the sobject that was passed
            Schema.DescribeSObjectResult sObjectDescribe = sObjectType.getDescribe(); //describe the sobject
            Map<String, Schema.SObjectField> fieldMap = sObjectDescribe.fields.getMap(); //get a map of fields for the passed sobject
            List<Schema.PicklistEntry> pickListValues = fieldMap.get(fieldName).getDescribe().getPickListValues(); //grab the list of picklist values for the passed field on the sobject
            for (Schema.PicklistEntry pl :pickListValues) {
                //for all values in the picklist list
                if(pl.isActive()) {
                    PickListWrapper pickListdetailobj = new PickListWrapper();
                    pickListdetailobj.label = pl.getLabel();
                    pickListdetailobj.value = pl.getValue();
                    pickListWrapperList.add(pickListdetailobj); //add the value  to our final list
                }
            }
        } catch(Exception ex) {
            System.debug('Exception msg :: ' + ex.getMessage() + ' at line :: ' + ex.getLineNumber() + ' cause :: ' + ex.getCause());
        }
        return pickListWrapperList;
    }
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;   
        
        @AuraEnabled public String value {get; set;}
        @AuraEnabled public String label {get; set;}
    }
    @AuraEnabled
    public static String saveImageFile(String imageUrl, String recordId) {
        try {
            Lot_package__c lp =[Select Name,Lot__c from Lot_Package__c where id =:recordId];
            ContentVersion cVersion = new ContentVersion();
            cVersion.ContentLocation = 'S'; 
            cVersion.PathOnClient = lp.Name+'.png';
            cVersion.Origin = 'H';
            cVersion.OwnerId = UserInfo.getUserId();
            cVersion.Title = lp.Name+'.png';
            cVersion.FirstPublishLocationId=recordId;
            cVersion.VersionData = EncodingUtil.base64Decode(imageUrl.substring(imageUrl.indexOf(',') + 1));
            Insert cVersion;
            
            Id conDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cVersion.Id].ContentDocumentId;
            list<ContentDocumentLink> cDocLink_list = new list<ContentDocumentLink>();
            
            ContentDocumentLink cDocLink = new ContentDocumentLink();
            cDocLink.ContentDocumentId = conDocument;
            cDocLink.LinkedEntityId = recordId;
            cDocLink.ShareType = 'I';
            cDocLink.Visibility = 'AllUsers';
            // cDocLink_list.add(cDocLink);
            
            ContentDocumentLink cDocLink1 = new ContentDocumentLink();
            cDocLink1.ContentDocumentId = conDocument;
            cDocLink1.LinkedEntityId = lp.Lot__c;
            cDocLink1.ShareType = 'I';
            cDocLink1.Visibility = 'AllUsers';
            cDocLink_list.add(cDocLink1);
            system.debug('cDocLink_list'+cDocLink_list);
            Insert cDocLink_list;
            return 'success';
            
        }catch(Exception e){
            system.debug('---------- ' + e.getMessage());
            return JSON.serialize(e.getMessage());
        }
    }
    @AuraEnabled
    public static List<ContentVersion> getVersionFiles(String recordId){
        try {
            return [
                SELECT
                Id,
                Title,
                ContentDocumentId,
                FileType, 
                ContentSize,
                FileExtension,
                VersionNumber,
                CreatedDate,
                VersionData,
                FirstPublishLocationId
                FROM ContentVersion
                WHERE FirstPublishLocationId =:recordId and FileExtension!='png'
                ORDER BY CreatedDate DESC
            ];
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static list<ContentVersion> getimageFiles(String recordId){
        try {
            return [
                SELECT
                Id,
                Title,
                ContentDocumentId,
                FileType, 
                ContentSize,
                FileExtension,
                VersionNumber,
                CreatedDate,
                VersionData,
                FirstPublishLocationId
                FROM ContentVersion
                WHERE FirstPublishLocationId =:recordId and FileExtension='png'
                ORDER BY CreatedDate DESC
            ];
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static list<lot_package> update_package(string data){
        system.debug('data '+data);
        list<lot_receive_form_parser> responseWrapperVal = lot_receive_form_parser.parse(data);
        list<Lot_package__c> lst_lot_package =New list<Lot_package__c>();
        for(lot_receive_form_parser obj :responseWrapperVal){
            system.debug('obj'+obj);
            Lot_package__c obj_quote =new Lot_package__c();
            obj_quote.id=obj.lot_p_id;
            if(obj.Lot_p_weight !=null){
                obj_quote.Weight__c =obj.Lot_p_weight;
            }
            if(obj.lot_p_type !=null){
                obj_quote.Package_Type__c =obj.lot_p_type;
            }
            lst_lot_package.add(obj_quote);
        }
        update lst_lot_package;
        list<Lot_package__c> Lot_package =[Select id,Name,Package_Type__c,Weight__c from lot_Package__c where id in:lst_lot_package];
        list<lot_package> wrapLp_list =new list<lot_package>();
        for(Lot_package__c lp:Lot_package){
            lot_package wrapLp =new Lot_package();
            wrapLp.lot_p_id=lp.Id;
            wrapLp.Lot_p_weight=lp.Weight__c;
            wrapLp.Lot_p_name=lp.Name;
            wrapLp.lot_p_type =lp.Package_Type__c;
            wrapLp.format = 'slds-text-color_success';
            wrapLp.editable_check =true;
            wrapLp_list.add(wrapLp);
        }
        return wrapLp_list;
    }

    @AuraEnabled
    public static Lot_receve_wrapper get_batch_list(string lotid){
        system.debug('lotid '+lotid);
       lot__c lotobj = [select id,name from Lot__c where id=:lotid]; 
        
       list<Lot_Receive_Batch__c> lot_recv_batch_list_dummy = new list<Lot_Receive_Batch__c>(); 
       list<Lot_Receive_Batch__c> lot_recv_batch_list = [Select id,name 
                                                          from Lot_Receive_Batch__c 
                                                          where Lot__c =: lotid];
        
        Lot_receve_wrapper wrap_obj = new Lot_receve_wrapper(); 
        wrap_obj.Lot_Name = lotobj.name;
        wrap_obj.lot_recev_wrap_list = lot_recv_batch_list;
        return wrap_obj;
      
    }

    public class Lot_receve_wrapper {
        @AuraEnabled public list<Lot_Receive_Batch__c> lot_recev_wrap_list;
        @AuraEnabled public String Lot_Name;
        
        
    }    
    
    @AuraEnabled
    public static list<Lot_Receive_Batch__c> create_new_batch(string lotid, string pkg_type){
       
        lot__c lot_obj = [select id,name from lot__c where id =:lotid];
        
        map<string,id> mapofbatch=new map<string,id>();
        list<Lot_Receive_Batch__c> lot_recv_batch_list = [Select id,name 
                                                          from Lot_Receive_Batch__c 
                                                          where Lot__c =: lotid];
        system.debug('size '+lot_recv_batch_list.size());
         system.debug('list batch recev '+lot_recv_batch_list);
        for(Lot_Receive_Batch__c batch_obj:lot_recv_batch_list){
            mapofbatch.put(batch_obj.name,batch_obj.id);
        }
        
         system.debug('mapofbatch '+mapofbatch);
        integer batch_size=lot_recv_batch_list.size()+1;
        string batch_name = 'Batch - '+lot_obj.name+ '-'+ Integer.valueOf(batch_size);
        
        boolean isfound=false;
        while(isfound==false){
            if(mapofbatch.containskey(batch_name)){
                integer batch_total_size=Integer.valueOf(batch_size)+1;
                batch_name='Batch - '+lot_obj.name+ '-'+batch_total_size;  
            }else{
                system.debug('does not contains batch');
                isfound=true;
            }
        }
        system.debug('batch_name '+batch_name);
        Lot_Receive_Batch__c lot_rec_obj = new Lot_Receive_Batch__c();
        lot_rec_obj.name = batch_name;
        lot_rec_obj.Lot__c = lotid;
        lot_rec_obj.Received_Date__c = system.today();
        lot_rec_obj.Package_Quantity__c = 0;
        lot_rec_obj.Package_Type__c = pkg_type;
        RecursiveTriggerHandler.skip_all_lot_trigger = true;
        insert lot_rec_obj;
        
        list<Lot_Receive_Batch__c> lot_recv_batch_list_latest = [Select id,name 
                                                          from Lot_Receive_Batch__c 
                                                          where Lot__c =: lotid
                                                          order by Createddate desc];
        
        return lot_recv_batch_list_latest;
    }
}