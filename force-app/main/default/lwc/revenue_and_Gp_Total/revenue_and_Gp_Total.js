import { LightningElement , api } from 'lwc';
import sum_revenue_and_gp from '@salesforce/apex/Account_child_consolidation.sum_revenue_and_gp';

export default class Revenue_and_Gp_Total extends LightningElement {
@api recordId;

@api totalrevenue; 
@api totalgrossprofit;  

connectedCallback(){
    
    sum_revenue_and_gp({
        accid:this.recordId
    }) 
       .then(result =>{
        
        console.log(' retreived result ', result);
        
        this.totalrevenue = result.revenue;
        this.totalgrossprofit = result.gp;
        console.log(' this.totalrevenue---- ', this.totalrevenue);
        console.log('this.totalgrossprofit--- ', this.totalgrossprofit);
        console.log('recordid--',this.recordid);
       
    })
        .catch(error =>{
          
        console.log(' Error =>', error);
        
          
    })
    
}


}