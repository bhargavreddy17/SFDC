({
	setMasterItemAttributes : function(c, e, h, CatSubcatcong){
      //  alert(CatSubcatcong.IsHard_Drive_Capacity__c);
        if(CatSubcatcong.IsHard_Drive_Capacity__c){
            c.set("v.MasterItemAttri.IsPermanent_MasterItemAttri__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_MasterItemAttri__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Speed__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Speed__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Speed__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Type__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_type__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_type__c", false);
        }
        
        if(CatSubcatcong.IsScreen_Size__c){
            c.set("v.MasterItemAttri.IsPermanent_Screen_Size__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Screen_Size__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Speed__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Speed__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Speed__c", false);
        }
        
        if(CatSubcatcong.IsSODIMM__c){
            c.set("v.MasterItemAttri.IsPermanent_SODIMM__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_SODIMM__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Capacity__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Capacity__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Capacity__c", false);
        }
        
        if(CatSubcatcong.IsHard_Drive_Size__c){
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Size__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Hard_Drive_Size__c", false);
        }
        
        if(CatSubcatcong.IsMemory_Type__c){
            c.set("v.MasterItemAttri.IsPermanent_Memory_Type__c", true);
        } else{
            c.set("v.MasterItemAttri.IsPermanent_Memory_Type__c", false);
        }
        
    }
    
})