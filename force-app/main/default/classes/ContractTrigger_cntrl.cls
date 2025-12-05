public class ContractTrigger_cntrl {
    public static void contractname(list<Contract__c> List_contract){
        set<Id> set_acc_id =New Set<Id>();
        set<Id> set_Category_id =New Set<Id>();
        set<Id> set_MasterItem_id =New Set<Id>();
        for(Contract__c contract:List_contract){
            if(contract.Default_Contract__c == false){
                set_acc_id.add(contract.Account__c);
            }
            
            set_Category_id.add(contract.Category_Config__c);
            set_MasterItem_id.add(contract.Master_Item__c);
        }
        Map<Id,Cat_Subcat_Config__c> category_Map=New Map<Id,Cat_Subcat_Config__c>([Select Id, Name From Cat_Subcat_Config__c Where Id =:set_Category_id]);
        Map<Id,Master_Item__c> MasterItem_Map=New Map<Id,Master_Item__c>([Select Id, Name From Master_Item__c Where Id =:set_MasterItem_id]);
        Map<Id,Account> acc_Map;
        if(set_acc_id.size()>0){
            acc_Map=New Map<Id,Account>([Select Id, Name From Account Where Id =:set_acc_id]);
        }
        
        for(Contract__c contract:List_contract){
            String CntrctName;
            if(contract.Default_Contract__c == false){
                
                if(contract.Contract_Type__c=='Category Config'){
                    CntrctName=acc_Map.get(contract.Account__c).Name+' '+contract.Contract_Type__c+' '+category_Map.get(contract.Category_Config__c).Name;
                }else if(contract.Contract_Type__c=='Part Number Value'){
                    CntrctName=acc_Map.get(contract.Account__c).Name+' '+contract.Contract_Type__c+' '+MasterItem_Map.get(contract.Master_Item__c).Name;
                }
                else{
                    CntrctName=acc_Map.get(contract.Account__c).Name+' '+contract.Contract_Type__c;
                }
                
            }else{
                if(contract.Contract_Type__c=='Category Config'){
                    CntrctName='Default Contract '+contract.Contract_Type__c+' '+category_Map.get(contract.Category_Config__c).Name;
                }
                else if(contract.Contract_Type__c=='Part Number Value'){
                    CntrctName='Default Contract '+contract.Contract_Type__c+' '+MasterItem_Map.get(contract.Master_Item__c).Name;
                }
                else{
                    CntrctName='Default Contract '+contract.Contract_Type__c;
                }
            }
            contract.Name=CntrctName;
            contract.Unique_Contract_Name__c=CntrctName;
        }
    }
    public static void markupvalidation(list<Contract__c> List_contract){
        for(Contract__c cntrt:List_contract){
            if(cntrt.Contract_Type__c=='Logistics' && cntrt.Logistics_Charge_Parameter__c=='Percentage Markup'){
                if(cntrt.Logistic_Percentage_Markup__c>100 || cntrt.Logistic_Percentage_Markup__c<0){
                    cntrt.adderror('Percentage Markup should be in 0 - 100');
                }
            }
        }
    }
}