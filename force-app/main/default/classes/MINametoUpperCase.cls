public class MINametoUpperCase {
    public Static void MINametoUpperCase(){
        list<Master_Item__c> listofMI =new list<Master_Item__c>([select id, name from Master_Item__c]);
        set<Id> MiId1 = new set<Id>();
        set<Id> MiId = new set<Id>();
        
        string lowercaseregex = '(.*[a-z].*)';
   //     pattern xyz = pattern.compile(lowercaseregex);
   //     Matcher EmailMatcher = xyz.matcher(identifier);
        for(Master_Item__c milist : listofMI){
            string miname= milist.Name;
             Pattern xyz = pattern.compile(lowercaseregex);
       		 Matcher abc = xyz.matcher(miname);
           // system.debug(miname);xyz.matcher(miname).matches()
            if (abc.matches()) {
                                MiId.add(milist.Id);
            }
            else{
                MiId1.add(milist.Id);
            }
        }
        system.debug(MiId1.size());
        system.debug(MiId.size());
        list<Master_Item__c> listofMIupper =new list<Master_Item__c>([select id, name from Master_Item__c where id in:MiId limit 2000]);
        for(Master_Item__c miupper :listofMIupper){
            miupper.name= miupper.name.toUpperCase();
        }
        update listofMIupper;
    }
}