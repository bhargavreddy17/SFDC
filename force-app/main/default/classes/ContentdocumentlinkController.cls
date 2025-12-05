public class ContentdocumentlinkController {
    
    public static void updateOpportunityField(list<ContentDocumentLink> newcontentdocument){
        List<Id> listOfContentdocId= new  List<Id>();
        Set<Id> oppidList= new  Set<Id>();
        List<ContentDocumentLink> listOfContentdoclinkId= new  List<ContentDocumentLink>();
        List<Opportunity> opportunityList= new  List<Opportunity>();
        
        for(ContentDocumentLink cd: newcontentdocument){
            system.debug('cd.Id: ' +cd.Id);
            if(cd.LinkedEntityId.getSObjectType().getDescribe().getName()== 'Opportunity'){
                listOfContentdocId.add(cd.Id);
                oppidList.add(cd.LinkedEntityId);
            }
        }
        
        if(listOfContentdocId.size()> 0){
            listOfContentdoclinkId=[Select id ,ContentDocument.Title,LinkedEntityId from ContentDocumentLink
                                    where id in: listOfContentdocId];
            Map<Id,Opportunity> mapofopp= new Map<Id,Opportunity>([Select id,Attached_Files__c from Opportunity where id in:oppidList ]);            
            for(ContentDocumentLink cd: listOfContentdoclinkId){
                String updatedFileName;
                if(mapofopp.get(cd.LinkedEntityId).Attached_Files__c != null){
                    updatedFileName= mapofopp.get(cd.LinkedEntityId).Attached_Files__c + ',' + cd.ContentDocument.Title;
                }else{
                    updatedFileName = cd.ContentDocument.Title;
                }
                
                opportunityList.add(new Opportunity(id= cd.LinkedEntityId,Attached_Files__c = updatedFileName));
            }
            
            if(opportunityList.size()> 0){
                update opportunityList;
            }
            
        }
    }
    public static void updateInAccount(list<ContentDocumentLink> newcontentdocument){
        List<Id> listOfContentdocId= new  List<Id>();
        Set<Id> contactidList= new  Set<Id>();     
        for(ContentDocumentLink cd: newcontentdocument){
            system.debug('cd.Id: ' +cd.Id);
            if(cd.LinkedEntityId.getSObjectType().getDescribe().getName()== 'Contact'){
                contactidList.add(cd.LinkedEntityId);
            }
        }
        if(contactidList.size()>0){
            list<ContentNote> ContentNote_list =[SELECT Id,LatestPublishedVersionId,TextPreview,Title FROM ContentNote WHERE Id =:newcontentdocument[0].ContentDocumentId];
            Set<Id> Set_Ids = New Set<Id>();
        	list<Contact> Con_list =[Select Id,AccountId From Contact Where Id In:contactidList];
            For(Contact con:Con_list){
                Set_Ids.add(con.AccountId);
            }
            List<ContentDocumentLink> cdlList =New List<ContentDocumentLink>();
            for(Id cd: Set_Ids){
                  ContentDocumentLink cdl = new ContentDocumentLink();
    				cdl.ContentDocumentId = newcontentdocument[0].ContentDocumentId; 
                	cdl.LinkedEntityId =cd;
    				cdl.ShareType = 'V'; 
    				cdlList.add(cdl);
            }
            insert cdlList;
        }
    }
    
    public static void deletefile(list<ContentDocumentLink> oldcontentdoc){
        List<Id> listOfContentdocId= new  List<Id>();
        Set<Id> oppidList= new  Set<Id>();
        List<ContentDocumentLink> listOfContentdoclinkId= new  List<ContentDocumentLink>();
        List<Opportunity> opportunityList= new  List<Opportunity>();
        
        for(ContentDocumentLink cd: oldcontentdoc){
            if(cd.LinkedEntityId.getSObjectType().getDescribe().getName()== 'Opportunity'){
                listOfContentdocId.add(cd.Id);
                oppidList.add(cd.LinkedEntityId);
            }
        }
        
        listOfContentdoclinkId=[Select id ,ContentDocument.Title,LinkedEntityId from ContentDocumentLink
                                where id in: listOfContentdocId and LinkedEntityId in: oppidList];
        Map<Id,Opportunity> mapofopp= new Map<Id,Opportunity>([Select id,Attached_Files__c from Opportunity where id in:oppidList ]);    
        for(ContentDocumentLink cd: listOfContentdoclinkId){
            system.debug('testing ' + cd);
            String updatedFileName;
            if(mapofopp.get(cd.LinkedEntityId).Attached_Files__c != null){
                if(mapofopp.get(cd.LinkedEntityId).Attached_Files__c.contains(cd.ContentDocument.Title)){
                     system.debug('in ' + cd);
                    updatedFileName =mapofopp.get(cd.LinkedEntityId).Attached_Files__c.remove(cd.ContentDocument.Title);
                    updatedFileName=updatedFileName.removeEnd(',');
                    updatedFileName=updatedFileName.removeStart(',');
                        }
                opportunityList.add(new Opportunity(id= cd.LinkedEntityId,Attached_Files__c = updatedFileName));
            } 
        }
        if(opportunityList.size()> 0){
            update opportunityList;
        }
    }
}