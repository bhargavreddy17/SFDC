import { LightningElement,api } from 'lwc';
import get_repaired from "@salesforce/apex/asset_repair_lwc_cntrl.get_repaired";
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class Asset_repair_lwc extends LightningElement {
  
    @api recordId
    
    
    handle_load(){
     console.log('recordid ',this.recordId);
     get_repaired({
        asset_id: this.recordId
      })
        .then((result) => {
          console.log(" asset repair result =>", result);
          
          if(result === 'Repaired'){
            this.dispatchEvent(
              new ShowToastEvent({
                title: "SUCCESS",
                message: "Asset successfully repaired !!",
                variant: "success"
              })
            );
            
          }
          if(result === 'Already Repaired'){
            this.dispatchEvent(
              new ShowToastEvent({
                title: "Message",
                message: "Asset has already been repaired before !!",
                variant: "warning"
              })
            );
            
          }
          this.dispatchEvent(new CloseActionScreenEvent());
          
        })
        .catch((error) => {
          console.log(" Onload Error =>", JSON.stringify(error));
        });
    }
}