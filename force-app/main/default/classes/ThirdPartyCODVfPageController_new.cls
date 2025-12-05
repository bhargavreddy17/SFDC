public class ThirdPartyCODVfPageController_new {
    public list<Third_Party_COD__c> thirdparty{get;set;}
    public Lot__c lot{get;set;}
    public  list<Third_Party_COD__c> listdc{get;set;}
    public  list<Third_Party_COD__c> listtpc{get;set;}
    public  list<Third_Party_COD__c> listtpc1{get;set;}
    public  list<Third_Party_COD__c> listtpc2{get;set;}
    public  list<Third_Party_COD__c> listtpc3{get;set;}
    public  list<Third_Party_COD__c> listtpc4{get;set;}
    public  list<Third_Party_COD__c> listtpc5{get;set;}
    public  list<Third_Party_COD__c> listtpc6{get;set;}
    public  list<Third_Party_COD__c> listtpc7{get;set;}
    public  list<Third_Party_COD__c> listtpc8{get;set;}
    public  list<Third_Party_COD__c> listtpc9{get;set;}
    public Account AccObj {get;set;}
    public ThirdPartyCODVfPageController_new(ApexPages.StandardController stdController){
        
        Id thirdpartyId = stdController.getId();
        system.debug('11'+thirdpartyId);
        thirdparty=[select id ,Lot_No__c, Name,Erasure_Method__c,Erasure_Status__c,
                  Destruction_Date__c,HDD_Count__c,Tape_Media_Count__c
                  from Third_Party_COD__c where Lot_No__c =: thirdpartyId
                   ];
        system.debug('11'+thirdparty);
      
        lot = [Select Id, 
               Name, 
               Charges__c, 
               Lot_Status__c, 
               Quantity__c,
               Account__c,
               Pickup_Date__c,
               Pickup_Full_Address__c,
               Sales_Rep__r.Name,
               Tape_Storage_Tape_Media_Count__c,
               Account_Name__c,
               (select id , name from Assets__r)
               from lot__c where Id =: thirdparty[0].Lot_No__c];
        AccObj =[Select id,Internal_Brand__c From Account Where Id = :lot.Account__c];
        String FileName = 'Certificate of Destruction - '+ lot.Account_Name__c + ' - ' +  lot.Name +'' +'.pdf';
        Apexpages.currentPage().getHeaders().put('content-disposition', 'inline; filename='+FileName);
        
        listdc = [select id ,Lot_No__c, Name,Erasure_Method__c,Erasure_Status__c,
                  Destruction_Date__c,HDD_Count__c,Tape_Media_Count__c
                  from Third_Party_COD__c where Lot_No__c =: thirdpartyId order by Name ];
        
       
        integer row_counter=0;
        listtpc=new list<Third_Party_COD__c>();
        listtpc1=new list<Third_Party_COD__c>();
        listtpc2=new list<Third_Party_COD__c>();
        listtpc3=new list<Third_Party_COD__c>();
        listtpc4=new list<Third_Party_COD__c>();
        listtpc5=new list<Third_Party_COD__c>();
        listtpc6=new list<Third_Party_COD__c>();
        listtpc7=new list<Third_Party_COD__c>();
        listtpc8=new list<Third_Party_COD__c>();
        listtpc9=new list<Third_Party_COD__c>();

        for(Third_Party_COD__c listtp:listdc){
            system.debug(listtp);
            row_counter++;
            Third_Party_COD__c tpcod= new Third_Party_COD__c();
            tpcod.Name=listtp.Name;
            tpcod.Erasure_Method__c=listtp.Erasure_Method__c;
            tpcod.Erasure_Status__c=listtp.Erasure_Status__c;
            tpcod.Destruction_Date__c=listtp.Destruction_Date__c;
            tpcod.Lot_No__c=listtp.Lot_No__c;
          //  system.debug('tpcod.Serial_Numbers__c'+tpcod.Serial_Numbers__c);
          //  system.debug('tpcod.Erasure_Method__c'+tpcod.Erasure_Method__c);
          //  system.debug('tpcod.Erasure_Status__c'+tpcod.Erasure_Status__c);
          //  system.debug('tpcod.Destruction_Date__c'+tpcod.Destruction_Date__c);
          //  system.debug('tpcod.Lot_No__c'+tpcod.Lot_No__c);
            system.debug('row_counter--->'+row_counter);
            if(row_counter >=1 && row_counter <=1000){
            listtpc.add(tpcod);
            }
            
			if(row_counter >=1001 && row_counter <=2000){
                system.debug('row_counter1--->'+row_counter);
                system.debug('tpcod--->'+tpcod);
            listtpc1.add(tpcod);
            }

			if(row_counter >=2001 && row_counter <=3000){
            listtpc2.add(tpcod);
            }
			
			if(row_counter >=3001 && row_counter <=4000){
            listtpc3.add(tpcod);
            }  
            if(row_counter >=4001 && row_counter <=5000){
            listtpc4.add(tpcod);
            }
			
			if(row_counter >=5001 && row_counter <=6000){
            listtpc5.add(tpcod);
            }      
            if(row_counter >=6001 && row_counter <=7000){
            listtpc6.add(tpcod);
            }
			
			if(row_counter >=7001 && row_counter <=8000){
            listtpc7.add(tpcod);
            }
            if(row_counter >=8001 && row_counter <=9000){
            listtpc8.add(tpcod);
            }
			
			if(row_counter >=9001 && row_counter <=10000){
            listtpc9.add(tpcod);
            }      
        }        
    }
}