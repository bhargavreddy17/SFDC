@isTest
public class TestDataFactory_New {
    public static Account createAccount(Boolean isInsert, String accountType){
        Account accObj = new Account();
        accObj.Name = 'Test Account';
        accObj.Type = accountType;
        accObj.Shipping_Vendor__c= true;
       // accObj.Service_Vendor__c= true;
        if(isInsert){
            insert accObj;
        }
        return accObj;
    }
    public static Account createSecondaryShipVendor(Boolean isInsert, String accountType){
        Account accObj = new Account();
        accObj.Name = 'Test Account acct';
        accObj.Type = accountType;
        accObj.Shipping_Vendor__c= true;
       // accObj.Service_Vendor__c= true;
        if(isInsert){
            insert accObj;
        }
        return accObj;
    }

    public static Account createAccount(Boolean isInsert, String accountType, string accountname){
        Account accObj = new Account();
        accObj.Name = accountname;
        accObj.Type = accountType;
        accObj.Shipping_Vendor__c= true;
        if(isInsert){
            insert accObj;
        }
        return accObj;
    }


    public static Account_Address__c createAccountAddress(Boolean isInsert, Id accountId, String addressType){
        Account_Address__c  accadd = new Account_Address__c ();
        accadd.Name = 'Account Address';
        accadd.Account__c = accountId;
        accadd.Type__c = addressType; //'Pickup', 'Shipping', 'Billing'
        if(isInsert){
            insert accadd;
        }
        return accadd;
        
    }
    public static Contact createContact(Boolean isInsert, Id accountId){
        Contact conObj = new Contact();
        conObj.LastName = 'LastName';
        conObj.AccountId = accountId;
        conObj.Customer_Portal_Access__c = true;
        conObj.Title = 'abc';
        if(isInsert){
            insert conObj;
        }
        return conObj;
    }
     public static Contact createContact1(Boolean isInsert, Id accountId){
        Contact conObj = new Contact();
        conObj.LastName = 'LastName1';
        conObj.AccountId = accountId;
          conObj.Customer_Portal_Access__c = false;
        if(isInsert){
            insert conObj;
        }
        return conObj;
    }
    
    public static Location__c createLocation(Boolean isInsert,String LocationType, boolean isDefault){
        Location__c locObj = new Location__c();
        locObj.Name = 'Location';
        locObj.Type__c=LocationType; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj.Default_Shipping__c=isDefault;
        if(isInsert){
            insert locObj;
        }
        return locObj;
    }
    public static Location__c createLocation2(Boolean isInsert,String LocationType, boolean isDefault){
        Location__c locObj = new Location__c();
        locObj.Name = 'Location2';
        locObj.Type__c=LocationType; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj.Default_Shipping__c=isDefault;
        if(isInsert){
            insert locObj;
        }
        return locObj;
    }
    
    public static Location__c createLocation3(Boolean isInsert,String LocationType, boolean isDefault){
        Location__c locObj = new Location__c();
        locObj.Name = 'Location3';
        locObj.Type__c=LocationType; //'Warehouse', 'Pallet', 'Box', 'Shelf'
        locObj.Default_Shipping__c=isDefault;
        if(isInsert){
            insert locObj;
        }
        return locObj;
    }
    
    public  static Lot__c CreateLot(
        Boolean isInsert
        , String lotRecordType
        , Account accountObj
        , ID contactID
        , ID locationID
        , ID accountAddressId
        , Boolean isQuanityCheck){
            
            Profile p = [select Id from profile where Name = 'System Administrator'];
            
            User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];
            
            RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: lotRecordType];
            
            Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            
            lotObj.Account__c = accountObj.Id;
            lotObj.Contact__c = contactID;
            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accountObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.Customer_Expectation__c = 'Revenue Share / FMV';
            lotObj.Calculate_Settlement_By__c='Tiered FMV formula';

       //     lotObj.isSettled__c = true;
            
            lotObj.Pickup_Address__c = accountAddressId;
            if(isQuanityCheck){
                lotObj.Quantity__c = 2;
            }
            lotObj.Ship_Address__c = locationID;
            lotObj.Processing_Center__c='Texas';
            RecursiveTriggerHandler.isFirstTime = true;
            if(isInsert){                      
                insert lotObj;
            } 
            return lotObj;
        }
    

    public  static Lot__c CreateLot(
        Boolean isInsert
        , String lotRecordType
        , Account accountObj
        , account secondary_shipping_vendor
        , ID contactID
        , ID locationID
        , ID accountAddressId
        , Boolean isQuanityCheck
    , string lot_status){
            
            Profile p = [select Id from profile where Name = 'System Administrator'];
            
            User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];
            
            RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name =: lotRecordType];
            
            Lot__c lotObj = new Lot__c();
            
            lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
            lotObj.Sales_Rep__c = userInfo1.id;
            
            lotObj.Account__c = accountObj.Id;
            lotObj.Contact__c = contactID;
            
            lotObj.Lot_Status__c = lot_status;
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accountObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.Actual_Price_to_Downstream__c=2;
            lotObj.Calculate_Settlement_By__c='Tiered FMV formula';
            lotObj.recycling__c = true;

            lotObj.Secondary_Shipping_Vendor__c = secondary_shipping_vendor.Id;
            lotObj.Secondary_Shipping_Vendor_Actual_Charges__c = 2;
        if(lot_status == 'Settled'){
            lotObj.Settlement_Amount__c = 100;
            lotObj.Buyout_Offer__c=100;
        }
            

            lotObj.isSettled__c = true;
            
            lotObj.Pickup_Address__c = accountAddressId;
            if(isQuanityCheck){
                lotObj.Quantity__c = 2;
            }
            lotObj.Ship_Address__c = locationID;
            if(isInsert){                      
                insert lotObj;
            } 
            return lotObj;
        }



    public  static Lot__c CreateLotWithOpp(Boolean isInsert, String lotRecordType, 
                  Account accountObj, ID contactID, 
                  ID locationID, ID accountAddressId, Boolean isQuanityCheck, Id OppoId){
                      
                      Profile p = [select Id from profile where Name = 'System Administrator'];
                      
                      User userInfo1 = [Select ContactId
                                        , Id,lastname
                                        ,ProfileId 
                                        from User 
                                        where ProfileId =: P.Id limit 1];
                      
                      RecordType rtypes = [Select Name
                                           , Id 
                                           From RecordType 
                                           where sObjectType='Lot__c' 
                                           and isActive=true 
                                           and Name =: lotRecordType];
                      
                      Lot__c lotObj = new Lot__c();
                      
                      lotObj.RecordTypeId = rtypes.Id; //'In-house', 'Brokered'
                      lotObj.Sales_Rep__c = userInfo1.id;
                      
                      lotObj.Account__c = accountObj.Id;
                      lotObj.Contact__c = contactID;
                      
                      lotObj.Lot_Status__c = 'Pending';
                      lotObj.Pickup_Date__c = system.today();
                      lotObj.Priority__c = 'High';
                      lotObj.Estimated_No_of_Assets__c = 2;
                      lotObj.Lot_Value__c = 0;
                      lotObj.Estimated_Shipping_Charges__c =100;
                      lotObj.Pickup_Address__c = accountAddressId;
                      lotObj.Opportunity__c = OppoId;
                      if(isQuanityCheck){
                          lotObj.Quantity__c = 2;
                      }
                      lotObj.Ship_Address__c = locationID;
                      if(isInsert){                      
                          insert lotObj;
                      } 
                      return lotObj;
                      
                  }


    public Static Cat_Subcat_Config__c CreateCatConfig (Boolean isInsert){
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'PC';
        configObj.Subcategory__c = 'Laptop';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        configObj.Caddy__c = true;
        configObj.Stand__c = true;
        configObj.Handset__c = true;
        configObj.Estimated_Weight__c = 30; 
        configObj.Installed_Memory_GB__c = true;
        configObj.Reporting_Category_Amount__c = 9.60;
        
        
        if(isInsert){
            insert configObj;
        }
        return configObj;
    }
    
     public Static Cat_Subcat_Config__c CreateCatConfig_hard_drive (Boolean isInsert){
        
        Cat_Subcat_Config__c configObj = new Cat_Subcat_Config__c();
        configObj.Category__c = 'Component';
        configObj.Subcategory__c = 'Hard Drive';
        configObj.IsSKUAffecting_Installed_Memory_GB__c = true;
        configObj.IsSKUAffecting_Installed_CPU_Model__c = true;
        configObj.IsSKUAffecting_Install_Storage_Capacity__c = true;
        configObj.IsScreen_Size__c = true;
        configObj.Caddy__c = true;
        configObj.Stand__c = true;
        configObj.Handset__c = true;
        configObj.Estimated_Weight__c = 30;   
        configObj.Installed_Memory_GB__c=true;
        configObj.Service_Applied__c=true;
        configObj.Caddy__c=true;
        configObj.Handset__c=true;
        configObj.Stand__c=true;
        configObj.Reporting_Category_Amount__c = 9.60;
        if(isInsert){
            insert configObj;
        }
        return configObj;
    }
    
    public Static Master_Item__c CreateMasterItem(Boolean isInsert, Id CatConfig ){
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = CatConfig;
        mas.Category__c = 'PC';
        mas.Sub_Category__c = 'Laptop';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        mas.Screen_Size__c = '32';
        mas.so_avg_price__c = 500;
        mas.quotehistoryavgprice__c = 500;
        mas.Estimated_Weight__c = 20;
        
        
        
        if(isInsert){
            insert mas;
        }
        return mas;
    }  
    
     public Static Master_Item__c CreateMasterItem1(Boolean isInsert, Id CatConfig ){
        Manufacturer__c mnf = new Manufacturer__c();
        mnf.Name='Dell'; 
        insert mnf;
        
        
        Master_Item__c mas = new Master_Item__c();
        mas.Name = 'Test1';
        mas.Category_Config__c = CatConfig;
        mas.Category__c = 'Component';
        mas.Sub_Category__c = 'Hard Drive';
        mas.Manufacturers__c = mnf.id;
        mas.Part_Number_Manufacturer__c = 'abcdefgh111';
        mas.Default_Disposition__c = 'Testing and Data Destruction';
        mas.Hard_Drive_Speed__c ='2056';
        mas.Hard_Drive_Typee__c = 'Flash';
        mas.Hard_Drive_Size__c = '512';
        mas.Hard_Drive_Capacity_GB__c = 512;
        mas.Memory_Capacity_GB__c = 32;
        mas.Screen_Size__c = '32';
        mas.so_avg_price__c = 500;
        mas.quotehistoryavgprice__c = 500;
        mas.Estimated_Weight__c = 20; 
        
        
        if(isInsert){
            insert mas;
        }
        return mas;
    }  
        
    public Static Sales_Order__c CreateSalesOrder (Boolean isInsert, Id AccountId){
        
        Sales_Order__c SOObj = New Sales_Order__c();
        SOObj.Account__c = AccountId;
        SOObj.SODate__c = System.today();
        SOObj.Type__c = 'Resale';
         SOObj.SO_Stage__c = 'Packaging';
        if(isInsert){
            insert SOObj;
        }
        return SOObj;
    }
    
    public Static Sales_Order__c Create_new_SalesOrder (Boolean isInsert, Id AccountId){
        
        Sales_Order__c SOObj = New Sales_Order__c();
        SOObj.Account__c = AccountId;
        SOObj.SODate__c = System.today();
        SOObj.Type__c = 'Resale';
         SOObj.SO_Stage__c = 'Ready For Shipment';
        if(isInsert){
            insert SOObj;
        }
        return SOObj;
    }
    
    Public Static Asset__C CreateAsset (Boolean isInsert, 
                                        Id masterItemId,  Id LotId,Id CatConfig ){
    
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = masterItemId;
        ass.Lot_No__c = LotId;
        ass.Category_Config__c=CatConfig;
        ass.Disposition__c = 'Test and Data Destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As12';
        ass.Asset_Stage__c = 'Testing And Data Destruction';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Sales_Order_Number__c = null;      
        ass.Defects__c = null;
        ass.Asset_Tags__c = 'abcdefgh'; 
        ass.Next_Step__c = 'Resale';
        ass.Installed_Memory_GB__c=12;
        ass.Stand__c=true;
        ass.Handset__c=true;
        ass.Caddy__c=true;
        ass.Service_Applied__c=true;
        ass.Service_Assigned__c='1';
        ass.Licenses__c='yes';
       // ass.CPU_Model__c = null;                                    
                                   
        //ass.Generate_SKU__c =true;
        
        if(isInsert){
            insert ass;
        }
        
        return ass;
                                            
    }
    
    Public Static Asset__C CreateAsset1 (Boolean isInsert, 
                                        Id masterItemId,  Id LotId,Id CatConfig ,id parentid ){
    
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test-demo';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = masterItemId;
        ass.Lot_No__c = LotId;
        ass.Category_Config__c=CatConfig;
        ass.Disposition__c = 'Resale';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As123456';
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd';
        ass.Sales_Order_Number__c = null;
        ass.Parent_Asset__c = parentid;
        ass.In_Parent_Asset__c = true;                                    
                                                                    
        //ass.Generate_SKU__c =true;
        
        if(isInsert){
            insert ass;
        }
        
        return ass;
                                            
    }
    
     Public Static Asset__C CreateAsset3 (Boolean isInsert, 
                                        Id masterItemId,  Id LotId,Id CatConfig ){
    
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test-demo12';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='New';
        ass.Model__c = masterItemId;
        ass.Lot_No__c = LotId;
        ass.Category_Config__c=CatConfig;
        ass.Disposition__c = 'Testing and data destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = 'As123456789';
        ass.Asset_Stage__c = 'Recycle';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd11';
        ass.Sales_Order_Number__c = null;      
                                    
                                   
        //ass.Generate_SKU__c =true;
        
        if(isInsert){
            insert ass;
        }
        
        return ass;
                                            
    }
    Public Static Asset__C CreateAsset4 (Boolean isInsert, 
                                        Id masterItemId,  Id LotId,Id CatConfig,string serialnumber ){
    
        Location__c lcitem = new Location__c();
        lcitem.Name= 'Test-demo12';
        lcitem.Type__c = 'Box';
        insert lcitem;
                                            
        Asset__c ass = new Asset__c();
        ass.Condition__c ='Used';
        ass.Model__c = masterItemId;
        ass.Lot_No__c = LotId;
        ass.Category_Config__c=CatConfig;
        ass.Disposition__c = 'Testing and data destruction';
        ass.R2_Status__c='R2 Ready For Repair';
        ass.Category__c = 'PC';
        ass.Serial_Number__c = serialnumber;
        ass.Asset_Stage__c = 'Resale';
        ass.Sub_Category__c = 'Laptop';
        ass.Installed_Storage_Capacity_GB__c = 512;
        ass.Location__c=lcitem.id;
        ass.AutoGenSerialNo__c = true;
        ass.Defects__c = '';
        ass.Asset_Tags__c = 'abcd11';
        ass.Sales_Order_Number__c = null;      
                                    
                                   
        //ass.Generate_SKU__c =true;
        
        if(isInsert){
            insert ass;
        }
        
        return ass;
                                            
    }
    

    Public Static Asset__C CreateAsset 
        (Boolean isInsert
         , Id masterItemId
         , Id LotId
         , string asset_stage
         , string condition
         , string r2_status
         , string category
         , string subcategory)
    {
        
        final integer STRING_LENGTH = 3;
        final double MAX = Math.pow(10,STRING_LENGTH) - 1; // Returns 999
        String str_asset_serial_no = String.valueOf(Math.Round(Math.Random() * MAX)).leftPad(STRING_LENGTH,'0');
        
        Asset__c ass = new Asset__c();
        ass.Condition__c = condition; // 'New', 'Used'
        ass.model__c = masterItemId;
        ass.lot_no__c = LotId;

        ass.disposition__c = asset_stage; 
         /*'Testing And Data Destruction', 'Recycle', 'Resale' */
        ass.r2_status__c=r2_status; 
        /* 'R2 Ready For Repair' */
        ass.serial_number__c = str_asset_serial_no;
        ass.asset_stage__c = asset_stage; 
        /*'Testing And Data Destruction', 'Recycle', 'Resale' */

        ass.category__c = category; 
        /*'PC' */
        ass.sub_category__c = subcategory; 
        //'Laptop';

        ass.installed_storage_capacity_GB__c = 512;
        //ass.Generate_SKU__c =true;
        
        if(isInsert){
            insert ass;
        }
        
        return ass;
        
    }
    


    
        Public static Lot_Package__c CreateLotPackage(Boolean isInsert, Id LotId){

            Lot_Package__c LP = New Lot_Package__c();
            Lp.Status__c = 'Pending';
            LP.Lot__c = LotId;
            
            if(isInsert){
                insert LP;
            }
            return LP;   
        }

    Public static Lot_Service__c CreateLotService(Boolean isInsert, lot__c lotObjcom, string service_type){
        
        Lot_Service__c lotService=  new Lot_Service__c();
        lotService.Value__c = 1;
        lotService.Quantity__c=1;
        lotService.Unit_Price__c=1;
        lotService.Lot_Services__c = lotObjcom.Id;
        lotService.Service_Type__c = service_type; //'Reporting';
        If(isInsert){
            insert lotService;
        }
        return lotService;
    }
     Public static Lot_Service__c CreateLotService(Boolean isInsert, id lotObjcom){
        
        Lot_Service__c lotService=  new Lot_Service__c();
        lotService.Value__c = 1;
        lotService.Quantity__c=1;
        lotService.Unit_Price__c=1;
        lotService.Lot_Services__c = lotObjcom;
        lotService.Service_Type__c = 'Reporting';
        If(isInsert){
            insert lotService;
        }
        return lotService;
    }

      public static Contact createContact(Boolean isInsert, Id accountId, string contactRecordType){
          RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Contact' 
                                 and isActive=true 
                                 and Name =: contactRecordType];
        Contact conObj = new Contact();
        conobj.RecordTypeId=rtypes.id;
        conObj.LastName = 'LastName';
        conObj.AccountId = accountId;
        if(isInsert){
            insert conObj;
        }
        return conObj;
    }
    
    Public static Quote_Calculation__c 
            CreateOppQuoteCalc(Boolean isInsert,Id OpportunityId, 
                               Id LotId, Id MasterItemId, Id CategoryConfigId, Id backingid ){

            Quote_Calculation__c QCalc = New Quote_Calculation__c();
            QCalc.Lot__c = LotId;
            QCalc.Master_Item__c = MasterItemId;
            QCalc.CategoryConfig__c = CategoryConfigId;
            QCalc.Opportunity__c = OpportunityId;                        
            qcalc.Quantity__c=1;
            qcalc.Unit_Weight_Manual__c=1;
            qcalc.Extended_Weight__c=1;
            qcalc.Unit_Value_Manual__c=1;
            qcalc.BackingBidBy__c=backingid;
            if(isInsert){
                insert QCalc;
            }
            return QCalc;   
        }   
    
        
        

    Public static opportunity CreateOpportunity(Boolean isInsert, Id AccId, Id ConId){
        
        Logistics_Cost_by_Location__c loc= new Logistics_Cost_by_Location__c(Name='US', Vendor__c=AccId, Country__c='US' ,Minimum_TX__c = 10, Minimum__c = 11 
                                                                             ,X1_2999_lbs_TX__c = 1,X1_2999_lbs__c = 1.5,X3000_4999_TX__c = 2
                                                                             ,X3000_lbs__c = 0.9 ,X5000_7000_TX__c = 0.91,X5000_7000__c = 1.25
                                                                             ,Minimum_Weight__c = 100);
        insert loc;
        
        opportunity opp = New opportunity();
        opp.AccountId =AccId;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =ConId;
        opp.StageName='Proposal';
        opp.CloseDate =system.today();
        Opp.Name = 'OppoName';
        
        opp.Pickup_Location__c = loc.Id;
        if(isInsert){
        insert opp;
        }
        return opp;
            
    }
    Public static opportunity CreateOpportunityrequested(Boolean isInsert, Id AccId, Id ConId){
        
        Logistics_Cost_by_Location__c loc= new Logistics_Cost_by_Location__c(Name='US', Vendor__c=AccId, Country__c='US');
        insert loc;
        
        opportunity opp = New opportunity();
        opp.AccountId =AccId;
        opp.Customer_Expectation__c='Cost Neutral';
        opp.Primary_Contact__c =ConId;
        opp.StageName='Requested';
        opp.CloseDate =system.today();
    //    opp.Logistics_Service_Level__c = 'Carrier ready (equipment is already packed/palletized prior to pickup)'
        Opp.Name = 'OppoName';
        
        opp.Pickup_Location__c = loc.Id;
        if(isInsert){
        insert opp;
        }
        return opp;
            
    }
    
    public static Task createTask(Boolean isInsert, Id objWhatId){
        Task taskObj = new Task();
        taskObj.WhoId =  objWhatId;
        taskObj.Subject='Test Subject';
        taskObj.Status='New';
        taskObj.Priority='Normal';
        
        if(isInsert){
            insert taskObj;
        }
        return taskObj;
    }
        public static lot__c createlot11(account accountObj, contact contactobj, account_address__c accountAddressId, string settlement){
            Profile p = [select Id from profile where Name = 'System Administrator'];            
            User userInfo1 = [Select ContactId
                              , Id,lastname
                              , ProfileId 
                              from User 
                              where ProfileId =: P.Id limit 1];            
            RecordType rtypes = [Select Name
                                 , Id 
                                 From RecordType 
                                 where sObjectType='Lot__c' 
                                 and isActive=true 
                                 and Name ='In-house'];            
            Lot__c lotObj = new Lot__c();            
            lotObj.RecordTypeId = rtypes.Id;
            lotObj.Sales_Rep__c = userInfo1.id;            
            lotObj.Account__c = accountObj.Id;
            lotObj.Contact__c = contactobj.ID;            
            lotObj.Lot_Status__c = 'Pending';
            lotObj.Pickup_Date__c = system.today();
            lotObj.Priority__c = 'High';
            lotObj.Estimated_No_of_Assets__c = 2;
            lotObj.Lot_Value__c = 1000;
            lotObj.Estimated_Shipping_Charges__c =100;
            lotObj.Shipping_Vendor__c = accountObj.Id;
            lotObj.Actual_Shipping_Charges__c = 2;
            lotObj.Customer_Expectation__c = 'Revenue Share / FMV';
            lotObj.Calculate_Settlement_By__c=settlement;            
            lotObj.Pickup_Address__c = accountAddressId.id;
            lotObj.Processing_Center__c = 'Texas';
            lotObj.Quantity__c = 2;
            
            RecursiveTriggerHandler.skip_all_lot_trigger =true;
        insert lotObj;
            return lotObj;
        }
      
}