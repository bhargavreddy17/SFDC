public class settlementStatamentLotCntrl {
    public List<Asset__c> lstAssets  {get;set;}
    public List<AggregateResult> lstAssetCategory  {get;set;}    
    public List<AggregateResult> lstAssetStage  {get;set;}
    public List<Lot_Service__c> lstLotService  {get;set;}
    public List<Asset__c> lstAssets1  {get;set;}
    public Lot__c lot{get;set;}
    public Account AccObj {get;set;}
    public string my_doc_name{get;set;}
    
    public id lotid;
    
    public settlementStatamentLotCntrl(ApexPages.StandardController controller) {
        Id lotId = controller.getId();
        //list<Lot__c> lotlist = new list<Lot__c>();
        //lotlist =[select id from Lot__c WHERE id = :lotId  ];
        //for(Lot__c ls : lotlist){
        //    lotid = ls.Lot__c;
        //}
        
        lstAssetStage = [select Asset_Stage__c, count(id) AssetCount    from Asset__c where Lot_No__r.ID = :lotid   
                         Group By Asset_Stage__c ];
        
        lstAssetCategory = [select count(id) AssetCount,  Category_Config__r.Category__c, Category_Config__r.Subcategory__c from Asset__c 
                            WHERE Lot_No__r.ID = :lotid  Group By  Category_Config__r.Category__c, Category_Config__r.Subcategory__c ];
        
        //	lstAssets = [Select id, Name, Asset_Stage__c, Model__c From Asset__c WHERE Lot_No__r.ID = :lotid ];
        
        //lstAssets1 = [Select id, Name, Asset_Stage__c, Model__c From Asset__c Where Lot_No__c =: 
        //              lotSettlementId and Allocated__c = true];
        
        lstLotService = [select Id, Service_Type__c,  Value__c ,Quantity__c,Unit_Price__c ,Total_Value__c,Description__c 
                         from Lot_Service__c where Lot_Services__c = :lotid];
        
        lot = [Select id, Name,LotsName__c,Account__c, Internal_Brand__c,Account_Name__c From Lot__c WHERE ID = :lotid ];//Modified by Pradeep Barla for 1084
        AccObj =[Select id,Internal_Brand__c From Account Where Id = :lot.Account__c];
        String FileName = 'Settlement Statement - '+ lot.Account_Name__c  + ' - ' + lot.Name+'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
        my_doc_name = FileName;
        system.debug('my_doc_name '+my_doc_name);
    }
    
    public list<AggregateResult> resellerlist {
        get { return lstAssetCategory;}
    }
    
    public list<AggregateResult> AssetStageList {
        get { return lstAssetStage;}
    }
    
    public list<Lot_Service__c>LotServiceList {
        get { return lstLotService;}
    }
    
}