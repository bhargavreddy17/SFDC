import { LightningElement,api } from 'lwc';
import unsettle_lot from '@salesforce/apex/lot_unsettle_cntrl.unsettle_lot'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import { CloseActionScreenEvent } from 'lightning/actions';

export default class Lot_unsettle extends LightningElement {
   @api recordId

    handleload(){
        console.log('un settle lot id ',this.recordId);
        unsettle_lot({
            lotid: this.recordId
          })
            .then((result) => {
              if(result === 'success'){
                this.dispatchEvent(
                    new ShowToastEvent({
                      title: "SUCCESS",
                      message: "Lot status changes to Completed successfully !!",
                      variant: "success"
                    })
                  );
                  
              }

              if(result === 'not authorized'){
                this.dispatchEvent(
                    new ShowToastEvent({
                      title: "Warning",
                      message: "You are not authorised to Un-settle the Lot !!",
                      variant: "warning"
                    })
                  );
                  
              }
              this.dispatchEvent(new CloseActionScreenEvent());
              console.log("result ", result);
            })
            .catch((error) => {
              console.log(error);
            });
    }
}