import { LightningElement, api } from 'lwc';
import get_lot_detail from '@salesforce/apex/Asset_count_based_on_stages_cntrl.get_lot_detail';
export default class Asset_count_based_on_stages extends LightningElement {

    @api recordId;

    @api Sold_Assets; 
    @api Recycled_out_Assets;  
    
    connectedCallback(){
        console.log('recordid--',this.recordid);
        get_lot_detail({
            LotID:this.recordId
        }) 
           .then(result =>{
            
            console.log(' retreived result ', result);
            
            if(result[0].Count_Of_Sold_Assets__c != null){
                this.Sold_Assets = result[0].Count_Of_Sold_Assets__c;
            }else{
                this.Sold_Assets =  0;
            }
           
            if(result[0].Count_Of_Recycled_Out_Assets__c != null){
                this.Recycled_out_Assets = result[0].Count_Of_Recycled_Out_Assets__c;
            }else{
                this.Recycled_out_Assets =  0;
            }
           
            
           
           
        })
            .catch(error =>{
              
            console.log(' Error =>', error);
            
              
        })
        
    }    
}