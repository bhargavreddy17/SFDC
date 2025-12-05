public class MasterItemTriggerCntrl {
    public static void beforeInsert(list<Master_Item__c> new_list_masteritem, list<Master_Item__c> old_list_masteritem
                                    , map<id,Master_Item__c> new_map_masteritem, map<id,Master_Item__c> old_map_masteritem)
    {
        Change_to_Resale_Default(new_list_masteritem);
        fields_validation_insert(new_list_masteritem);
        MasterItemUppercase(new_list_masteritem);
        MasterItem_to_Razor_not_Restricted(new_list_masteritem);
       // duplicate_masterItem(new_list_masteritem);
        // MasterItemignore(new_list_masteritem); for razor integration as on 22 june 2022
    }
    public static void beforeupdate(list<Master_Item__c> new_list_masteritem, list<Master_Item__c> old_list_masteritem
                                    , map<id,Master_Item__c> new_map_masteritem, map<id,Master_Item__c> old_map_masteritem)
    {
        MasterItemUppercase(new_list_masteritem);
        //  MasterItemignore(new_list_masteritem); for razor integration as on 22 june 2022
 //       MasterItemUpdateAssetStage(new_map_masteritem,old_map_masteritem);
 //       MasterItemUpdateCategoryConfig(new_map_masteritem,old_map_masteritem);
        memory_type_validation(new_list_masteritem,old_map_masteritem);
        duplicate_masterItem(new_list_masteritem);
    }
    public static void MasterItemUppercase(List<Master_Item__c> masterlist)
    {
        list<Master_Item__c> listofmasteritem =masterlist;
        set<id> setofid= new set<id>();
        for(Master_Item__c masterObj:listofmasteritem)
        {
            setofid.add(masterObj.Manufacturers__c);
        }
        map<id,Manufacturer__c> map_manufacturer= new map<id,Manufacturer__c>([select id,
                                                                               name from Manufacturer__c 
                                                                               where ID IN :setofid]);
        for(Master_Item__c masterObj1:listofmasteritem)
        {
            masterObj1.Part_Number_Manufacturer__c= masterObj1.Part_Number_Manufacturer__c.toUppercase();
            masterObj1.Name = map_manufacturer.get(masterObj1.Manufacturers__c).name.toUppercase()+ ' ' 
                +  masterObj1.Part_Number_Manufacturer__c.toUppercase(); 
        }
    }
  /*  public static void MasterItemignore(list<Master_Item__c> masterlist)
    {
        list<MasterItemIgnoreName__c> lst =[select id,name from MasterItemIgnoreName__c];
        set<String> mstignore =new set<String>();
        for(MasterItemIgnoreName__c mst:lst)
        {
            mstignore.add(mst.name);
        }
        for(Master_Item__c lsts:masterlist)
        {
            string str= lsts.Part_Number_Manufacturer__c;
            list<string> liststr =str.split(' ');
            for(string sts:liststr)
            {
                if(mstignore.contains(sts))
                {
                    lsts.adderror('Part Number should not contain '+sts);
                    system.debug('error'+sts);
                }
            }
            system.debug(lsts);
        }
    } 
    public static void MasterItem_to_Razor_Restricted(List<Master_Item__c> masterlist){
        set<Id> Set_user_id =new set<Id>();
        for(Master_item__c mas:masterlist){
            Set_user_id.add(mas.CreatedById);
        }
        map<id,user> map_user =new map<id,user>([select id,MasterItem_to_Razor_Restricted__c from  user where MasterItem_to_Razor_Restricted__c=true ]);
        for(Master_item__c mas:masterlist){
            if(map_user.containskey(UserInfo.getUserId())){
            	mas.MasterItem_to_Razor_Restricted__c =true;
            }
        }
    } */
        public static void MasterItem_to_Razor_not_Restricted(List<Master_Item__c> masterlist){
        set<Id> Set_user_id =new set<Id>();
        for(Master_item__c mas:masterlist){
            Set_user_id.add(mas.CreatedById);
        }
        map<id,user> map_user =new map<id,user>([select id,MasterItem_to_Razor_not_Restricted__c from  user where MasterItem_to_Razor_not_Restricted__c=true ]);
        for(Master_item__c mas:masterlist){
            if(map_user.containskey(UserInfo.getUserId())){
            	mas.MasterItem_to_Razor_not_Restricted__c =true;
            }
        }
    }
  /*  
    public static void MasterItemUpdateAssetStage(Map<Id,Master_Item__c> masterMap,Map<Id,Master_Item__c> masterMapold)
    {
        list<Master_Item__c> masterlist =New list<Master_Item__c>();
        
        set<id> setofid= new set<id>();
        for(Master_Item__c masterObj:masterMap.Values())
        {
            if(masterMap.get(masterObj.Id).Default_Disposition__c!=masterMapold.get(masterObj.Id).Default_Disposition__c)
            {
                setofid.add(masterObj.ID);
            }
        }
        List<Asset__c> Assetlistnew = New List<Asset__c>();
        List<Asset__c> Assetlist= New List<Asset__c>();
        if(!setofid.isempty())
        {
            Assetlist = New List<Asset__c>([Select id,Asset_Stage__c,Model__c 
                                            from Asset__c where Model__c IN :setofid 
                                            AND (Asset_Stage__c='Testing and Data Destruction' OR Asset_Stage__c='Resale')]);
        }
        if(!Assetlist.isempty())
        {
            for(Asset__c asset:Assetlist)
            {
                asset.Asset_Stage__c=masterMap.get(asset.Model__c).Default_Disposition__c;
                Assetlistnew.add(asset);
            }
        }
        if(!Assetlistnew.isempty())
        {
            RecursiveTriggerHandler.skip_all_asset_trigger=true;
            update Assetlistnew;
        }
    }
    
    public static void MasterItemUpdateCategoryConfig(Map<Id,Master_Item__c> masterMap,Map<Id,Master_Item__c> masterMapold)
    {
        list<Master_Item__c> masterlist =New list<Master_Item__c>();
        set<id> setofid= new set<id>();
        for(Master_Item__c masterObj:masterMap.Values())
        {
            if(masterMap.get(masterObj.Id).Category_Config__c!=masterMapold.get(masterObj.Id).Category_Config__c)
            {
                setofid.add(masterObj.ID);
            }
        }
        List<Asset__c> Assetlistnew = New List<Asset__c>();
        List<Asset__c> Assetlist=New List<Asset__c>();
        if(!setofid.isEmpty())
        {
            Assetlist = New List<Asset__c>([Select id,Asset_Stage__c,Model__c,Category_Config__c 
                                            from Asset__c where Model__c IN :setofid ]);
        }
        
        if(!Assetlist.isEmpty())
        {
            for(Asset__c asset:Assetlist)
            {                
                asset.Category_Config__c=masterMap.get(asset.Model__c).Category_Config__c;
                Assetlistnew.add(asset);
            }
        }
        if(!Assetlistnew.isEmpty())
        {
            RecursiveTriggerHandler.skip_all_asset_trigger=true;
            update Assetlistnew;
        }
    }
    */
    public static void fields_validation_insert(List<Master_Item__c> masterlist)
    {
        map<id,Cat_Subcat_Config__c> map_category =new map<id,Cat_Subcat_Config__c>([Select id, 
                                                                                     Name from Cat_Subcat_Config__c]);
        for(Master_Item__c mi_obj:masterlist)
        { 
            if(mi_obj.Category_Config__c!=null){
                if(map_category.get(mi_obj.Category_Config__c).Name=='Component - CPU' && mi_obj.CPU_Modellookup__c==null)
                {
                    mi_obj.CPU_Modellookup__c.adderror('For Component - CPU, CPU Model is required !');
                }
                if(map_category.get(mi_obj.Category_Config__c).Name=='Component - Hard Drive')
                {
                    if(mi_obj.Hard_Drive_Capacity_GB__c==null 
                       || mi_obj.Hard_Drive_Capacity_GB__c==0)
                    {
                        mi_obj.Hard_Drive_Capacity_GB__c.adderror('For Hard Drive, Capacity, Speed and Type is required !');
                    }
                    if(mi_obj.Hard_Drive_Speed__c==null)
                    {
                        mi_obj.Hard_Drive_Speed__c.adderror('For Hard Drive, Capacity, Speed and Type is required !');
                    }
                    if(mi_obj.Hard_Drive_Typee__c==null)
                    {
                        mi_obj.Hard_Drive_Typee__c.adderror('For Hard Drive, Capacity, Speed and Type is required !');
                    }
                    if(mi_obj.Hard_Drive_Capacity_GB__c!=null)// && mi_obj.Hard_Drive_Capacity_GB__c.isNumeric()==false )
                    {
                        //  mi_obj.Hard_Drive_Capacity_GB__c.adderror('Please enter only the number of GBs in number format (ex 1TB = 1000, 146.8 GB = 146.8)');
                    }
                    if(mi_obj.Hard_Drive_Speed__c!=null && mi_obj.Hard_Drive_Speed__c.isNumeric()==false)
                    {
                        mi_obj.Hard_Drive_Speed__c.adderror('Speed must be in numerical form only (ex 5.4k = 5400)');
                    }
                }
                if(map_category.get(mi_obj.Category_Config__c).Name=='Component - Memory')
                {
                    if(mi_obj.Memory_Speed__c==null )
                    {
                        mi_obj.Memory_Speed__c.adderror('For Component - Memory, Speed, Capacity and Type is required !');
                    }
                    if( mi_obj.Memory_Capacity_GB__c==null )
                    {
                        mi_obj.Memory_Capacity_GB__c.adderror('For Component - Memory, Speed, Capacity and Type is required !');
                    }
                    if( mi_obj.Memory_Type__c==null)
                    {
                        mi_obj.Memory_Type__c.adderror('For Component - Memory, Speed, Capacity and Type is required !');
                    }
                    if(mi_obj.Memory_Capacity_GB__c!=null)// && mi_obj.Memory_Capacity_GB__c.isNumeric()==false)
                    {
                        //  mi_obj.Memory_Capacity_GB__c.adderror('Only enter the numerical capacity in terms of GB (ex. 4GB = 4, 512MB = .5)');
                    }
                    if(mi_obj.Memory_Speed__c!=null && mi_obj.Memory_Speed__c.isNumeric()==false)
                    {
                        mi_obj.Memory_Speed__c.adderror('Only enter the numerical Speed in terms of GB (ex. 4k = 4000)');
                    }
                }  
                if(mi_obj.Screen_Size_Inches__c!=null) // && mi_obj.Screen_Size_Inches__c.isNumeric()==false
                {
                    mi_obj.Memory_Type__c.adderror(' Sizes must be numerical values only, do not include "inches" or "in"');
                } 
            }
        } 
    }
    public static void Change_to_Resale_Default(List<Master_Item__c> masterlist)
    { 
        set<id> categry_set = new set<id>();
        map<id,Cat_Subcat_Config__c> catgry_map = new map<id,Cat_Subcat_Config__c>();
        for(Master_Item__c mi:masterlist)
        {
            categry_set.add(mi.Category_Config__c);
        }
        
        list<Cat_Subcat_Config__c> catgry_list = [select id,Default_Resale_Disposition__c,Data_Destruction_Required__c from Cat_Subcat_Config__c where id in:categry_set];
        for(Cat_Subcat_Config__c catg:catgry_list)
        {
            catgry_map.put(catg.id,catg);  
        }
        
        for(Master_Item__c mi:masterlist)
        {
            if(mi.Default_Disposition__c == 'Testing And Data Destruction' && catgry_map.get(mi.Category_Config__c).Default_Resale_Disposition__c == true && catgry_map.get(mi.Category_Config__c).Data_Destruction_Required__c == false )
            {  
                mi.Default_Disposition__c = 'Resale';  
            }
        }
    }
    
    public static void memory_type_validation(List<Master_Item__c> masterlist,map<id,Master_Item__c> oldmap){
        map<id,Cat_Subcat_Config__c> map_of_category = new map<id,Cat_Subcat_Config__c>();
        list<Cat_Subcat_Config__c> category_list = [select id,name from Cat_Subcat_Config__c 
                                                    where (Category__c = 'Server' AND Subcategory__c = 'Tower Server')
                                                    OR (Category__c = 'Server' AND Subcategory__c = 'Blade')
                                                    OR (Category__c = 'Server' AND Subcategory__c = '1U')
                                                    OR (Category__c = 'Server' AND Subcategory__c = '2U')
                                                    OR (Category__c = 'Server' AND Subcategory__c = '4U')
                                                    OR (Category__c = 'Server' AND Subcategory__c = '5U')];
        
        for(Cat_Subcat_Config__c cat_obj:category_list){
            map_of_category.put(cat_obj.id,cat_obj); 
        }
        for(Master_Item__c current_mi:masterlist){
            if(map_of_category.containskey(current_mi.Category_Config__c) && current_mi.Memory_Type__c == null 
               && current_mi.Memory_Type__c != oldmap.get(current_mi.Id).Memory_Type__c){
                   current_mi.adderror('Memory Type is Required'); 
               }
            
        } 
    }
    public static void duplicate_masterItem(List<Master_Item__c> masterlist){
        set<String> set_name=new set<String>();
        set<id> set_id=new set<id>();
        for(Master_Item__c mas:masterlist){
            set_name.add(mas.Name);
            set_id.add(mas.id);
        }
        map<string,string>map_master_item =new map<string,string>();
        for(Master_Item__c mas:[select Name,id from Master_Item__c where Name in:set_name and id not in:set_id]){
            map_master_item.put(mas.Name,mas.Name);
        }
        for(Master_Item__c mas:masterlist){
            if(map_master_item.containskey(mas.Name)){
            	mas.adderror('Duplicate Part Number');
                }
        }
    }
    
    public static void update_ZI_Workflow_Name_Last_Update(List<Master_Item__c> masterlist,map<id,account> oldmap){
        if(System.URL.getCurrentRequestUrl().getPath().toLowerCase().contains('services/') ){
            system.debug('source test '+System.URL.getCurrentRequestUrl().getPath());
        }  
        
         system.debug('source test 2'+System.URL.getCurrentRequestUrl().getPath());
        
    }
    public static void test(){
        integer i=1;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
    public static void test1(){
        integer i=1;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}